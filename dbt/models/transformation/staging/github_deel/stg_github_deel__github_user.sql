-- stg_github_deel__github_user.sql

{{
  config(
    materialized = 'view',
    schema = 'github',
    tags = ['github']
  )
}}

with final as (
    select
        id as user_id,
        login,
        type,
        site_admin,
        name,
        company,
        blog,
        location,
        hireable,
        bio,
        created_at,
        updated_at
    from {{ source('github','user') }}
)

select * from final
