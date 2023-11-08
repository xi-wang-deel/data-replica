-- gainsight_task.sql

{{
  config(
    materialized = 'table',
    schema = 'success',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    tags = ['gainsight'],
    persist_docs = {'relation': true, 'columns': true}
  )
}}

with task as (
    select *
    from {{ ref('stg_gainsight_deel__cs_task') }}
),

task_picklist as (
    select *
    from {{ ref('stg_gainsight_deel__da_picklist') }}
    where category like 'task_%'
),

final as (
    select
        -- IDs
        task.task_id,
        task.cta_id,
        task.creator_id,
        task.playbook_task_id,
        task.priority_id,
        task.parent_id,
        task.type_id,
        task.company_id,
        task.status_id,
        task.playbook_id,

        -- Strings
        task.source,
        task.task_name,
        task.close_source,
        task.description,
        task.entity_type,
        task.over_due_type,
        task_type.picklist_name as task_type,
        task_priority.picklist_name as task_priority,
        task_status.picklist_name as task_status,

        -- Numbers
        task.days_past_due_date,
        task.display_order,

        -- Booleans
        task.is_overdue,
        task.is_closed,

        -- Dates
        task.start_date,
        task.due_date,
        task.original_due_date,
        task.created_date,

        -- Timestamps
        task.updated_at,
        task.created_at,
        task._fivetran_synced

    from
        task
        left join task_picklist as task_status
            on task.status_id = task_status.picklist_id
        left join task_picklist as task_priority
            on task.priority_id = task_priority.picklist_id
        left join task_picklist as task_type
            on task.type_id = task_type.picklist_id
)

select *
from final
