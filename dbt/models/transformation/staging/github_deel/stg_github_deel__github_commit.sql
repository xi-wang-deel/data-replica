-- stg_github_deel__github_commit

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
        sha as commit_sha,

        -- Strings
        author_email,
        author_name,
        committer_email,
        committer_name,
        message,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        committer_date,
        author_date,
        _fivetran_synced

        -- Semi-structured data

    from {{ source('github', 'commit') }}
)

select * from final
