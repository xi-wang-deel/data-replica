-- eor_offcycle_payroll_requests.sql

{{
  config(
    materialized = 'table',
    unique_key = 'one_off_payment_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_eor_experience',
    tags = ['hourly']
  )
}}

with anytime_payroll_fees as (
    select
        hr.hourly_report_id,
        hr.invoice_id,
        hr.type,
        hr.total_usd as anytime_payroll_fee_usd
    from {{ ref('int_hourly_report') }} as hr
    where type = 'anytime_payroll_fee'
),

request_closed_at as (
    select
        payroll_event_id,
        max(updated_at) as request_closed_at
    from {{ ref('stg_deel_employment__payroll_events') }}
    where state = 'CLOSED'
    group by 1
),

final as (
    select distinct
        oop.one_off_payment_id,
        pe.payroll_event_id,
        oop.eor_contract_id,
        oop.invoice_id,
        oop.submitted_by_profile_id,
        oop.status,
        pe.state as payroll_event_state,
        oop.is_active,
        ec.employment_country,
        eor.one_off_payment_buffer * 24 as request_sla_hours,
        apf.anytime_payroll_fee_usd,
        oop.estimated_payday,
        oop.deel_reviewed_at,
        oop.submitted_at,
        rc.request_closed_at,
        ifnull(timestampdiff(hour, oop.submitted_at, rc.request_closed_at), 0) as hours_to_close,
        oop.created_at,
        oop.updated_at
    from
        {{ ref('stg_deel_eor_experience__one_off_payments') }} as oop
        left join {{ ref('stg_deel_eor_experience__eor_adjustment_requests') }} as ar
            on ar.one_off_payment_id = oop.one_off_payment_id
        left join {{ ref('stg_deel_employment__payroll_events') }} as pe
            on pe.payroll_event_id = ar.payroll_event_id
        left join anytime_payroll_fees as apf
            on apf.invoice_id = oop.invoice_id
        left join {{ ref('stg_deel_public_eor__eor_contracts') }} as ec
            on ec.eor_contract_id = oop.eor_contract_id
        left join {{ source('deel_public', 'eors') }} as eor
            on eor.id = ec.eor_id
        left join request_closed_at as rc
            on rc.payroll_event_id = pe.payroll_event_id
    where pe.payroll_event_id is not null
)

select *
from final
