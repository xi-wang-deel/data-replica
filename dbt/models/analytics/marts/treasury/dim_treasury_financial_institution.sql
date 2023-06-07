{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "treasury",
    tags = ["postgres_rds_dimensions", "hourly", "transform"]
) }}

select 
    financial_institution_id,
    created_at,
    country,
    zip_code,
    address,
    city,
    type,
    legal_name,
    provider,
    state
from {{ active_snapshot('treasury_financial_institutions_snapshot') }}
