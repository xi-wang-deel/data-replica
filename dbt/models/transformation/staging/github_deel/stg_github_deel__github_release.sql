-- stg_github_deel__github_release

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
        id as release_id,
        repository_id,
        author_id,

        -- Strings
        body,
        name,
        tag_name,
        target_commitish,

        -- Numerics

        -- Booleans
        draft as is_draft,
        prerelease as is_prerelease,

        -- Dates

        -- Timestamps
        created_at,
        published_at,
        updated_at

        -- Semi-structured data

    from {{ source('github','release') }}
)

select * from final
