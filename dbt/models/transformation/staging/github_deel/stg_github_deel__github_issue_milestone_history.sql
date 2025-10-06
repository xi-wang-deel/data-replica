-- stg_github_deel__github_issue_milestone_history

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
        milestone_id,
        actor_id,
        {{ dbt_utils.generate_surrogate_key(['issue_id', 'milestone_id', 'actor_id', 'updated_at']) }} as unique_key,

        -- Booleans
        milestoned as is_milestoned,

        -- Timestamps
        updated_at,
        _fivetran_synced

    from {{ source('github', 'issue_milestone_history') }}
)

select * from final
