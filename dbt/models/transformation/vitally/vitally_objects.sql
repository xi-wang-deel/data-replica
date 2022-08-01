{{ config(
    materialized = "table",
    schema = "vitally",
    tags = ["hourly", "success"]
) }}


select
    vt.task_id as object_id,
    vt.account_id,
    va.organization_id,
    vt.category_id,
    vcat.name as category_name,
    vt.assigned_to as assignee_id,
    vu.name as assignee_name,
    vu.email as assignee_email,
    'Task' as type,
    vt.name as subject,
    vt.created_at,
    vt.due_date,
    vt.completed_at,
    vt.description,
    vt.tags,
    vt.projects
from {{ ref('vitally_api_tasks') }} vt
    left join {{ ref('vitally_api_category') }} vcat
        on vcat.categoryid = vt.category_id
    left join {{ ref('vitally_api_user') }} vu
        on vu.user_id = vt.assigned_to
    left join {{ ref('vitally_api_accounts') }} va
        on va.account_id = vt.account_id

union all

select
    vn.note_id as object_id,
    vn.accountid as account_id,
    va.organization_id,
    vn.category_id,
    vcat.name as category_name,
    vn.author_id as assignee_id,
    vu.name as assignee_name,
    vu.email as assignee_email,
    'Note' as type,
    vn.subject as subject,
    vn.created_at,
    vn.note_date as due_date,
    null as completed_at,
    vn.note as description,
    vn.tags,
    null as projects
from {{ ref('vitally_api_notes') }} vn
    left join {{ ref('vitally_api_category') }} vcat
        on vcat.categoryid = vn.category_id
    left join {{ ref('vitally_api_user') }} vu
        on vu.user_id = vn.author_id
    left join {{ ref('vitally_api_accounts') }} va
        on va.account_id = vn.accountid
