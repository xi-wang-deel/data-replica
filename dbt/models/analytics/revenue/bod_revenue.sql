{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revenue",
    tags = ["fact_revenues", "revenue"]
) }}

select
       bd.month,
       bd.bod_category,
       bd.revenue
from {{ ref('bod_q321_revenues') }} bd