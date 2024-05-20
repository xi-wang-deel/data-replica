-- fact_eor_payrolls.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'eor',
    tags = ['hourly', 'eor']
) }}

with final as (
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
        {{ ref('stg_deel_public__payrolls') }}
    where start_at < '2022-08-01'  -- deprecated from this date

    union all

    select
        epe.employment_payroll_event_id + 120000 as payroll_id,  -- payrolls max is 116881 for before August 2022
        emp.eor_contract_id,
        null as payment_cycle_id,
        lower(pe.state) as status,
        pe.cycle_start_date as "start",
        pe.cycle_lock_at as lock,
        pe.cycle_end_date as end,
        null as net_payment,
        null as amendment_user_id,
        null as is_amended,
        pe.created_at,
        pe.updated_at
    from
        {{ ref('stg_deel_employment__payroll_events') }} as pe
        inner join {{ ref('stg_deel_employment__employment_payroll_events') }} as epe
            on pe.payroll_event_id = epe.payroll_event_id
        left join {{ ref('stg_deel_employment__employments') }} as emp
            on epe.employment_id = emp.employment_id
    where pe.cycle_start_date >= '2022-08-01'  -- use this table from this date
)

select *
from final
