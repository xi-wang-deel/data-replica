-- stg_deel_ops_workbench__jira_issues

{{
  config(
    materialized = 'view',
    schema = 'deel_ops_workbench',
    tags = ['hourly']
  )
}}

with final as (

    select
        id as jira_issue_id,
        assignee_id,

        key as jira_issue_key,
        name as jira_issue_name,
        lower(status) as jira_issue_status,
        lower(status_category) as jira_issue_status_category,

        created_at::timestamp_tz as jira_issue_created_at,
        updated_at::timestamp_tz as jira_issue_updated_at,

        iff(comments = '[]', null, comments) as jira_issue_comments

    from {{ source('deel_ops_workbench_stream', 'jira_issues') }}
    where "_meta/op" != 'd'

)

select *
from final
