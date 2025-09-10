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

outliers as (
    select
        date_trunc('month', stage_completion_date::date) as completion_month,
        process_status_name,
        count(distinct process_id) as number_processes
    from aggregated
    group by 1, 2
),

final as (

    select
        {{ dbt_utils.generate_surrogate_key(['ag.process_id', 'ag.process_status_name']) }} as process_stage_id,
        ag.process_id,
        ag.process_status_name,
        ag.stage_start_date,
        ag.stage_completion_date,
        ag.is_stage_completed,
        ag.minutes_in_status,
        ag.processing_agent_name,
        div0(
            row_number() over (
                partition by date_trunc('month', ag.stage_completion_date::date), ag.process_status_name
                order by ag.minutes_in_status asc
            ),
            o.number_processes
        ) as minutes_in_status_percentile
    from
        aggregated as ag
        left join outliers as o
            on
                date_trunc('month', ag.stage_completion_date::date) = o.completion_month
                and
                ag.process_status_name = o.process_status_name
)

select * from final
