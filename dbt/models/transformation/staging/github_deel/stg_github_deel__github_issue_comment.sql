-- stg_github_deel__github_issue_comment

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
        issue_id,
        user_id,

        -- Strings
        body,

        -- Timestamps
        created_at,
        updated_at,
        _fivetran_synced

    from {{ source('github', 'issue_comment') }}
)

select * from final
