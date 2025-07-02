-- stg_github_deel__github_branch_commit_relation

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
        {{ dbt_utils.generate_surrogate_key(['commit_sha', 'branch_name']) }} as unique_key,

        -- Strings
        commit_sha,
        branch_name,

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _fivetran_synced

        -- Semi-structured data

    from {{ source('github','branch_commit_relation') }}
)

select * from final
