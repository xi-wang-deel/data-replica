-- int_ops_workbench__task_zendesk_tickets

{{ config(
    materialized = 'table',
    schema = 'connectivity',
    tags = ['hourly']
) }}

with task_zendesk_tickets as (

    select *
    from {{ ref('stg_deel_ops_workbench__tasks_zendesk_tickets') }}

),

zendesk_tickets as (

    select *
    from {{ ref('stg_deel_ops_workbench__zendesk_tickets') }}

),

ops_workbench_tasks as (

    select *
    from {{ ref('int_ops_workbench_tasks') }}

),

final as (

    select
        task_zendesk_tickets.unique_key,
        task_zendesk_tickets.task_id,
        task_zendesk_tickets.zendesk_ticket_id,
        zendesk_tickets.external_zendesk_ticket_id,
        zendesk_tickets.requester_id,
        zendesk_tickets.submitter_id,
        zendesk_tickets.assignee_id,

        zendesk_tickets.zendesk_ticket_status,
        zendesk_tickets.zendesk_ticket_priority,
        zendesk_tickets.zendesk_ticket_subject,
        zendesk_tickets.zendesk_ticket_description,
        zendesk_tickets.sync_status,
        ops_workbench_tasks.status as task_status,
        ops_workbench_tasks.source_type,
        case
            when contains(ops_workbench_tasks.team_name, 'GSC')
                then 'GSC'
            when contains(ops_workbench_tasks.team_name, 'FinCrime')
                then 'FinCrime'
            when contains(ops_workbench_tasks.team_name, 'HRX')
                then 'HR Experience'
            when contains(ops_workbench_tasks.team_name, 'PaymentOps')
                then 'Payment Operations'
            when ops_workbench_tasks.team_name in ('Mobility', 'Finance', 'Legal', 'Credit Control')
                then ops_workbench_tasks.team_name
            else 'Other'
        end as standardized_team_name,

        zendesk_tickets.comment_count,

        task_zendesk_tickets.is_following_zendesk_updates,
        case
            when abs(datediff(second, ops_workbench_tasks.created_at, zendesk_tickets.zendesk_ticket_created_at)) < 120
                then 'parallel'
            when ops_workbench_tasks.created_at > zendesk_tickets.zendesk_ticket_created_at
                then 'zendesk_to_workbench'
            when ops_workbench_tasks.created_at < zendesk_tickets.zendesk_ticket_created_at
                then 'workbench_to_zendesk'
        end as link_direction,

        -- Timestamps
        task_zendesk_tickets.record_created_at,
        zendesk_tickets.zendesk_ticket_created_at,
        zendesk_tickets.zendesk_ticket_updated_at,
        ops_workbench_tasks.created_at as task_created_at,
        ops_workbench_tasks.completed_at as task_completed_at

    from task_zendesk_tickets
        inner join zendesk_tickets
            on task_zendesk_tickets.zendesk_ticket_id = zendesk_tickets.zendesk_ticket_id
        inner join ops_workbench_tasks
            on task_zendesk_tickets.task_id = ops_workbench_tasks.task_id

)

select *
from final
