-- salesforce_account_products.sql

{{ config(
    schema = 'marketing',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'table',
    tags = ['salesforce']
) }}

with final as (
    select * from {{ ref('int_salesforce_account_products') }}
)

select * from final
