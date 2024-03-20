--stg_salesforce_deel__partner_relationship.sql

{{ config(
    schema = "marketing",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["salesforce"]
) }}

with final as (
    select * from {{ ref('stg_salesforce_deel__partner_relationship') }}
)

select * from final
