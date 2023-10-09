-- vitally_tasks_api.sql

{{
  config(
    materialized = 'table',
    schema = 'success',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'task_id',
    tags = ['hourly'],
    persist_docs = {'relation': true, 'columns': true}
  )
}}

with vitally_tasks as (
    select *
    from {{ ref('stg_vitally_deel__tasks') }}
),

vitally_accounts as (
    select
        account_id,
        organization_id
    from {{ ref('stg_vitally_deel__accounts') }}
    where organization_id is not null
),

vitally_admins as (
    select
        user_id,
        email
    from {{ ref('stg_vitally_deel__admins') }}
),

vitally_categories as (
    select
        category_id,
        name
    from {{ ref('stg_vitally_deel__category') }}
),

final as (
    select
        -- IDs
        vt.task_id,
        vt.project_id,
        vt.account_id,
        vac.organization_id,
        vt.task_category_id,
        vt.task_assignee_id,

        -- Strings
        vt.task_vitally_link,
        vad.email as task_assignee_email,
        vt.task_name,
        vt.task_description,
        vcat.name as task_category_name,
        vt.project_name,

        -- Booleans
        vt.is_task_completed,
        vt.is_task_late,
        vt.is_task_overdue,
        vt.is_task_missing_due_date,
        vt.is_task_open,

        -- Dates
        vt.task_due_date,
        vt.task_completed_date,

        -- Timestamps
        vt.task_created_at,
        vt.task_completed_at,
        vt.task_tags
    from vitally_tasks as vt
        left join vitally_admins as vad
            on vad.user_id = vt.task_assignee_id
        left join vitally_accounts as vac
            on vac.account_id = vt.account_id
        left join vitally_categories as vcat
            on vcat.category_id = vt.task_category_id
)

select *
from final
