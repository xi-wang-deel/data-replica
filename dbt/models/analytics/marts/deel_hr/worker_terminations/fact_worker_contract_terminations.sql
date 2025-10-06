-- fact_worker_contract_terminations

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'deel_hr',
    tags = ['daily']
  )
}}

with worker_terminations as (

    select * from {{ ref('int_deel_hr_worker_contract_terminations') }}
),

final as (

    select * from worker_terminations
)

select * from final
