-- fact_jira_issues_sprint_changelog.sql

{{ config(
    materialized = 'table',
    unique_key = 'jira_issues_changelog_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'jira',
    tags = ['jira'],
) }}

with final as (
    select
        {{ dbt_utils.generate_surrogate_key(['issues.issue_id', 'changelog.field_name',
            'changelog.field_value_updated', 'changelog.field_updated_at']) }} as jira_issues_changelog_id,
        issues.issue_id,
        spr_h.sprint_id,
        changelog.field_name,
        changelog.field_value_updated as new_field_value,
        changelog.field_option_name,
        changelog.field_misc_name, ---dimension coalescing value names for all other miscellaneous fields that have a dedicated table
        changelog.status_update,
        changelog.update_is_active,
        changelog.user_name as field_changed_by,
        coalesce(
            cast(changelog.field_updated_at as date) between cast(spr_h.sprint_start_date as date) and cast(spr_h.sprint_end_date as date), false
        )
            as was_change_in_sprint,
        changelog.field_updated_at
    from
        {{ ref('int_jira_deel__issues') }} as issues
        left join {{ ref('int_jira_deel__changelogs') }} as changelog
            on issues.issue_id = changelog.issue_id
        left join {{ ref('int_jira_deel__sprints_history') }} as spr_h
            on issues.issue_id = spr_h.issue_id
    where
        spr_h.sprint_id is not null
        and was_change_in_sprint = true
        and changelog.field_updated_at >= '2023-01-01'
    qualify row_number() over (partition by jira_issues_changelog_id order by changelog.field_updated_at) = 1
)

select *
from final
