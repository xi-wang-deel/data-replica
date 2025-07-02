-- stg_github_deel__github_issue_closed_history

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
        {{ dbt_utils.generate_surrogate_key(['issue_id', 'actor_id', 'updated_at']) }} as unique_key,

        -- Booleans
        closed as is_closed,

        -- Timestamps
        updated_at,
        _fivetran_synced

    from {{ source('github', 'issue_closed_history') }}
)

select * from final
