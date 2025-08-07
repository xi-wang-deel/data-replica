--dim_github_repository.sql

{{ config(
    materialized = 'view',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'data_internal',
    tags = ['daily']
) }}

with github_repositories as (
    select *
    from {{ ref('int_github_repository') }}
),

final as (
    select
        -- IDs
        r.repository_id,
        r.owner_id,
        -- Strings
        r.name as repository_name,
        r.description as repository_description,
        r.language as repository_language,
        -- Booleans
        r.is_archived,
        r.is_private,
        -- Timestamps
        r.created_at,
        -- Semi-structured data
        r.topic_name as repository_topic
    from
        github_repositories as r
)

select *
from final
