{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["hourly", "eor"]
) }}

select
    eor_off_cycle_id,
    contract_id,
    invoice_id,
    type,
    invoice_type,
    due,
    created_at,
    updated_at
from
    {{ active_snapshot('eor_off_cycles_snapshot') }}
