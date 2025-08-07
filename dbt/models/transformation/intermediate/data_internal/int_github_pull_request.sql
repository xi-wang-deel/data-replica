-- int_github_pull_request.sql

{{
  config(
    materialized = 'table',
    schema = 'data_internal',
    tags = ['daily', 'data_internal']
)
}}

with issue_labels as (
    select
        label.issue_id,
        listagg(label_name.name, '; ') within group (order by label_name.name) as labels
    from {{ ref('stg_github_deel__github_issue_label') }} as label
        left join {{ ref('stg_github_deel__github_label') }} as label_name
            on label.label_id = label_name.label_id
    group by 1
),

issue_merged as (
    select
        issue_id,
        merged_at
    from {{ ref('stg_github_deel__github_issue_merged') }}
),

final as (
    select
        pull_request.pull_request_id,
        pull_request.issue_id,
        pull_request.head_repo_id,
        pull_request.merge_commit_sha,
        pull_request.unique_key,
        pull_request.head_ref,
        pull_request.base_ref,
        pull_request.head_sha,
        pull_request.base_sha,
        pull_request.head_label,
        pull_request.base_label,
        pull_request.is_draft,
        pull_request.created_at,
        pull_request.updated_at,
        pull_request.closed_at,
        merged.merged_at,
        issue.user_id,
        issue.title,
        rtrim(regexp_substr(issue.title, '[A-Z]+-[0-9]+( |$)'), ' ') as jira_issue_key,
        coalesce(pull_request.base_ref like '%dev%', false) as is_dev,
        issue.body,
        issue.state, -- review if this is needed
        issue.issue_number,
        issue.closed_at as issue_closed_at, -- need to keep this one as for some reason for some PRs it is missing
        labels.labels
    from {{ ref('stg_github_deel__github_pull_request') }} as pull_request
        left join {{ ref('stg_github_deel__github_issue') }} as issue
            on pull_request.issue_id = issue.issue_id
        left join issue_labels as labels
            on issue.issue_id = labels.issue_id
        left join issue_merged as merged
            on pull_request.issue_id = merged.issue_id
)

select *
from final
