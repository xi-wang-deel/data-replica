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
        commit_sha,
        parent_sha,
        {{ dbt_utils.generate_surrogate_key(['commit_sha', 'parent_sha']) }} as unique_key
    from {{ source('github','commit_parent') }}
)

select * from final
