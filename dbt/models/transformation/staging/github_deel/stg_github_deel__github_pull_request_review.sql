-- stg_github_deel__github_pull_request_review

{{
  config(
    materialized = 'view',
    schema = 'github',
    tags = ['github']
  )
}}

with final as (
    select
        -- IDs
        id as review_id,
        pull_request_id,
        user_id,
        commit_sha,

        -- Strings
        body,
        state,

        -- Timestamps
        submitted_at,
        _fivetran_synced

    from {{ source('github', 'pull_request_review') }}
)

select * from final
