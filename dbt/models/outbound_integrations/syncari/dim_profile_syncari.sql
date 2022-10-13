{{ config(
    materialized = "view",
    database = env_var('SNOWFLAKE_OUTBOUND_INTEGRATIONS_DB'),
    schema = "syncari",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
) }}

select *
from
    {{ ref('dim_profile') }}
where
    profile_type = 'client'