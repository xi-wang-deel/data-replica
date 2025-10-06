-- legalpad_salesforce_contacts.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'contact_id',
    tags = ['legalpad']
  )
}}

with final as (
    select *
    from {{ ref('stg_salesforce_legalpad__contact') }}
)

select *
from final
