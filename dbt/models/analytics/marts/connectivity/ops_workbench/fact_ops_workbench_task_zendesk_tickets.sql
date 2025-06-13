-- fact_ops_workbench_task_zendesk_tickets

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'ops_workbench',
    tags = ['hourly']
) }}

with final as (

    select
        unique_key,
        task_id,
        zendesk_ticket_id,
        external_zendesk_ticket_id,
        requester_id,
        submitter_id,
        assignee_id,

        zendesk_ticket_status,
        zendesk_ticket_priority,
        zendesk_ticket_subject,
        zendesk_ticket_description,
        sync_status,

        comment_count,

        is_following_zendesk_updates,

        record_created_at,
        zendesk_ticket_created_at,
        zendesk_ticket_updated_at
    from {{ ref('int_ops_workbench__task_zendesk_tickets') }}

)

select *
from final
