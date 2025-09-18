-- fact_employee_payroll_cycles

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'payroll',
    tags = ['hourly']
) }}

with employee_recurring_items as (
    select *
    from {{ ref('stg_deel_employment__employee_recurring_items') }}
),

automations as (
    select
        payment_id,
        initiation_date as execution_date
    from {{ ref('stg_deel_payments__payment_automations') }}
    where is_dry_run = false
),

all_payments as (
    select
        epp.payroll_event_id,
        pr.beneficiary_id as contract_oid,
        min(pr.request_created_at) as payment_request_created_at,
        max(prp.initiated_at) as payment_request_initiated_at,
        max(case when pr.status = 'COMPLETED' then pr.request_updated_at end) as payment_request_completed_at,
        max(pa.execution_date) as payment_request_execution_date,
        max(pr.max_arrival_time) as payment_request_max_arrival_time
    from
        {{ ref('stg_deel_employment__payout_packages') }} as epp
        left join {{ ref('stg_deel_payments__payment_packages') }} as pp
            on epp.payout_package_id = pp.client_ref
        left join {{ ref('int_payment_requests') }} as pr
            on pp.payment_package_id = pr.payout_package_id
        left join {{ ref('stg_deel_payments__payment') }} as prp
            on pr.request_id = prp.payment_request_id
        left join automations as pa
            on prp.payment_id = pa.payment_id
    group by 1, 2
),

employees_in_paycycle as (
    select
        e.payroll_legal_entity_id,
        e.payroll_event_id,
        e.cycle_start_date,
        e.cycle_end_date,
        e.employment_id,
        e.contract_oid,
        c.contract_type_main,
        p.first_payroll_submitted_at,
        p.expected_pay_date as pay_cycle_due_date
    from
        {{ ref('int_deel_employment_payroll_events_joined') }} as e
        left join {{ ref('dim_legal_entity') }} as et
            on e.payroll_legal_entity_id = et.legal_entity_id
        left join {{ ref('int_contracts') }} as c
            on e.contract_oid = c.contract_oid
        left join {{ ref('int_payroll_calendar_steps_mapped') }} as p
            on e.payroll_event_id = p.payroll_event_id
    where
        et.payment_method = 'DEEL'
        and c.contract_type_main = 'gp'
),

employee_recurring_items_agg as (
    select
        e.payroll_event_id,
        e.employment_id,
        count(items.employee_recurring_item_id) as active_employee_recurring_items,
        sum(items.amount) as amount_recurring_items,
        coalesce(active_employee_recurring_items > 0, false) as has_employee_recurring_items
    from
        employees_in_paycycle as e
        left join employee_recurring_items as items
            on
                e.employment_id = items.employment_id
                and e.cycle_start_date::date between items.start_date::date and coalesce(items.end_date::date, current_date)
    group by all
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['e.contract_oid','e.payroll_event_id']) }} as unique_key,
        e.payroll_legal_entity_id,
        e.payroll_event_id,
        e.cycle_start_date,
        e.cycle_end_date,
        e.employment_id,
        e.contract_oid,
        e.contract_type_main,
        coalesce(ap.payment_request_completed_at is not null, false) as has_payment_request_completed,
        ap.payment_request_completed_at,
        ap.payment_request_created_at,
        ap.payment_request_initiated_at,
        ap.payment_request_execution_date,
        ap.payment_request_max_arrival_time,
        e.first_payroll_submitted_at,
        e.pay_cycle_due_date,
        items.active_employee_recurring_items,
        items.amount_recurring_items,
        items.has_employee_recurring_items
    from employees_in_paycycle as e
        left join all_payments as ap
            on
                e.payroll_event_id = ap.payroll_event_id
                and e.contract_oid = ap.contract_oid
        left join employee_recurring_items_agg as items
            on
                e.employment_id = items.employment_id
                and e.payroll_event_id = items.payroll_event_id
)

select *
from final
qualify row_number() over (partition by unique_key order by 1) = 1
