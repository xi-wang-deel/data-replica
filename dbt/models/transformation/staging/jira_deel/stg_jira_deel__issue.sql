-- stg_jira_deel__issue.sql

{{
  config(
    materialized = 'view',
    schema = 'jira_deel',
    tags = ['jira']
  )
}}

with final as (
    select
        id as issue_id,
        key,
        parent_id,
        resolution,
        last_viewed,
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
        due_date,
        status_category_changed,
        priority,
        remaining_estimate,
        status,
        _remaining_estimate,
        creator,
        time_spent,
        _time_spent,
        work_ratio,
        created as created_at,
        security_level,
        _fivetran_deleted,
        _fivetran_synced
    from
        {{ source('jira', 'issue') }} -- noqa: PRS
)

select *
from final
