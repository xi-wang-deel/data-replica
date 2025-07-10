-- int_mobility_process_stage_duration

{{
  config(
    materialized = 'table',
    schema = 'mobility',
    unique_key = 'process_state_duration_id',
    tags = ['hourly', 'mobility']
  )
}}

with due_dates as (
    select distinct
        process_id,
        process_status_id,
        created_at,
        due_date,
        sla_days
    from {{ ref('stg_deel_mobility__process_status_updates') }}
    where sla_days is not null
),

processes_with_sla as (
-- getting only one SLA per stage change
    select
        ps.process_id,
        ps.process_status_id,
        ps.created_at,
        dd.due_date,
        dd.sla_days
    from
        {{ ref('stg_deel_mobility__process_status_updates') }} as ps
        left join due_dates as dd
            on
                ps.process_id = dd.process_id
                and
                ps.process_status_id = dd.process_status_id
                and
                ps.created_at <= dd.created_at
    qualify row_number() over (partition by ps.process_status_id, ps.created_at order by dd.due_date asc) = 1
),

clean_process_updates as (
-- only getting the first row for each stage change
    select
        process_id,
        process_status_id,
        created_at,
        due_date,
        sla_days
    from processes_with_sla
    qualify
        lag(process_status_id, -1) over (partition by process_id order by created_at desc) <> process_status_id
        or
        lag(process_status_id, -1) over (partition by process_id order by created_at desc) is null
),

status as (
    select
        updates.process_id,
        updates.process_status_id,
        replace(status.process_status_friendly_name, ' ', '_') as process_status_name, -- Replace spaces with underscores
        contains(lower(status.process_status_kind), 'final') as is_last_stage,
        status.process_status_order,
        updates.created_at,
        updates.due_date,
        updates.sla_days,
        dateadd('days', updates.sla_days, updates.created_at) as sla_due_date,
        lag(status.process_status_friendly_name, 1) over (partition by updates.process_id order by updates.created_at desc) as next_status,
        lag(updates.created_at, 1) over (partition by updates.process_id order by updates.created_at desc) as next_status_updated_at, -- 23-05-2025 changed to using created_at. Future: change field_name
        datediff('minutes', updates.created_at, coalesce(next_status_updated_at, current_timestamp)) as minutes_in_status,
        datediff('days', updates.created_at, coalesce(next_status_updated_at, current_timestamp)) > updates.sla_days as is_sla_breached,
        next_status is not null as is_stage_completed
    from clean_process_updates as updates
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
        lower(action) = 'assigned'
        and lower(resource) = 'agent'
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
        activity_events.processing_agent_name::varchar as processing_agent_name
    from status
        left join agent_activity_events as activity_events
            on
                status.process_id = activity_events.process_id
                and status.created_at <= activity_events.created_date
                and (
                    status.next_status_updated_at > activity_events.created_date
                    or status.next_status_updated_at is null
                )
    qualify
        row_number()
            over (
                partition by status.process_id, status.process_status_name, status.created_at, status.next_status
                order by activity_events.processing_agent_name desc nulls last
            )
        = 1
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['process_id', 'process_status_name', 'created_at', 'next_status']) }} as process_state_duration_id,
        *
    from joined
)

select *
from final
