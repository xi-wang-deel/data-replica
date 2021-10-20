{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "transform"]
)}}

select 
    profile_id as client_id,
    created_at,
    email,
    split_part(split_part(email, '@', 2), '.', 1) domain,
    name,
    country as country_code
from {{active_snapshot('profile_snapshot')}}
where profile_type = 'client'