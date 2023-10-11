-- fact_jira_issues_sprint_changelog.sql

{{ config(
    materialized = 'table',
    unique_key = 'jira_issues_changelog_id',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'jira',
    tags = ['jira'],
    persist_docs={"relation": true, "columns": true}
) }}

with final as (
    select
        {{ dbt_utils.surrogate_key(['ji.issue_id' , 'sh.sprint_id', 'c.field_name', 'c.field_value_updated' , 'c.field_updated_at']) }} as jira_issues_changelog_id,
        ji.issue_id,
        sh.sprint_id,
        c.field_name,
        c.field_value_updated as new_field_value,
        c.field_option_name,
        c.field_misc_name, ---dimension coalescing value names for all other miscellaneous fields that have a dedicated table
        c.status_update,
        c.update_is_active,
        c.user_name as field_changed_by,
        coalesce(c.field_updated_at between sh.sprint_start_date and sh.sprint_end_date, false) as was_change_in_sprint,
        c.field_updated_at
    from
        {{ ref('int_jira_deel__issues') }} as ji
        left join {{ ref('int_jira_deel__changelogs') }} as c
            on ji.issue_id = c.issue_id
        left join {{ ref('int_jira_deel__sprints_history') }} as sh
            on ji.issue_id = sh.issue_id
    where
        sh.sprint_id is not null
        and was_change_in_sprint = true
        and c.field_updated_at >= '2023-01-01'
    qualify row_number() over (partition by jira_issues_changelog_id order by c.field_updated_at) = 1
)

select *
from final
