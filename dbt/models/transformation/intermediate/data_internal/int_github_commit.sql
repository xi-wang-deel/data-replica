-- int_github_commit.sql

{{ config(
    materialized = 'table',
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


with commit as (
    select *
    from {{ ref('stg_github_deel__github_commit') }}
),

file_base as (
    select
        cf.*,
        -- extract the root folder of the filename
        regexp_substr(cf.filename, '[^/]+', 1, 1) as root_folder,
        -- extract the file extension of the filename edited
        regexp_substr(cf.filename, '\\.([a-zA-Z0-9]+)$', 1, 1, 'e', 1) as file_extension
    from {{ ref('stg_github_deel__github_commit_file') }} as cf
),

-- commit parents is used to differentiate merge commit from non merge commits
commit_parent as (
    select
        commit_parent.commit_sha,
        count(*) as commit_parents
    from {{ ref('stg_github_deel__github_commit_parent') }} as commit_parent
    group by 1
),

-- Commit stream is used to get the changes made on each commit
commit_stream as (
    select * from {{ ref('int_github_stream__commits') }}
),

commit_file_aggregated as (
    select
        cf.commit_sha,
        array_agg(distinct cf.root_folder) within group (order by cf.root_folder) as root_folder_list,
        array_agg(distinct cf.file_extension) within group (order by cf.file_extension) as edited_file_extension_list,
        sum(cf.additions) as lines_added,
        sum(cf.deletions) as lines_deleted,
        sum(cf.changes) as lines_changed,
        count(distinct cf.filename) as files_changed,
        {% for extension in file_extension %}
            count(distinct case when cf.file_extension = '{{ extension }}' then cf.filename end) as {{ extension }}_files_changed,
        {% endfor %}
        {% for extension in file_extension %}
            sum(case when cf.file_extension = '{{ extension }}' then cf.additions else 0 end) as {{ extension }}_additions,
        {% endfor %}
    from file_base as cf
    group by 1
),

final as (
    select
        {{ dbt_utils.generate_surrogate_key(['commit.commit_sha', 'commit_pull_request.pull_request_id']) }} as unique_key,
        commit.commit_sha as commit_sha,
        commit.repository_id as repository_id,
        commit_pull_request.pull_request_id as pull_request_id,
        issue.issue_number as issue_number,
        -- in cases of when a branch is rebased or master is merged onto branch, commits from
        -- other authors are brought. This will be important to differentiate between author and non author commits
        case when issue.user_id = author_user_id.user_id then true else false end author_commit,
        case
          when merge_pull_request.pull_request_id is not null then true else false
        end as merge_onto_main_commit,
        -- in most instances, multiple parents on a commit indicate it is a merge commit, apart from squash commits
        -- therefore we combine logic to check if it's a merge into main commit or if a commit has multiple parents.
        -- it is important to differentiate between merge and non merge commits, as merge commits are often brought
        -- as a result of rebase or merging main onto branch and those need to be excluded if productivity will be
        -- inferred from true number of commits the author made
        case
          when merge_pull_request.pull_request_id is not null or commit_parent.commit_parents > 1 then true else false
        end as merge_commit,
        issue.user_id pull_request_creator_id,
        author_user_id.user_id author_user_id,
        commit.author_email as author_email,
        commit.author_name as author_name,
        commit.committer_email as committer_email,
        commit.committer_name as committer_name,
        commit.message as message,
        rtrim(regexp_substr(commit.message, '[A-Z]+-[0-9]+( |$)'), ' ') as commit_jira_issue_key,
        commit.committer_date as committer_date,
        commit.author_date as author_date,
        commit_files.root_folder_list as root_folder_list,
        commit_files.edited_file_extension_list as edited_file_extension_list,
        coalesce(commit_stream.lines_added, commit_files.lines_added, 0) as lines_added, -- Use commit_stream.lines_added if it exists, otherwise use commit_files.lines_added
        coalesce(commit_stream.lines_deleted, commit_files.lines_deleted, 0) as lines_deleted,
        coalesce(commit_stream.lines_changed, commit_files.lines_changed, 0) as lines_changed,
        coalesce(commit_stream.files_changed, commit_files.files_changed, 0) as files_changed,
        coalesce(commit_files.tsx_files_changed, 0) as tsx_files_changed,
        coalesce(commit_files.js_files_changed, 0) as js_files_changed,
        coalesce(commit_files.ts_files_changed, 0) as ts_files_changed,
        coalesce(commit_files.json_files_changed, 0) as json_files_changed,
        coalesce(commit_files.sql_files_changed, 0) as sql_files_changed,
        coalesce(commit_files.md_files_changed, 0) as md_files_changed,
        coalesce(commit_files.lkml_files_changed, 0) as lkml_files_changed,
        coalesce(commit_files.lookml_files_changed, 0) as lookml_files_changed,
        coalesce(commit_files.jsx_files_changed, 0) as jsx_files_changed,
        coalesce(commit_files.py_files_changed, 0) as py_files_changed,
        coalesce(commit_files.yml_files_changed, 0) as yml_files_changed,
        coalesce(commit_files.yaml_files_changed, 0) as yaml_files_changed,
        coalesce(commit_files.html_files_changed, 0) as html_files_changed,
        coalesce(commit_files.css_files_changed, 0) as css_files_changed,
        coalesce(commit_files.tsx_additions, 0) as tsx_lines_added,
        coalesce(commit_files.js_additions, 0) as js_lines_added,
        coalesce(commit_files.ts_additions, 0) as ts_lines_added,
        coalesce(commit_files.json_additions, 0) as json_lines_added,
        coalesce(commit_files.sql_additions, 0) as sql_lines_added,
        coalesce(commit_files.md_additions, 0) as md_lines_added,
        coalesce(commit_files.lkml_additions, 0) as lkml_lines_added,
        coalesce(commit_files.lookml_additions, 0) as lookml_lines_added,
        coalesce(commit_files.jsx_additions, 0) as jsx_lines_added,
        coalesce(commit_files.py_additions, 0) as py_lines_added,
        coalesce(commit_files.yml_additions, 0) as yml_lines_added,
        coalesce(commit_files.yaml_additions, 0) as yaml_lines_added,
        coalesce(commit_files.html_additions, 0) as html_lines_added,
        coalesce(commit_files.css_additions, 0) as css_lines_added
    from commit
    -- commit may be referenced on multiple pull requests, both merged and in draft
    -- therefore here we are bringing all pull requests in which a commit is referenced
    left join {{ ref('stg_github_deel__github_commit_pull_request') }} as commit_pull_request
        on commit.commit_sha = commit_pull_request.commit_sha
    -- this join is needed purely so that we can bring issue details related to the pull request
    left join {{ ref('stg_github_deel__github_pull_request') }} as commit_pull_request_details
        on commit_pull_request_details.pull_request_id = commit_pull_request.pull_request_id
    left join {{ ref('stg_github_deel__github_issue') }} as issue
        on commit_pull_request_details.issue_id = issue.issue_id
    left join {{ ref('stg_github_deel__github_user_email') }} as author_user_id
        on commit.author_email = author_user_id.email
    -- this join is required to differentiate merge onto main commits from other merge and non
    -- merge commits. Additionally, the join to commit_pull_request is necessary because
    -- commit may be a merge commit on multiple branches when a branch is merged into dev and master
    -- and we want to know specifically if this is a merge commit on
    left join {{ ref('stg_github_deel__github_pull_request') }} as merge_pull_request
        on commit.commit_sha = merge_pull_request.merge_commit_sha
        and commit_pull_request.pull_request_id = merge_pull_request.pull_request_id
    left join commit_parent as commit_parent
        on commit.commit_sha = commit_parent.commit_sha
    left join commit_stream as commit_stream
        on commit.commit_sha = commit_stream.commit_sha
    left join commit_file_aggregated as commit_files
        on commit.commit_sha = commit_files.commit_sha
)

select *
from final
