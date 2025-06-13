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
    select *
    from {{ ref('int_zendesk_support_deel__ticket_metrics') }}
),

stg_groups as (
    select *
    from {{ ref('stg_zendesk_support_deel__groups') }}
),

all_tasks as (
    select
        t.ticket_id::string as task_id,
        g.ops_department as team,
        coalesce(g.operational_unit, team) as operational_unit,
        case
            when t.escalated_from_ticket_id_cleaned is not null or t.transferred_from_ticket_id_cleaned is not null
                then 'internal_escalation'
            else replace(t.outbound_inbound, '_ticket')
        end || '_support' as task_type,
        coalesce(
            lower(replace(t.custom_fincrime_ops_case_category, ' ', '_')), -- null for non fincrime tickets
            iff(t.is_long_process, 'long_process_support', 'regular_support')
        ) as task_subtype,
        t.created_at as started_at,
        t.solved_at as completed_at,
        datediff(second, t.created_at, t.solved_at) as time_to_complete_calendar_seconds,
        m.resolution_time_calendar_seconds,
        m.requester_wait_time_calendar_seconds as processing_time_calendar_seconds,
        m.resolution_time_business_seconds,
        m.requester_wait_time_business_seconds as processing_time_business_seconds,
        m.resolution_time_sla_target_in_minutes * 60 as resolution_time_sla_target_seconds,
        -- for long process tickets, some of the SLAs have not been configured correctly and we have a custom field instead.
        -- TODO: move this upstream to int_ticket_metrics
        iff(
            t.is_long_process,
            coalesce(m.requester_wait_time_sla_target_in_minutes * 60, t.long_process_sla_business_hours * 3600),
            m.requester_wait_time_sla_target_in_minutes * 60
        ) as processing_time_sla_target_seconds,
        m.is_resolution_time_sla_target_in_business_hours,
        iff(
            t.is_long_process and t.long_process_sla_business_hours is not null,
            coalesce(m.is_requester_wait_time_sla_target_in_business_hours, true),
            m.is_requester_wait_time_sla_target_in_business_hours
        ) as is_processing_time_sla_target_in_business_hours,
        m.resolution_time_breached_at is not null as is_resolution_time_sla_breached,
        (
            m.requester_wait_time_breached_at is not null
            or processing_time_sla_target_seconds < processing_time_business_seconds
        ) as is_processing_time_sla_breached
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
        task_id,

        -- Strings
        'zendesk' as tool,
        'ticket_id' as task_id_type,
        team,
        operational_unit,
        task_type,
        task_subtype,

        -- Numerics
        time_to_complete_calendar_seconds,
        resolution_time_calendar_seconds,
        processing_time_calendar_seconds,
        resolution_time_business_seconds,
        processing_time_business_seconds,
        resolution_time_sla_target_seconds,
        processing_time_sla_target_seconds,

        -- Timestamps
        started_at,
        completed_at,

        -- Booleans
        is_resolution_time_sla_target_in_business_hours,
        is_processing_time_sla_target_in_business_hours,
        is_resolution_time_sla_breached,
        is_processing_time_sla_breached,

        -- Primary key
        {{ dbt_utils.generate_surrogate_key(['task_id', 'task_id_type', 'task_type']) }} as unique_key

    from all_tasks
)

select *
from final
