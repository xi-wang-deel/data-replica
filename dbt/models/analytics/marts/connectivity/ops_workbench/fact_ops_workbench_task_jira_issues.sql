-- fact_ops_workbench_task_jira_issues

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
        jira_issue_id,
        assignee_id,

        jira_issue_key,
        jira_issue_name,
        jira_issue_status,
        jira_issue_status_category,

        is_following_jira_updates,

        jira_issue_created_at,
        jira_issue_updated_at,
        linked_ticket_updated_at,

        jira_issue_comments
    from {{ ref('int_ops_workbench__task_jira_issues') }}

)

select *
from final
