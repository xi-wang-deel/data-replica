{{config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ["postgres_rds"]
)}}

select alpha_2, alpha_3, name, webflow_name, numeric, official_name, common_name,
       deel_region, deel_supported, currency, currency_code, currency_number, rating
from {{ ref('countries') }}
order by 1