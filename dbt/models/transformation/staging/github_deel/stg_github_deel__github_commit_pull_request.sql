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
        commit_sha,
        pull_request_id,
        {{ dbt_utils.generate_surrogate_key(['commit_sha', 'pull_request_id']) }} as unique_key
    from {{ source('github','commit_pull_request') }}
)

select * from final
