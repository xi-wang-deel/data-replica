{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["hourly", "eor"]
) }}

select 
    payroll_id,
    eor_contract_id,
    payment_cycle_id,
    status,
    start_at as "start",
    lock,
    ends_at as end,
    net_payment,
    amendment_user_id,
    is_amended,
    created_at,
    updated_at
from 
    {{ active_snapshot('eor_payrolls_snapshot') }}
where start_at < '2022-08-01'  -- deprecated from this date

union all 

select
    epe.employment_payroll_event_id + 120000 as payroll_id,  -- payrolls max is 116881 for before August 2022
    emp.eor_contract_id,
    null as payment_cycle_id,
    lower(pe.state) as status,
    pe.start_at as "start",
    pe.lock,
    pe.end_at as end,
    null as net_payment,
    null as amendment_user_id,
    null as is_amended,
    pe.created_at,
    pe.updated_at
from 
    {{ active_snapshot('payroll_events_snapshot') }} pe
    inner join {{ active_snapshot('employment_payroll_events_snapshot') }} epe
        on pe.payroll_event_id = epe.payroll_event_id
    left join {{ active_snapshot('employments_snapshot') }} emp
        on epe.employment_id = emp.employment_id
where pe.start_at >= '2022-08-01'  -- use this table from this date
