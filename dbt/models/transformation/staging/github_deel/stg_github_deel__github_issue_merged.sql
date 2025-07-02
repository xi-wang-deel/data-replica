-- stg_github_deel__github_issue_merged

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
        issue_id,
        actor_id,
        commit_sha,
        {{ dbt_utils.generate_surrogate_key(['issue_id', 'commit_sha', 'merged_at']) }} as unique_key,

        -- Timestamps
        merged_at,
        _fivetran_synced

    from {{ source('github', 'issue_merged') }}
)

select * from final
