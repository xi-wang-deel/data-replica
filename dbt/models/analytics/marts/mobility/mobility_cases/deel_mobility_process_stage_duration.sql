-- deel_mobility_process_stage_duration.sql

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'process_state_duration_id',
    tags = ['hourly']
  )
}}

with final as (
    select
        process_state_duration_id,
        process_id,
        process_status_name,
        is_last_stage,
        updated_at,
        next_status,
        next_status_updated_at,
        minutes_in_status
    from
        {{ ref('int_deel_mobility__process_stage_duration') }}
)

select *
from
    final
