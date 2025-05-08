-- client_intelligence_account_users

{{ config(
   materialized = 'view',
   database = env_var('SNOWFLAKE_ANALYTICS_DB'),
   schema = 'marketing',
   tags = ['salesforce']
 )
}}

-- This model will be deprecated shortly, please do not build on it

with final as (
    select * from {{ ref('int_client_intelligence_account_users') }}
)

select * from final
