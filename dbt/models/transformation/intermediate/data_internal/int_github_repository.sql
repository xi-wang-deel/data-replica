-- int_github_repository.sql

{{
  config(
    materialized = 'table',
    schema = 'data_internal',
    tags = ['daily', 'data_internal']
)
}}

with final as (
    select repo.repository_id,
           repo.owner_id,
           repo.name as repository_name,
           repo.description as repository_description,
           repo.language as repository_language,
           repo.is_archived,
           repo.is_private,
           repo.created_at,
           array_agg(distinct topic.name) within group (order by topic.name) as repository_topic
    from {{ ref('stg_github_deel__github_repository') }} as repo
    left join {{ ref('stg_github_deel__github_repository_topic') }} as topic
        on repo.repository_id = topic.repository_id
    group by 1, 2, 3, 4, 5, 6, 7, 8
)

select *
from final