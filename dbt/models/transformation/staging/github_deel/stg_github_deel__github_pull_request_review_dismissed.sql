-- stg_github_deel__github_pull_request_review_dismissed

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
        pull_request_review_id,
        actor_id,
        dismissal_commit_sha,
        {{ dbt_utils.generate_surrogate_key(['pull_request_review_id', 'actor_id', 'created_at']) }} as unique_key,

        -- Strings
        dismissal_message,
        state,

        -- Timestamps
        created_at,
        _fivetran_synced

    from {{ source('github', 'pull_request_review_dismissed') }}
)

select * from final
