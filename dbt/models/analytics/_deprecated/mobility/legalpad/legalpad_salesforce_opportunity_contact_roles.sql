-- legalpad_salesforce_opportunity_contact_roles.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sales_legalpad',
    unique_key = 'opportunity_contact_role_id',
    enabled = false,
    tags = ['legalpad']
  )
}}

select *
from {{ ref("stg_salesforce_legalpad__opportunity_contact_role") }}
