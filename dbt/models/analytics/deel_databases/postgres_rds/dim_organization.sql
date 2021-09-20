{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "postgres_rds",
    tags = ["postgres_rds_dimensions", "transform"]
)}}

select id,
       name,
       legal_company_name,
       domain,
       type
from {{ref('public_organizations')}}