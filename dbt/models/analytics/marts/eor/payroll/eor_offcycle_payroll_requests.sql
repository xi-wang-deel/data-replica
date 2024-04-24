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

with offcycle_payments as (
    select *
    from {{ ref('int_eor_one_off_payments') }}
),

offcycle_payroll_events as (
    select *
    from {{ ref('int_eor_payroll_events') }}
    where payroll_event_type = 'OFFCYCLE'
),

anytime_payroll_fees as (
    select
        hr.hourly_report_id,
        hr.invoice_id,
        hr.type,
        hr.total_usd as anytime_payroll_fee_usd
    from {{ ref('int_hourly_report') }} as hr
    where hr.type = 'anytime_payroll_fee'
),

payment_request as (
    select *
    from {{ ref('int_payment_requests') }}
),

termination_end_date as (
    select
        eor_contract_id,
        end_date,
        status,
        created_at
    from {{ ref('stg_deel_eor_experience__termination_flows') }}
    where status != 'CANCELLED'
),

final as (
    select
        -- IDs
        {{ dbt_utils.generate_surrogate_key(['offcycle_payments.one_off_payment_id', 'payment_request.request_id']) }} as unique_key,
        offcycle_payments.one_off_payment_id,
        offcycle_payments.eor_contract_id,
        offcycle_payments.contract_oid,
        offcycle_payments.invoice_id,
        offcycle_payments.submitted_by_profile_id,
        offcycle_payments.payroll_event_id,
        payment_request.request_id as payment_request_id,

        -- Strings
        offcycle_payments.status as request_status,
        offcycle_payments.employment_country,
        offcycle_payments.one_off_payment_initiated_by,
        offcycle_payroll_events.state as payroll_event_state,
        payment_request.status as payment_request_status,

        -- Numerics
        anytime_payroll_fees.anytime_payroll_fee_usd,
        offcycle_payments.total_sla_hours,
        offcycle_payments.half_sla_hours,
        offcycle_payments.odp_payroll_processing_sla,
        offcycle_payments.odp_payment_processing_sla,
        offcycle_payments.odp_payment_settlement_sla,
        offcycle_payments.odp_total_buffer,
        iff(
            offcycle_payroll_events.cycle_closed_at is null,
            {{ datediff_hours_excluding_weekends('offcycle_payments.submitted_at', 'current_timestamp()') }},
            {{ datediff_hours_excluding_weekends('offcycle_payments.submitted_at', 'offcycle_payroll_events.cycle_closed_at') }}
        ) as hours_open_prm,
        iff(
            payment_request.request_completed_at is null,
            {{ datediff_hours_excluding_weekends('offcycle_payments.submitted_at', 'current_timestamp()') }},
            {{ datediff_hours_excluding_weekends('offcycle_payments.submitted_at', 'payment_request.request_completed_at') }}
        ) as hours_open_total,
        iff(
            payment_request.request_created_at is not null and payment_request.request_completed_at is null,
            {{ datediff_hours_excluding_weekends('payment_request.request_created_at', 'current_timestamp()') }},
            {{ datediff_hours_excluding_weekends('payment_request.request_created_at', 'payment_request.request_completed_at') }}
        ) as hours_open_payment,

        -- Booleans
        offcycle_payments.is_active,
        offcycle_payroll_events.state = 'CLOSED' as is_payroll_cycle_closed,
        payment_request.request_completed_at is not null as is_payment_completed,
        coalesce(
            date_trunc(day, offcycle_payments.created_at) between date_trunc(day, ted.created_at) and date_trunc(day, dateadd(day, 60, ted.end_date))
            ,
            false
        ) as is_ongoing_termination,
        coalesce(ted.status = 'COMPLETED', false) as contract_termination_completed,

        -- Dates
        offcycle_payments.estimated_payday,

        -- Timestamps
        offcycle_payments.submitted_at,
        offcycle_payments.created_at,
        offcycle_payments.updated_at,
        offcycle_payments.deel_reviewed_at,
        offcycle_payroll_events.cycle_closed_at,
        payment_request.request_created_at as payment_created_at,
        payment_request.request_completed_at as payment_completed_at,
        ted.created_at as termination_requested_at,
        ted.end_date::timestamp_ntz as termination_completed_end_date

    from offcycle_payments
        left join offcycle_payroll_events
            on offcycle_payments.payroll_event_id = offcycle_payroll_events.payroll_event_id
        left join anytime_payroll_fees
            on offcycle_payments.invoice_id = anytime_payroll_fees.invoice_id
        -- TODO: check if there is any more optimal way to join payment request
        left join payment_request
            on
                offcycle_payments.contract_oid = payment_request.beneficiary_id
                and offcycle_payroll_events.cycle_start_date = payment_request.payroll_cycle_start
                and offcycle_payroll_events.cycle_end_date = payment_request.payroll_cycle_end
        left join termination_end_date as ted
            on offcycle_payments.eor_contract_id = ted.eor_contract_id
)

select *
from final
