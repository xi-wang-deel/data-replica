-- stg_github_deel__github_repository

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
        id as repository_id,
        owner_id,

        -- Strings
        name,
        full_name,
        description,
        homepage,
        language,
        default_branch,

        -- Numerics

        -- Booleans
        fork as is_fork,
        archived as is_archived,
        private as is_private,

        -- Dates

        -- Timestamps
        created_at

        -- Semi-structured data

    from {{ source('github','repository') }}
)

select * from final
