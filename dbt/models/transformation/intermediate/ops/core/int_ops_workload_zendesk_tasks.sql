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

int_deel_employees as (
    select *
    from {{ ref('int_deel_employees') }}
),

ticket_fields_formatted as (
    select
        t.ticket_id,
        g.ops_department,
        g.operational_unit,
        t.is_long_process,
        t.via_channel_category,
        t.created_at,
        t.solved_at,
        t.status,
        t.assignee_id,
        iff(
            t.is_long_process and t.long_process_sla_business_hours is not null,
            true,
            false
        ) as use_custom_field_long_process_sla,
        m.processing_time_calendar_seconds,
        m.processing_time_business_seconds,
        m.resolution_time_calendar_seconds,
        m.resolution_time_business_seconds,
        iff(
            use_custom_field_long_process_sla,
            t.long_process_sla_business_hours * 3600,
            m.resolution_time_sla_target_in_minutes * 60
        ) as resolution_time_sla_target_seconds_with_long_process,
        iff(
            use_custom_field_long_process_sla,
            t.long_process_sla_business_hours * 3600,
            m.processing_time_sla_target_in_minutes * 60
        ) as processing_time_sla_target_seconds_with_long_process,
        iff(
            use_custom_field_long_process_sla,
            true,
            m.is_resolution_time_sla_target_in_business_hours
        ) as is_resolution_time_sla_target_in_business_hours,
        iff(
            use_custom_field_long_process_sla,
            true,
            m.is_processing_time_sla_target_in_business_hours
        ) as is_processing_time_sla_target_in_business_hours,
        iff(
            use_custom_field_long_process_sla,
            resolution_time_sla_target_seconds_with_long_process < m.resolution_time_business_seconds,
            m.resolution_time_breached_at is not null
        ) as is_resolution_time_sla_breached,
        iff(
            use_custom_field_long_process_sla,
            processing_time_sla_target_seconds_with_long_process < m.processing_time_business_seconds,
            m.is_processing_time_sla_breached
        ) as is_processing_time_sla_breached,
        iff(
            use_custom_field_long_process_sla,
            'Long Process Custom Field',
            m.resolution_time_sla_name
        ) as resolution_time_sla_name,
        iff(
            use_custom_field_long_process_sla,
            'Long Process Custom Field',
            m.processing_time_sla_name
        ) as processing_time_sla_name
    from int_tickets as t
        left join int_ticket_metrics as m
            on t.ticket_id = m.ticket_id
        left join stg_groups as g
            on t.group_id = g.group_id
),

all_tasks as (
    select
        t.ticket_id::string as task_id,
        t.ops_department as team,
        coalesce(t.operational_unit, team) as operational_unit,
        iff(t.is_long_process, 'long_process_support', 'regular_support') as task_type,
        'zendesk_' || t.via_channel_category as task_subtype,
        t.status,
        t.created_at as started_at,
        t.solved_at as completed_at,
        t.assignee_id,
        datediff(second, t.created_at, t.solved_at) as time_to_complete_calendar_seconds,
        t.resolution_time_calendar_seconds,
        t.processing_time_calendar_seconds,
        t.resolution_time_business_seconds,
        t.processing_time_business_seconds,
        t.processing_time_sla_target_seconds_with_long_process as processing_time_sla_target_seconds,
        t.resolution_time_sla_target_seconds_with_long_process as resolution_time_sla_target_seconds,
        t.is_resolution_time_sla_target_in_business_hours,
        t.is_processing_time_sla_target_in_business_hours,
        t.is_resolution_time_sla_breached,
        t.is_processing_time_sla_breached,
        t.resolution_time_sla_name,
        t.processing_time_sla_name
    from ticket_fields_formatted as t
    where ops_department is not null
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
        null as country_code,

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
        null as is_on_time_completion_sla_breached,
        false as was_ai_involved,
        false as was_fully_ai_handled,

        -- Primary key
        {{ dbt_utils.generate_surrogate_key(['t.task_id', 'task_id_type', 't.task_type']) }} as unique_key

    from all_tasks as t

        left join int_deel_employees as e
            on t.assignee_id = e.zendesk_user_id

    where t.processing_time_calendar_seconds > 0
)

select *
from final
