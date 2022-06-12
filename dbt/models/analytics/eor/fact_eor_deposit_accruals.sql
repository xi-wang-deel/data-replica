{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["hourly", "eor"]
) }}

select
    deposit_accrual_id,
    eor_contract_id,
    total_months,
    months_left,
    status,
    total,
    created_at,
    updated_at
from
    {{ active_snapshot('eor_deposit_accruals_snapshot') }}
