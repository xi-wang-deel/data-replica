{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revenue",
    tags = ["hourly", "revenue"]
) }}

select
       bd.month,
       bd.bod_category,
       bd.revenue
from {{ ref('bod_q321_revenue') }} bd