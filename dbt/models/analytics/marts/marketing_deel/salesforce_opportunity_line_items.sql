-- salesforce_opportunity_line_items

{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["salesforce"]
) }}

with final as (
    select * from {{ ref('stg_salesforce_deel__opportunity_line_items') }}
)

select * from final
