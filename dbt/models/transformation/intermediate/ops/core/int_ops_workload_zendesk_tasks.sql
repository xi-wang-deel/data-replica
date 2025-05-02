-- int_ops_workload_zendesk_tasks.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['hourly']
) }}

with int_tickets as (
    select *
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
        lower(replace(t.custom_fincrime_ops_case_category, ' ', '_')) as task_subtype, -- null for non fincrime tickets
        t.created_at as started_at,
        t.solved_at as completed_at,
        m.resolution_time_calendar_seconds / 3600.0 as duration_hours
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
        duration_hours,

        -- Timestamps
        started_at,
        completed_at,

        -- Primary key
        {{ dbt_utils.generate_surrogate_key(['task_id', 'task_id_type', 'task_type']) }} as unique_key

    from all_tasks
)

select *
from final
