-- stg_github_deel__github_stargazer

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
        repository_id,
        {{ dbt_utils.generate_surrogate_key(['repository_id', 'login', 'starred_at']) }} as unique_key,

        -- String
        login,

        -- Booleans
        _fivetran_deleted as is_fivetran_deleted,

        -- Timestamps
        starred_at,
        _fivetran_synced



    from {{ source('github', 'stargazer') }}
)

select * from final
