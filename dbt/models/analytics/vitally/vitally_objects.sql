{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "vitally",
    tags = ["hourly", "success"]
) }}


select
    vt.task_id as object_id,
    vt.account_id,
    vt.category_id,
    vt.assigned_to as assignee_id,
    'Task' as type,
    vt.name as subject,
    vt.created_at,
    vt.due_date,
    vt.completed_at,
    vt.description,
    vt.tags,
    vt.projects
from transformation.dbt_vitally.vitally_api_tasks vt

union all

select
    vn.note_id as object_id,
    vn.accountid as account_id,
    vn.category_id,
    vn.author_id as assignee_id,
    'Note' as type,
    vn.subject as subject,
    vn.created_at,
    vn.note_date as due_date,
    null as completed_at,
    vn.note as description,
    vn.tags,
    null as projects
from transformation.dbt_vitally.vitally_api_notes vn
