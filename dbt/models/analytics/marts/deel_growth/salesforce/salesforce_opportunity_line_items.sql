-- salesforce_opportunity_line_items

{{ config(
    schema = "salesforce",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["salesforce"]
) }}

with final as (
    select * from {{ ref('int_salesforce_opportunity_line_items') }}
)

select * from final
