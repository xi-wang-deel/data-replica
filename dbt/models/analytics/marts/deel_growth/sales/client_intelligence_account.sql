-- client_intelligence_account.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sales',
    tags = ['salesforce']
) }}

with final as (
    select * from {{ ref('int_client_intelligence_account') }}
)

select * from final
