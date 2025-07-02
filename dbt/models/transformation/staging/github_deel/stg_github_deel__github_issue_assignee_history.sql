-- stg_github_deel__github_issue_assignee_history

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
        assigner_id,
        {{ dbt_utils.generate_surrogate_key(['issue_id', 'user_id', 'assigner_id', 'updated_at']) }} as unique_key,

        -- Booleans
        assigned as is_assigned,

        -- Timestamps
        updated_at,
        _fivetran_synced

    from {{ source('github', 'issue_assignee_history') }}
)

select * from final
