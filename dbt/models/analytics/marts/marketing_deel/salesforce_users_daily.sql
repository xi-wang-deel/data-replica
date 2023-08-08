-- salesforce_users_daily.sql

{{ config(
    materialized = 'table',
    schema = 'marketing',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['salesforce']
  )
}}

with final as (
    select * from {{ ref('int_salesforce_users_daily') }}
)

select * from final
