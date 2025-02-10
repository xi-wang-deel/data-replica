-- account_users_enriched

{{ config(
   materialized = 'view',
   database = env_var('SNOWFLAKE_ANALYTICS_DB'),
   schema = 'marketing',
   tags = ['salesforce']
 )
}}


with final as (
    select * from {{ ref('int_account_users_enriched') }}
)

select * from final
