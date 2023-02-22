-- legalpad_visa_case_history.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'case_snapshot_record_id',
    tags = ['legalpad']
  )
}}

with case_history as (
    select *
    from {{ ref("stg_salesforce_legalpad__case_snapshot") }}
)

select *
from case_history
