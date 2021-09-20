{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "transform"]
)}}

select id,
       email,
       name,
       country
from {{ref('public_profiles')}}
where profile_type = 'contractor'