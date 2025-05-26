-- account_user_conversions.sql

{{ config(
    schema = 'marketing',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    materialized = 'view',
    tags = ['salesforce']
) }}

with final as (
    select * from {{ ref('int_account_user_conversions') }}
)

select * from final
