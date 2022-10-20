{{ config(
    materialized = 'table',
    schema = 'vitally',
    unique_key = 'vitally_object_id',
    tags = ['hourly', 'success']
) }}

-- Description:
-- This table is designed for seeing the tasks and notes from the vitally api output. This provides a single source for tracking vitally productivity.
-- The purpose of this source is to provide a base level to build analytical aggregations.

select
    vt.task_id as vitally_object_id,
    vt.account_id,
    va.organization_id,
    vt.category_id,
    vcat.name as category_name,
    vt.assigned_to as assignee_id,
    vu.name as assignee_name,
    vu.email as assignee_email, -- include emails for join to interal deel users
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
    left join {{ ref('vitally_api_admins') }} vu
        on vu.user_id = vt.assigned_to
    left join {{ ref('vitally_api_accounts') }} va
        on va.account_id = vt.account_id

union all -- union the tasks and notes into a single source

select
    vn.note_id as vitally_object_id,
    vn.accountid as account_id,
    va.organization_id,
    vn.category_id,
    vcat.name as category_name,
    vn.author_id as assignee_id,
    vu.name as assignee_name,
    vu.email as assignee_email, -- include emails for join to interal deel users
    'Note' as type,
    vn.subject as subject,
    vn.created_at,
    vn.note_date as due_date, -- use the note date as the due_date
    null as completed_at, -- there is NO completed at field - we use the due date to assume a note past its date is complete
    vn.note as description,
    vn.tags,
    null as projects
from {{ ref('vitally_api_notes') }} vn
    left join {{ ref('vitally_api_category') }} vcat
        on vcat.categoryid = vn.category_id
    left join {{ ref('vitally_api_admins') }} vu
        on vu.user_id = vn.author_id
    left join {{ ref('vitally_api_accounts') }} va
        on va.account_id = vn.accountid
