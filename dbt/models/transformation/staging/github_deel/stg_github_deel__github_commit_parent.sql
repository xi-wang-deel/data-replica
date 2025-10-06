-- stg_github_deel__github_commit_parent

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
        commit_sha,
        parent_sha,
        {{ dbt_utils.generate_surrogate_key(['commit_sha', 'parent_sha']) }} as unique_key,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _fivetran_synced

        -- Semi-structured data

    from {{ source('github', 'commit_parent') }}
)

select * from final
