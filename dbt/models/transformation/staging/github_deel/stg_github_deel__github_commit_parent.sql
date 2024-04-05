-- stg_github_deel__github_commit_parent.sql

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
        parent_sha
    from {{ source('github','commit_parent') }}
)

select * from final
