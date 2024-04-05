-- stg_github_deel__github_commit_pull_request.sql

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
        pull_request_id
    from {{ source('github','commit_pull_request') }}
)

select * from final
