{{config(
    materialized = "view",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "transform"]
)}}

select 
    id,
    created_at,
    email,
    split_part(split_part(email, '@', 2), '.', 1) domain,
    name,
    country as country_code
from {{ref('public_profiles')}}
where profile_type = 'client'