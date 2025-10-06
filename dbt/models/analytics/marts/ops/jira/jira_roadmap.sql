-- jira_roadmap.sql

{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'jira',
    tags = ['jira'],
) }}


with issues as (
    select *
    from {{ ref('int_jira_deel__issues') }}
),

multiselect_history as (
    select *
    from {{ ref('stg_jira_deel__issue_multiselect_history') }}
),

epic_issues_count as (
    select
        epic_issue_id,
        count(distinct issue_id) as ct_issues,
        count(distinct case when status_name in ('Closed', 'Ready to Deploy', 'Done', 'Pending Merge', 'Resolved') then issue_id end)
            as ct_closed_issues
    from {{ ref('int_jira_deel__issues') }}
    group by 1
),

epic_status as (
    select
        epic_issue_id,
        case when ct_issues = ct_closed_issues then 'Closed' else 'Not Closed' end as epic_are_issues_closed
    from epic_issues_count
    where ct_issues > 0
),

final as (
    select
    -- PK
        {{ dbt_utils.generate_surrogate_key(['epics.issue_id', 'issues.issue_id', 'multi_issue.value', 'multi_epic.value']) }} as unique_key,

        -- IDs
        issues.issue_id,
        epics.issue_id as epic_issue_id,
        epics.parent_id as epic_parent_issue_id,
        initiatives.issue_id as initiative_issue_id,

        -- Strings
        issues.issue_key,
        issues.issue_summary,
        issues.issue_description,
        issues.resolution,
        issues.project_key,
        issues.project_name,
        issues.project_category,
        issues.assignee_name,
        issues.lead_name,
        issues.priority,
        issues.status_category,
        multi_issue.value as label_tag,
        issues.status_name,
        issues.issue_type,
        issues.bug_discovered_on,
        issues.epic_name,
        issues.issue_category,
        issues.team_handling,
        issues.product_bug_type,
        issues.production_bug,
        issues.customfield_10890_documentation_gtm,
        concat('https://letsdeel.atlassian.net/browse/', issues.issue_key) as issue_link,

        epics.issue_description as epic_description,
        epics.issue_key as epic_issue_key,
        epics.assignee_name as epic_assignee_name,
        epics.issue_summary as epic_summary,
        epics.epic_name as epic_name_needed,
        epics.project_name as epic_project_name,
        concat('https://letsdeel.atlassian.net/browse/', epics.issue_key) as epic_link,
        epics.priority as epic_priority,
        epics.status_name as epic_status,
        iff(multi_epic.value not in ('NS_backlog_q3_2023', 'Q1_2023_Descoped', 'Q4-2022', 'Q1-2023', 'Q1-2023', 'Q2-2023'), multi_epic.value, null)
            as epic_label_tag,
        epics.impact_field as epic_impact_field,
        epics.ticket_size as epic_ticket_size,
        epics.target_kpi as epic_target_kpi,
        array_to_string(epics.labels_array, ', ') as epic_label,
        array_to_string(issues.labels_array, ', ') as issues_label,
        epics.components_health,
        epics.des_figma_status,
        epics.des_deel_ui_status,
        epics.des_documentation_status,

        initiatives.issue_key as initiative_issue_key,
        initiatives.assignee_name as initiative_assignee_name,
        initiatives.issue_summary as initiative_summary,
        initiatives.issue_description as initiative_description,
        concat('https://letsdeel.atlassian.net/browse/', initiatives.issue_key) as initiative_link,

        -- Numerics
        issues.story_points,
        issues.times_reopened,
        issues.hours_to_resolution,

        -- Booleans
        issues.is_user_group_dev,
        issues.has_code_changes,
        issues.was_escalated,

        epic_status.epic_are_issues_closed,

        -- Dates
        issues.created_date_category,

        -- Timestamps
        issues.created_at,
        issues.resolved_at,
        issues.due_date,
        issues.first_assigned_at,
        epics.ticket_start_date as epic_start_date,
        epics.due_date as epic_due_date

    -- Semi-structured data


    from
        issues as epics
        left join issues as issues
            on epics.issue_id = issues.epic_issue_id
        left join issues as initiatives
            on
                epics.parent_id = initiatives.issue_id
                and initiatives.issue_type = 'Initiative'
        left join multiselect_history as multi_epic
            on
                epics.issue_id = multi_epic.issue_id
                and lower(multi_epic.field_id) like '%label%'
                and rlike(lower(multi_epic.value), '.*q[1-4]_202[0-9].*', 'i')
                and multi_epic.is_active ilike '%true%'
        left join multiselect_history as multi_issue
            on
                issues.issue_id = multi_issue.issue_id
                and lower(multi_issue.field_id) like '%label%'
                and (
                    lower(multi_issue.value) like '%q4_2021%'
                    or lower(multi_issue.value) like '%q1_2022%'
                    or lower(multi_issue.value) like '%q2_2022%'
                    or lower(multi_issue.value) like '%q3_2022%'
                    or lower(multi_issue.value) like '%q4_2022%'
                    or lower(multi_epic.value) like '%q1_2023%'
                    or lower(multi_epic.value) like '%q2_2023%'
                    or lower(multi_epic.value) like '%q3_2023%'
                    or lower(multi_epic.value) like '%q4_2023%'
                )
                and multi_issue.is_active ilike '%true%'
        left join epic_status
            on epics.issue_id = epic_status.epic_issue_id
    where
        epics.issue_type = 'Epic'
)

select * from final
