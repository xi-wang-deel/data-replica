--fact_revenue_landing.sql
{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "revenue",
    tags = ['daily'],
) }}

with final as (
    select * from {{ ref('base_revenue_landing') }}
)

select *
from final
