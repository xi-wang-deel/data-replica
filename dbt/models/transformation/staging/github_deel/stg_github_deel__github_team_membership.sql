-- stg_github_deel__github_team_membership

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
        user_id,
        team_id,
        {{ dbt_utils.generate_surrogate_key(['team_id', 'user_id']) }} as unique_key,

        -- Timestamps
        _fivetran_synced

    from {{ source('github', 'team_membership') }}
)

select * from final
