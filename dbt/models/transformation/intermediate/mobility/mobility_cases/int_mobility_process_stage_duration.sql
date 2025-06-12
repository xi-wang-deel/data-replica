-- int_mobility_process_stage_duration

{{
  config(
    materialized = 'table',
    schema = 'mobility',
    unique_key = 'process_state_duration_id',
    tags = ['hourly', 'mobility']
  )
}}

with status as (
    select
        updates.process_id,
        status.process_status_name,
        contains(lower(status.process_status_kind), 'final') as is_last_stage,
        status.process_status_order,
        updates.created_at,
        updates.updated_at,
        updates.due_date,
        updates.sla_days,
        lag(status.process_status_name, 1) over (partition by updates.process_id order by updates.created_at desc) as next_status,
        lag(updates.created_at, 1) over (partition by updates.process_id order by updates.created_at desc) as next_status_updated_at, -- 23-05-2025 changed to using created_at. Future: change field_name
        datediff('minutes', updates.created_at, coalesce(next_status_updated_at, current_timestamp)) as minutes_in_status,
        datediff('days', updates.updated_at, coalesce(next_status_updated_at, current_timestamp)) > updates.sla_days as is_sla_breached
    from {{ ref('stg_deel_mobility__process_status_updates') }} as updates
        inner join {{ ref('stg_deel_mobility__process_statuses') }} as status
            on updates.process_status_id = status.process_status_id
),


agent_activity_events as (

    select
        process_id,
        date(created_at) as created_date,
        details:fullName as processing_agent_name
    from {{ ref('stg_deel_mobility__activity_events') }}
    where -- Most recent logic, updated April 2025
        action = 'assigned'
        and resource = 'agent'
        and process_id is not null

    union all

    select
        process_id,
        date(created_at) as created_date,
        details:fullName as processing_agent_name
    from {{ ref('stg_deel_mobility__activity_events') }}
    where -- Legacy logic, prior to change April 2025
        type = 'PERSON_ASSIGNMENT'
        and process_id is not null

),

joined as (
    select
        status.*,
        activity_events.processing_agent_name
    from status
        left join agent_activity_events as activity_events
            on
                status.process_id = activity_events.process_id
                and status.created_at <= activity_events.created_date
                and (
                    status.next_status_updated_at > activity_events.created_date
                    or status.next_status_updated_at is null
                )

),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['process_id', 'process_status_name', 'updated_at', 'next_status']) }} as process_state_duration_id,
        process_id,
        process_status_name,
        is_last_stage,
        process_status_order,
        due_date,
        sla_days,
        created_at,
        updated_at,
        next_status,
        next_status_updated_at,
        minutes_in_status,
        is_sla_breached,
        processing_agent_name
    from joined
    -- qualify to fix the pipeline while the product team fixes issues
    qualify row_number() over (partition by process_id, process_status_name, updated_at, next_status order by updated_at desc) = 1
)

select * from final
