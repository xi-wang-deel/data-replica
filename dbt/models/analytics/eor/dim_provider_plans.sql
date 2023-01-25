{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "eor",
    tags = ["eor", "hourly", "transform"]
) }}

select 
    provider_plan_id,
    benefit_provider_id,
    
    is_enabled,
    price,
    name,

    created_at,
    updated_at
from {{ active_snapshot('provider_plans_snapshot') }}
