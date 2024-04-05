-- stg_github_deel__github_pull_request.sql

{{
  config(
    materialized = 'view',
    schema = 'github',
    tags = ['github']
  )
}}

with final as (
    select
        id as pull_request_id,
        issue_id,
        merge_commit_sha,
        draft,
        head_label,
        head_ref,
        head_sha,
        head_user_id,
        head_repo_id,
        base_label,
        base_ref,
        base_sha,
        base_user_id,
        base_repo_id
    from {{ source('github','pull_request') }}
)

select * from final
