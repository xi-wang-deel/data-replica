-- stg_github_deel__github_release.sql

{{
  config(
    materialized = 'view',
    schema = 'github',
    tags = ['github']
  )
}}

with final as (
    select
        id as release_id,
        repository_id,
        body,
        created_at,
        draft,
        name,
        prerelease,
        published_at,
        tag_name,
        target_commitish,
        updated_at,
        author_id
    from {{ source('github','release') }}
)

select * from final
