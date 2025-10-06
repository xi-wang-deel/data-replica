-- stg_github_deel__github_team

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
        id as team_id,
        parent_id,
        org_id,

        -- String
        name,
        slug,
        description,
        privacy,

        -- Timestamps
        _fivetran_synced

    from {{ source('github', 'team') }}
)

select * from final
