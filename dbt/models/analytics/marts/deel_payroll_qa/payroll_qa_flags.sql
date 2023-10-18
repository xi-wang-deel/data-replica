-- payroll_qa_flags.sql

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_payroll_qa',
    unique_key = 'flag_id',
    tags = ['daily'],
    persist_docs = {'relation': true, 'columns': true}
  )
}}

-- it is a view since it's just a select * from stg file for now
with final as (
    select *
    from {{ ref('stg_deel_payroll_qa__flags') }}
)

select *
from final
