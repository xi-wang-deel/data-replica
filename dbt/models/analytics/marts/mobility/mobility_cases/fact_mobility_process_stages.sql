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
            order by updated_at desc
        ) as rn
    from {{ ref('int_mobility_process_stage_duration') }}

),

aggregated as (

    select
        process_id,
        process_status_name,

        min(least(updated_at, created_at)) as stage_start_date,
        max(case when rn = 1 then next_status_updated_at end) as stage_completion_date,
        max(case when rn = 1 and next_status_updated_at is not null then 1 else 0 end) = 1 as stage_completed,
        sum(minutes_in_status) as minutes_in_status,
        max(case when rn = 1 then due_date end) as due_date,
        max(case when rn = 1 then sla_days end) as sla_days,
        max(case when rn = 1 then is_sla_breached end) as is_sla_breached,
        max(case when rn = 1 then processing_agent_name end) as processing_agent_name

    from base
    group by all

),

add_agent_process_info as (

    select
        aggregated.*,
        process.gm_agent,
        process.gm_agent_manager_name,
        (coalesce(process.process_status_name = aggregated.process_status_name, false)) as is_current_stage

    from aggregated
        left join {{ ref('int_mobility_processes') }} as process
            on aggregated.process_id = process.process_id

),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['process_id', 'process_status_name']) }} as process_stage_id,
        *
    from add_agent_process_info
)

select * from final
