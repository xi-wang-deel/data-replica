-- legalpad_salesforce_users.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'user_id',
    tags = ['legalpad']
  )
}}

with final as (
    select *
    from {{ ref('stg_salesforce_legalpad__user') }}
)

select *
from final
