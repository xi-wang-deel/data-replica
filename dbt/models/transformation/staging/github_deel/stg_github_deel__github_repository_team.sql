-- stg_github_deel__github_repository_team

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
        team_id,
        repository_id,
        {{ dbt_utils.generate_surrogate_key(['repository_id', 'team_id']) }} as unique_key,

        -- Strings
        permission,

        -- Timestamps
        _fivetran_synced

    from {{ source('github', 'repo_team') }}
)

select * from final
