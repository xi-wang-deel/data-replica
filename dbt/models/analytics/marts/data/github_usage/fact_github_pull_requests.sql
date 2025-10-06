--fact_github_pull_requests.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_internal',
    tags = ['daily']
) }}

{% set file_extension =
    (
    'tsx',
    'js',
    'ts',
    'json',
    'sql',
    'md',
    'jsx',
    'py',
    'lkml',
    'lookml',
    'yml',
    'yaml',
    'html',
    'css'
    )
%}

with pull_requests as (
    select *
    from {{ ref('int_github_pull_request') }}
),

all_commits as (
    select * from {{ ref('int_github_commit') }}
    where not (merge_commit = true and merge_onto_main_commit = false) -- Exclude imported merge commits
),

commits as (
    select all_commits.* from all_commits
        left join pull_requests
            on all_commits.pull_request_id = pull_requests.pull_request_id
    qualify row_number() over (partition by all_commits.commit_sha order by all_commits.author_commit desc, pull_requests.merged_at asc) = 1 -- For commits in multiple PRs, keep the only the first one prioritizing by author and merged date
),

repository as (
    select * from {{ ref('dim_github_repository') }}
),

users as (
    select * from {{ ref('dim_github_user') }}
),

cursor_daily_usage as (
    select * from {{ ref('int_cursor_daily_usage') }}
),

cursor_first_active_date as (
    select
        user_email,
        min(usage_date) as first_active_on_cursor_date
    from cursor_daily_usage
    group by 1
),

-- Get changes made on each pull request using the summary from the final merge commit
changes_by_pr as (
    select
        c.pull_request_id as pull_request_id,
        c.lines_added as lines_added,
        c.lines_changed as lines_changed,
        c.lines_deleted as lines_deleted,
        {% for extension in file_extension %}
            c.{{ extension }}_files_changed as {{ extension }}_files_changed,
        {% endfor %}
        {% for extension in file_extension %}
            c.{{ extension }}_lines_added as {{ extension }}_lines_added,
        {% endfor %}
        c.root_folder_list as root_folder_list
    from
        commits as c
    where
        c.merge_onto_main_commit = true -- only final merge commits onto main branch
),

-- Get changes made on each pull request by each author
commits_by_pr_author as (
    select
        c.pull_request_id as pull_request_id,
        c.author_user_id as author_user_id,
        c.author_name as author_name,
        c.author_email as author_email,
        u.user_team as author_team,
        u.user_department as author_department,
        u.user_job_title as author_job_title,
        u.is_worker_active as author_is_active,
        min(c.committer_date) as first_commit_at,
        count(distinct c.commit_sha) as author_n_commits,
        sum(c.lines_added) as author_lines_added,
        sum(c.lines_changed) as author_lines_changed,
        sum(c.lines_deleted) as author_lines_deleted
    from
        commits as c
        left join users as u
            on c.author_user_id = u.user_id
    where
        c.merge_commit = false -- Exclude merge commits
    group by
        all
),

-- Aggregate author commits by pull request
commits_by_pr as (
    select
        commit_author.pull_request_id as pull_request_id,
        count(distinct commit_author.author_user_id) as n_authors,
        min(commit_author.first_commit_at) as first_commit_at,
        sum(commit_author.author_n_commits) as n_commits,
        array_agg(object_construct(
            'author_user_id', commit_author.author_user_id,
            'author_name', commit_author.author_name,
            'author_email', commit_author.author_email,
            'author_team', commit_author.author_team,
            'author_job_title', commit_author.author_job_title,
            'author_is_active', commit_author.author_is_active,
            'author_n_commits', commit_author.author_n_commits,
            'lines_added', commit_author.author_lines_added,
            'lines_changed', commit_author.author_lines_changed,
            'lines_deleted', commit_author.author_lines_deleted
        )) as authors -- Array-struct containing author details and their contributions
    from
        commits_by_pr_author as commit_author
    group by
        all
),

/*
Many PRs are attributed to "Deel Devops", which happens every time there is a cherry pick or a PR created from the Github UI.
To have a more accurate representation of PR authorship, we replace the "Deel Devops" user ID with the actual author of the work.
*/
pull_request_author as (
    select
        p.pull_request_id,
        -- Replace Deel Devops user ID with the user ID of the author of the first commit within the PR, else keep original user_id
        -- In order to group by pull_request_id, we use any_value to get the user_id, there is a 1-1 relationship.
        case when any_value(p.user_id) = 107030628 then min_by(a.author_user_id, a.first_commit_at) else any_value(p.user_id) end as user_id
    from pull_requests as p
        left join commits_by_pr_author as a
            on p.pull_request_id = a.pull_request_id
    group by
        1
),

final as (
    select
        -- IDs
        pr.pull_request_id as pull_request_id,
        pr.issue_number as issue_number,
        pr.head_repo_id as repository_id,
        -- Strings
        repo.repository_name,
        pra.user_id as pr_author_id,
        u.user_name as pr_author_name,
        u.user_email as pr_author_email,
        u.user_team as pr_author_team,
        u.user_department as pr_author_department,
        u.user_job_title as pr_author_job_title,
        pr.title as title,
        pr.body as body,
        pr.state as state,
        pr.head_ref as head_ref,
        pr.base_ref as base_ref,
        pr.jira_issue_key as jira_issue_key,
        pr.is_draft as is_draft,
        pr.is_dev as is_dev,
        pr.labels as labels,
        changes_by_pr.root_folder_list as root_folder_list,
        -- Boolean
        u.is_worker_active as pr_author_is_active,
        -- Numerics
        commit_pr.n_authors as n_authors,
        commit_pr.n_commits as n_commits,
        changes_by_pr.lines_added as lines_added,
        changes_by_pr.lines_changed as lines_changed,
        changes_by_pr.lines_deleted as lines_deleted,
        {% for extension in file_extension %}
            changes_by_pr.{{ extension }}_files_changed as {{ extension }}_files_changed,
        {% endfor %}
        {% for extension in file_extension %}
            changes_by_pr.{{ extension }}_lines_added as {{ extension }}_lines_added,
        {% endfor %}
        cursor_daily_usage.ai_usage_30day_percentile_rank as user_cursor_usage_30day_percentile_rank,
        -- Booleans
        iff(pr.merged_at is not null, true, false) as is_merged,
        coalesce(iff(cursor_daily_usage.cursor_daily_usage_id is not null, true, false), false) as is_active_on_cursor_on_pr_creation,
        coalesce(iff(cursor_activation.user_email is not null, true, false), false) as has_ever_been_active_in_cursor,

        -- Timestamps
        commit_pr.first_commit_at as first_commit_at,
        pr.created_at as created_at,
        pr.updated_at as updated_at,
        pr.closed_at as closed_at,
        pr.merged_at as merged_at,
        pr.issue_closed_at as issue_closed_at,
        -- Semi-structured data
        commit_pr.authors as authors_contributions
    from
        pull_requests as pr
        left join pull_request_author as pra
            on pr.pull_request_id = pra.pull_request_id
        left join changes_by_pr as changes_by_pr
            on pr.pull_request_id = changes_by_pr.pull_request_id
        left join commits_by_pr as commit_pr
            on pr.pull_request_id = commit_pr.pull_request_id
        left join repository as repo
            on pr.head_repo_id = repo.repository_id
        left join users as u
            on pra.user_id = u.user_id
        left join cursor_daily_usage as cursor_daily_usage
            on
                u.user_email = cursor_daily_usage.user_email
                and pr.created_at::date = cursor_daily_usage.usage_date
        left join cursor_first_active_date as cursor_activation
            on
                u.user_email = cursor_activation.user_email
                and pr.created_at::date >= cursor_activation.first_active_on_cursor_date
)


select *
from final
