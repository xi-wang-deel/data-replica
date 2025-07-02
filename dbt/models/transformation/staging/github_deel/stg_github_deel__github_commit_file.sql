-- stg_github_deel__github_commit_file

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
        {{ dbt_utils.generate_surrogate_key(['commit_sha', 'filename']) }} as unique_key,

        -- Strings
        filename,
        status,

        -- Numerics
        additions,
        deletions,
        changes,

        -- Timestamps
        _fivetran_synced

    from {{ source('github', 'commit_file') }}
)

select * from final
