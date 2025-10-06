-- fact_mobility_process_stage_duration

{{
  config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'process_state_duration_id',
    tags = ['hourly', 'mobility']
  )
}}

with final as (
    select *
    from {{ ref('int_mobility_process_stage_duration') }}
)

select * from final
