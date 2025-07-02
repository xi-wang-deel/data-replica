-- stg_github_deel__github_issue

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
        id as issue_id,
        user_id,
        repository_id,
        milestone_id,

        -- Strings
        title,
        body,
        state,

        -- Booleans
        pull_request as is_pull_request,
        locked as is_locked,

        -- Numerics
        number as issue_number,

        -- Timestamps
        created_at,
        updated_at,
        closed_at,
        _fivetran_synced

    from {{ source('github', 'issue') }}
)

select * from final
