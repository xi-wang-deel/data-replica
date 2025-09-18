-- int_github_stream__commits.sql
{{ config(
    materialized = 'table',
    schema = 'data_internal',
    tags = ['daily']
) }}

with commits as (
    select * from {{ ref('stg_github_stream__commits') }}
),

final as (
    select
        -- Primary Key
        oid as commit_sha,

        -- Strings
        url as commit_url,
        resourcepath as resource_path,
        messageheadline as message_headline,
        pusheddate as pushed_date,
        ref as commit_ref,
        messagebody as message_body,
        author:email::string as author_email,
        author:name::string as author_name,
        committer:email::string as committer_email,
        committer:name::string as committer_name,
        repository:id::string as repository_id,
        repository:name::string as repository_name,

        -- Numerics
        deletions as lines_deleted,
        additions as lines_added,
        deletions + additions as lines_changed,
        changedfiles as files_changed,
        parents:totalCount::int as n_parent_commits,

        -- Timestamps
        committeddate as committed_at,
        author:date::timestamp as authored_at

    from commits
    qualify row_number() over (partition by oid order by committeddate asc) = 1 -- There are few cases of duplicated commits for frontend plugins
)

select *
from final
