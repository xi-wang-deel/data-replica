-- stg_github_deel__github_pull_request_review_comments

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
        id as comment_id,
        user_id,
        parent_comment_id,
        pull_request_id,
        pull_request_review_id,
        {{ dbt_utils.generate_surrogate_key(['id', 'pull_request_id', 'pull_request_review_id']) }} as unique_key,

        -- Strings
        body,

        -- Numerics
        reaction_plus_count,
        reaction_minus_count,

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

    from {{ source('github', 'pull_request_review_comments') }}
)

select * from final
