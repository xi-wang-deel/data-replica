-- paid_search_keywords

{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["daily"]
) }}

with final as (
    select * from {{ ref('int_paid_search_keywords') }}
)

select * from final
