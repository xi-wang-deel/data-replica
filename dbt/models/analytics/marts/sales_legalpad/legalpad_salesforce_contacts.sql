-- legalpad_salesforce_contacts.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'sales_legalpad',
    unique_key = 'contact_id',
    tags = ['legalpad']
  )
}}

select *
from {{ ref("stg_salesforce_legalpad__contact") }}
