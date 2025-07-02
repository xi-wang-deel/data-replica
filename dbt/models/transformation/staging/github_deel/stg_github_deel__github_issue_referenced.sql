-- stg_github_deel__github_issue_referenced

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
        {{ dbt_utils.generate_surrogate_key(['issue_id', 'actor_id', 'referenced_at', 'commit_sha']) }} as unique_key,

        -- Timestamps
        referenced_at,
        _fivetran_synced

    from {{ source('github', 'issue_referenced') }}
)

select * from final
