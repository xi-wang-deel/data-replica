-- stg_github_deel__github_commit_pull_request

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
        pull_request_id,
        {{ dbt_utils.generate_surrogate_key(['commit_sha', 'pull_request_id']) }} as unique_key,

        -- Strings

        -- Numerics

        -- Booleans

        -- Dates

        -- Timestamps
        _fivetran_synced

        -- Semi-structured data

    from {{ source('github','commit_pull_request') }}
)

select * from final
