-- legalpad_salesforce_opportunity_contact_roles.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'opportunity_contact_role_id',
    tags = ['legalpad']
  )
}}

with final as (
    select *
    from {{ ref('stg_salesforce_legalpad__opportunity_contact_role') }}
)

select *
from final
