{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions"]
)}}

select id, email, name, country as country_code
from {{ source('postgres_rds_public', 'profile') }}
where profile_type = 'client'