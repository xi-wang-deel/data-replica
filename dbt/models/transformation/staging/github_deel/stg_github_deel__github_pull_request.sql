-- stg_github_deel__github_pull_request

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
        id as pull_request_id,
        issue_id,
        head_repo_id,
        base_repo_id,
        head_user_id,
        base_user_id,
        merge_commit_sha,
        {{ dbt_utils.generate_surrogate_key(['id', 'issue_id']) }} as unique_key,

        -- Strings
        head_ref,
        base_ref,
        head_sha,
        base_sha,
        head_label,
        base_label,
        active_lock_reason,

        -- Booleans
        draft as is_draft,

        -- Timestamps
        created_at,
        updated_at,
        closed_at,
        _fivetran_synced

    from {{ source('github', 'pull_request') }}
)

select * from final
