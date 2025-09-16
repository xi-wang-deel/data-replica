-- stg_jira_deel__issue

{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

with final as (
    select
        -- IDs
        id as issue_id,
        parent_id,

        -- Strings
        key,
        resolution,
        _original_estimate,
        assignee,
        reporter,
        issue_type,
        project,
        resolved,
        updated,
        original_estimate,
        description,
        summary,
        environment,
        status_category_changed,
        priority,
        remaining_estimate,
        status,
        security_level,
        _remaining_estimate,
        creator,

        -- Numerics
        time_spent,
        _time_spent,
        work_ratio,

        -- Dates
        created as created_at,
        due_date,
        last_viewed,

        -- Booleans

        -- Timestamps
        _fivetran_deleted,
        _fivetran_synced

        -- Semi-structured data

    from
        {{ source('jira', 'issue') }} -- noqa: PRS
)

select *
from final
