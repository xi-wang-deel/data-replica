{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["eor"]
)}}

select
    eor_time_off_id,
    contract_id,
    status, 
    time_off_start,
    time_off_end,
    reason,
    is_paid,
    created_at,
    updated_at
from
    {{ active_snapshot('eor_time_offs_snapshot') }}
