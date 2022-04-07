{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["hourly", "eor"]
) }}

select
    eor_id,
    health_provider_id
from
    {{ active_snapshot('eor_health_providers_snapshot') }}
