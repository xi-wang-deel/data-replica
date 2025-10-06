-- int_ops_workbench__task_jira_issues

{{ config(
    materialized = 'table',
    schema = 'connectivity',
    tags = ['hourly']
) }}

with task_jira_issues as (

    select
        unique_key,
        task_id,
        jira_issue_id,
        is_following_jira_updates,
        updated_at
    from {{ ref('stg_deel_ops_workbench__task_jira_issues') }}

),

jira_issues as (

    select *
    from {{ ref('stg_deel_ops_workbench__jira_issues') }}

),

final as (

    select
        task_jira_issues.unique_key,
        task_jira_issues.task_id,
        task_jira_issues.jira_issue_id,
        jira_issues.assignee_id,

        jira_issues.jira_issue_key,
        jira_issues.jira_issue_name,
        jira_issues.jira_issue_status,
        jira_issues.jira_issue_status_category,

        task_jira_issues.is_following_jira_updates,

        jira_issues.jira_issue_created_at,
        jira_issues.jira_issue_updated_at,
        task_jira_issues.updated_at as linked_ticket_updated_at,

        jira_issues.jira_issue_comments

    from task_jira_issues
        inner join jira_issues
            on task_jira_issues.jira_issue_id = jira_issues.jira_issue_id

)

select *
from final
