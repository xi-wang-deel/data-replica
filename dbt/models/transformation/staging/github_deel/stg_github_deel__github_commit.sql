-- stg_github_deel__github_commit.sql

{{
  config(
    materialized = 'view',
    schema = 'github',
    tags = ['github']
  )
}}

with final as (
    select
        sha,
        repository_id,
        committer_date,
        author_email,
        author_name,
        committer_email,
        committer_name,
        author_date,
        message
    from {{ source('github','commit') }}
)

select * from final
