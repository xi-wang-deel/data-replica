-- fact_employee_payroll_cycles.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
) }}

with all_payments as (
    select
        epp.payroll_event_id,
        pr.beneficiary_id as contract_oid,
        pr.legal_entity_id,
        pr.status as payment_request_status,
        pr.request_updated_at as payment_sent_at
    from
        {{ ref('stg_deel_employment__payout_packages') }} as epp
        left join {{ ref('int_payout_packages') }} as pp on epp.payout_package_id = pp.reference
        left join {{ ref('stg_deel_payments_admin__payment_requests') }} as pr on pp.payout_package_id = pr.payout_package_id

),

employees as (
    select
        e.payroll_legal_entity_id,
        e.payroll_event_id,
        e.cycle_start_date,
        e.cycle_end_date,
        e.contract_oid,
        c.contract_type_main
    from
        {{ ref('int_gp_employment_payroll_events_joined') }} as e
        left join {{ ref('dim_legal_entity') }} as et on e.payroll_legal_entity_id = et.legal_entity_id
        left join {{ ref('int_contracts') }} as c on e.contract_oid = c.contract_oid
    where
        et.payment_method = 'DEEL'

),

employees_in_paycycle as (
    select
        e.payroll_legal_entity_id,
        e.payroll_event_id,
        e.cycle_start_date,
        e.cycle_end_date,
        e.contract_oid,
        e.contract_type_main,
        p.expected_pay_date as pay_cycle_due_date
    from employees as e
        left join {{ ref('int_payroll_calendar_steps_mapped') }} as p on e.payroll_event_id = p.payroll_event_id
),

final as (
    select
        e.payroll_legal_entity_id,
        e.payroll_event_id,
        e.cycle_start_date,
        e.cycle_end_date,
        e.contract_oid,
        e.contract_type_main,
        ap.payment_request_status,
        case when ap.payment_request_status = 'COMPLETED' then 1 else 0 end as paid_payment_request,
        ap.payment_sent_at,
        e.pay_cycle_due_date
    from employees_in_paycycle as e
        left join all_payments as ap
            on e.payroll_event_id = ap.payroll_event_id and e.contract_oid = ap.contract_oid

)

select *
from
    final
