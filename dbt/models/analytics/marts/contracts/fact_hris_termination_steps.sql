-- fact_hris_termination_steps.sql

{{
  config(
    materialized = 'table',
    unique_key = 'unique_key',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'contracts',
    tags = ['hourly']
  )
}}

with final as (
    select
        unique_key,
        termination_details_id,
        action,
        is_current_step,
        is_final_step,
        created_at,
        minutes_in_step
    from {{ ref('int_hris_termination_step_duration') }}
)

select *
from final
