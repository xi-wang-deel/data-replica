-- fact_mobility_process_stages

{{
  config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'mobility',
    unique_key = 'process_state_duration_id',
    tags = ['hourly', 'mobility']
  )
}}

with base as (

    select *
    from {{ ref('int_mobility_process_stage_duration') }}

),

aggregated as (

    select
        process_id,
        process_status_name,

        min(updated_at) as stage_start_date,
        max(next_status_updated_at) as stage_completion_date,
        max(case when next_status_updated_at is not null then 1 else 0 end) = 1 as stage_completed,
        sum(minutes_in_status) as minutes_in_status,
        max(due_date) as due_date,
        max(sla_days) as sla_days,
        max(is_sla_breached) as is_sla_breached

    from base
    group by process_id, process_status_name

),

add_agent_info as (

    select
        aggregated.*,
        process.gm_agent,
        process.gm_agent_manager_name

    from aggregated
        left join {{ ref('int_mobility_processes') }} as process
            on process.process_id = aggregated.process_id

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['process_id', 'process_status_name']) }} as process_stage_id,
        *
    from add_agent_info
)

select * from final
