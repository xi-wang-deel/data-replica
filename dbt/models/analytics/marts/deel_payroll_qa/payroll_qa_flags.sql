-- payroll_qa_flags.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'core_payroll',
    unique_key = 'flag_id',
    tags = ['daily'],
    persist_docs = {'relation': true, 'columns': true}
  )
}}

with final as (
    select *
    from {{ ref('stg_deel_payroll_qa__flags') }}
)

select *
from final
