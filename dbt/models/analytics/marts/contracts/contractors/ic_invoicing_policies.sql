-- ic_invoicing_policies.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'work_statement_payment_policy_id',
    schema = 'contracts',
    tags = ['daily']
  )
}}

with final as (
    select *
    from {{ ref('stg_deel_public__work_statement_payment_policies') }}
)

select *
from final
