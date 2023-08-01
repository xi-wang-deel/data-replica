-- vitally_tasks_api.sql

{{
  config(
    materialized = 'table',
    schema = 'success',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    unique_key = 'task_id',
    tags = ['hourly']
  )
}}

with vitally_tasks as (
    select *
    from {{ ref('stg_vitally_deel__tasks') }}
),

vitally_accounts as (
    select *
    from {{ ref('stg_vitally_deel__accounts') }}
    where organization_id is not null
),

vitally_admins as (
    select *
    from {{ ref('stg_vitally_deel__admins') }}
),

vitally_categories as (
    select *
    from {{ ref('stg_vitally_deel__category') }}
),

final as (
    select
        -- IDs
        vt.task_id,
        vt.project_id,
        vt.account_id,
        vac.organization_id,
        vt.category_id,
        vt.assignee_id,

        -- Strings
        vt.vitally_link,
        vad.email as assignee_email,
        vt.title,
        vt.description,
        vcat.name as category_name,
        vt.project_name,

        -- Dates
        vt.due_date,
        vt.completed_date,

        -- Timestamps
        vt.created_at,
        vt.tags
    from vitally_tasks as vt
        left join vitally_admins as vad
            on vad.user_id = vt.assignee_id
        left join vitally_accounts as vac
            on vac.account_id = vt.account_id
        left join vitally_categories as vcat
            on vcat.category_id = vt.category_id
    where vt.archived_at is null -- remove archived notes and tasks from fact table
)

select *
from final
