-- salesforce_users_daily.sql

{{ config(
    materialized = 'table',
    schema = 'salesforce_deel',
    tags = ['salesforce']
  )
}}

with final as (
    select * from {{ ref('int_salesforce_users_daily') }}
)

select * from final
