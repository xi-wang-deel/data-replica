-- fact_hris_termination_details.sql

{{
  config(
    materialized = 'table',
    unique_key = 'termination_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'contracts',
    tags = ['hourly']
  )
}}

with final as (
    select *
    from {{ ref('int_hris_termination_details') }}
)

select *
from final
