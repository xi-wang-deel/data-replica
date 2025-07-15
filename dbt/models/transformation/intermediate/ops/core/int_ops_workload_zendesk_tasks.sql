-- int_ops_workload_zendesk_tasks.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['hourly']
) }}

with int_tickets as (
    select
        *,
        contains(all_tags_aggregated, 'long_process') as is_long_process
    from {{ ref('int_zendesk_support_deel__tickets') }}
    where exclude_from_analytics = false
),

int_ticket_metrics as (
    select
        *,
        -- the fields below are used for cases where agent work time has an SLA but requester wait time does not.
        -- as both of these are processing time SLAs, we take requester wait time where available, otherwise we take agent work time
        -- we surface the metric name in SLA name so that its clear which metric is being considered
        coalesce(requester_wait_time_sla_target_in_minutes, agent_work_time_sla_target_in_minutes) as coalesce_processing_time_sla_target_minutes,
        coalesce(is_requester_wait_time_sla_target_in_business_hours, is_agent_work_time_sla_target_in_business_hours)
            as coalesce_processing_time_sla_in_business_hours,
        case
            when requester_wait_time_sla_target_in_minutes is not null
                then 'requester_wait_time'
            when agent_work_time_sla_target_in_minutes is not null
                then 'agent_work_time'
        end as processing_time_sla_applied,
        coalesce(requester_wait_time_sla_name, agent_work_time_sla_name)
        || ' ('
        || processing_time_sla_applied
        || ')'
            as coalesce_processing_time_sla_name,
        case
            when processing_time_sla_applied = 'requester_wait_time'
                then requester_wait_time_calendar_seconds
            when processing_time_sla_applied = 'agent_work_time'
                then agent_work_time_calendar_seconds
        end as coalesce_processing_time_calendar_seconds,
        case
            when processing_time_sla_applied = 'requester_wait_time'
                then requester_wait_time_business_seconds
            when processing_time_sla_applied = 'agent_work_time'
                then agent_work_time_business_seconds
        end as coalesce_processing_time_business_seconds,
        case
            when processing_time_sla_applied = 'requester_wait_time'
                then requester_wait_time_breached_at
            when processing_time_sla_applied = 'agent_work_time'
                then agent_work_time_breached_at
        end as coalesce_processing_time_breached_at
    from {{ ref('int_zendesk_support_deel__ticket_metrics') }}
),

stg_groups as (
    select *
    from {{ ref('stg_zendesk_support_deel__groups') }}
),

int_deel_employees as (
    select *
    from {{ ref('int_deel_employees') }}
),

all_tasks as (
    select
        t.ticket_id::string as task_id,
        g.ops_department as team,
        coalesce(g.operational_unit, team) as operational_unit,
        iff(t.is_long_process, 'long_process_support', 'regular_support') as task_type,
        'zendesk_' || t.via_channel_category as task_subtype,
        t.status,
        t.created_at as started_at,
        t.solved_at as completed_at,
        t.assignee_id,
        datediff(second, t.created_at, t.solved_at) as time_to_complete_calendar_seconds,
        m.resolution_time_calendar_seconds,
        m.coalesce_processing_time_calendar_seconds as processing_time_calendar_seconds,
        m.resolution_time_business_seconds,
        m.coalesce_processing_time_business_seconds as processing_time_business_seconds,
        -- for long process tickets, some of the SLAs have not been configured correctly and we have a custom field instead.
        -- TODO: move this upstream to int_ticket_metrics
        iff(
            t.is_long_process and t.long_process_sla_business_hours is not null,
            true,
            false
        ) as use_custom_field_long_process_sla,
        iff(
            use_custom_field_long_process_sla,
            t.long_process_sla_business_hours * 3600,
            m.coalesce_processing_time_sla_target_minutes * 60
        ) as processing_time_sla_target_seconds,
        iff(
            use_custom_field_long_process_sla,
            t.long_process_sla_business_hours * 3600,
            m.resolution_time_sla_target_in_minutes * 60
        ) as resolution_time_sla_target_seconds,
        iff(
            use_custom_field_long_process_sla,
            true,
            m.is_resolution_time_sla_target_in_business_hours
        ) as is_resolution_time_sla_target_in_business_hours,
        iff(
            use_custom_field_long_process_sla,
            true,
            m.coalesce_processing_time_sla_in_business_hours
        ) as is_processing_time_sla_target_in_business_hours,
        iff(
            use_custom_field_long_process_sla,
            resolution_time_sla_target_seconds < m.resolution_time_business_seconds,
            m.resolution_time_breached_at is not null
        ) as is_resolution_time_sla_breached,
        iff(
            use_custom_field_long_process_sla,
            processing_time_sla_target_seconds < processing_time_business_seconds,
            m.coalesce_processing_time_breached_at is not null
        ) as is_processing_time_sla_breached,
        iff(
            use_custom_field_long_process_sla,
            'Long Process Custom Field',
            m.resolution_time_sla_name
        ) as resolution_time_sla_name,
        iff(
            use_custom_field_long_process_sla,
            'Long Process Custom Field',
            m.coalesce_processing_time_sla_name -- include which metric
        ) as processing_time_sla_name
    from int_tickets as t
        left join int_ticket_metrics as m
            on t.ticket_id = m.ticket_id
        left join stg_groups as g
            on t.group_id = g.group_id
    where g.ops_department is not null
),

final as (
    select
        -- IDs
        t.task_id,
        t.assignee_id::string as tool_assignee_id,
        e.deel_user_id::string as deel_user_assignee_id,

        -- Strings
        'zendesk' as tool,
        'ticket_id' as task_id_type,
        t.team,
        t.operational_unit,
        t.task_type,
        t.task_subtype,
        t.resolution_time_sla_name,
        t.processing_time_sla_name,
        e.deel_work_email as assignee_email,
        t.status as tool_status,

        -- Numerics
        t.time_to_complete_calendar_seconds,
        t.resolution_time_calendar_seconds,
        t.processing_time_calendar_seconds,
        t.resolution_time_business_seconds,
        t.processing_time_business_seconds,
        t.resolution_time_sla_target_seconds,
        t.processing_time_sla_target_seconds,

        -- Timestamps
        t.started_at,
        t.completed_at,
        null as sla_target_at,

        -- Booleans
        t.is_resolution_time_sla_target_in_business_hours,
        t.is_processing_time_sla_target_in_business_hours,
        t.is_resolution_time_sla_breached,
        t.is_processing_time_sla_breached,

        -- Primary key
        {{ dbt_utils.generate_surrogate_key(['t.task_id', 'task_id_type', 't.task_type']) }} as unique_key

    from all_tasks as t

        left join int_deel_employees as e
            on t.assignee_id = e.zendesk_user_id

    where t.processing_time_calendar_seconds > 0
)

select *
from final
