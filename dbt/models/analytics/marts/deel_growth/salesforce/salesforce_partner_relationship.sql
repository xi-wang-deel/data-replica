-- salesforce_partner_relationship.sql

{{ config(
    schema = "salesforce",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = "table",
    tags = ["salesforce"]
) }}

with final as (
    select * from {{ ref('int_salesforce_partner_relationship') }}
)

select * from final
