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
    select
        process_state_duration_id,
        process_id,
        process_status_name,
        is_last_stage,
        process_status_order,
        updated_at,
        next_status,
        next_status_updated_at,
        minutes_in_status
    from {{ ref('int_mobility_process_stage_duration') }}
)

select * from final
