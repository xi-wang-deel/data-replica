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
        pp.reference as package_ref,
        pr.beneficiary_id as contract_oid,
        pr.legal_entity_id,
        pr.amount,
        pr.status,
        pr.request_created_at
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
        c.contract_type_main as contract_type
    from
        {{ ref('int_gp_employment_payroll_events_joined') }} as e
        left join {{ ref('dim_gp_entities') }} as et on e.payroll_legal_entity_id = et.payroll_legal_entity_id
        left join {{ ref('int_contracts') }} as c on e.contract_oid = c.contract_oid
    where
        et.payment_method = 'DEEL'

),

final as (
    select
        e.payroll_legal_entity_id,
        e.payroll_event_id,
        e.cycle_start_date,
        e.cycle_end_date,
        e.contract_oid,
        e.contract_type,
        ap.status as payment_status,
        ap.package_ref as payment_package_ref,
        ap.request_created_at
    from employees as e
        left join all_payments as ap
            on e.payroll_event_id = ap.payroll_event_id and e.contract_oid = ap.contract_oid

)

select *
from
    final
