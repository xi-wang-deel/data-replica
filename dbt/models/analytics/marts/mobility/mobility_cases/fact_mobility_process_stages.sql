-- fact_mobility_process_stages

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'process_state_duration_id',
    tags = ['hourly', 'mobility'],
    persist_docs={"relation": true, "columns": true}
  )
}}

with base as (

    select
        *,
        row_number() over (
            partition by process_id, process_status_name
            order by created_at desc
        ) as rn
    from {{ ref('int_mobility_process_stage_duration') }}

),

aggregated as (

    select
        process_id,
        process_status_name,
        min(created_at) as stage_start_date,
        max(case when rn = 1 then next_status_updated_at end) as stage_completion_date,
        max(case when rn = 1 then is_stage_completed end) = 1 as is_stage_completed,
        sum(minutes_in_status) as minutes_in_status,
        max(case when rn = 1 then processing_agent_name end) as processing_agent_name

    from base
    group by all

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['process_id', 'process_status_name']) }} as process_stage_id,
        *
    from aggregated
)

select * from final
