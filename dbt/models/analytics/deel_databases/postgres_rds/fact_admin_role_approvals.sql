--fact_admin_role_approvals.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'postgres_rds',
    unique_key = 'admin_role_approval_id',
    tags = ['hourly', 'transform'],
    persist_docs = {"relation": true, "columns": true}
  )
}}

with final as (
    select *
    from {{ ref('stg_deel_public__admin_role_approvals') }}
)

select *
from final
