-- stg_github_deel__github_user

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
        id as user_id,

        -- Strings
        login,
        type,
        name,
        company,
        blog,
        location,
        bio,

        -- Booleans
        hireable as is_hireable,
        site_admin as is_site_admin,

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('github', 'user') }}
)

select * from final
