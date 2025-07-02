-- stg_github_deel__github_issue_assignee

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
        issue_id,
        user_id,
        {{ dbt_utils.generate_surrogate_key(['issue_id', 'user_id']) }} as unique_key,

        -- Timestamps
        _fivetran_synced

    from {{ source('github', 'issue_assignee') }}
)

select * from final
