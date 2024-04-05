-- stg_github_deel__github_repository.sql

{{
  config(
    materialized = 'view',
    schema = 'github',
    tags = ['github']
  )
}}

with final as (
    select
        id as repository_id,
        name,
        full_name,
        description,
        fork,
        archived,
        homepage,
        language,
        default_branch,
        created_at,
        owner_id,
        private
    from {{ source('github','repository') }}
)

select * from final
