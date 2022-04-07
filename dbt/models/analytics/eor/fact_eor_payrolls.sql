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
