-- salesforce_quotes.sql

{{ config(
    materialized = 'table',
    schema = 'salesforce',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['salesforce']
  )
}}

with final as (
    select * from {{ ref('int_salesforce_quotes') }}
)

select * from final
