{{ config(
    materialized = "table",
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = "jira",
    tags = ["jira"]
) }}


with epics_issues_completed as (
    select
        epics.epic_name as epic_name,
        count(distinct issues.issue_id) as ct_issues,
        count(distinct case when issues.status_name in ('Closed', 'Ready to Deploy', 'Done') then issues.issue_id end) as ct_closed_issues
    from {{ ref('fact_jira_issues') }} as epics
        left join {{ ref('fact_jira_issues') }} as issues
            on issues.epic_issue_id = epics.issue_id
    group by 1
),

completed_epics as (
    select
        eic.epic_name,
        case when ct_issues = ct_closed_issues then 'Closed' else 'Not Closed' end as epic_are_issues_closed
    from epics_issues_completed eic
    where ct_issues > 0
),

platform_design_system_tickets as (
select
    epic_key,
    max(case
        when array_to_string(labels_array, ', ') like '%DES-Figma%' and array_to_string(labels_array, ', ') like '%DES-First_Pass%' and status_name = 'Resolved' then 'DONE'
    end) as design_system_figma_first_pass,
    max(case
        when array_to_string(labels_array, ', ') like '%DES-Documentation%' and array_to_string(labels_array, ', ') like '%DES-First_Pass%' and status_name = 'Resolved' then 'DONE'
    end) as design_system_documentation_first_pass,
    max(case
        when array_to_string(labels_array, ', ') like '%DES-Storybook%' and array_to_string(labels_array, ', ') like '%DES-First_Pass%' and status_name = 'Resolved' then 'DONE'
    end) as design_system_storybook_first_pass,
    count(case
        when array_to_string(labels_array, ', ') like '%DES-Improvement%' and status_name = 'Resolved' then 'DONE'
    end) as design_system_improvement_tickets_solved,
    max(case
        when array_to_string(labels_array, ', ') like '%DES-Consolidation%' and status_name = 'Resolved' then 'DONE'
    end) as design_system_consolidation_tickets_solved,
    max(case
        when array_to_string(labels_array, ', ') like '%DES-Alignment%' and status_name = 'Resolved' then 'DONE'
    end) as design_system_alignment_tickets_solved,
    max(case
        when array_to_string(labels_array, ', ') like '%DES-Refactoring%' and status_name = 'Resolved' then 'DONE'
    end) as design_system_refactoring_tickets_solved,
    max(case
        when array_to_string(labels_array, ', ') like '%DES-Redesign%' and status_name = 'Resolved' then 'DONE'
    end) as design_system_redesign_tickets_solved,
    count(case
        when array_to_string(labels_array, ', ') like '%DES-Refactoring%' then issue_key
    end) as total_design_system_refactoring_tickets_per_epic
from {{ ref('fact_jira_issues') }}
group by 1
)

select
    issues.issue_id,
    issues.created_at,
    issues.issue_key,
    issues.issue_summary,
    issues.issue_description,
    issues.resolution,
    issues.resolved_at,
    issues.due_date,
    issues.project_key,
    issues.project_name,
    issues.project_category,
    issues.assignee_name,
    issues.lead_name,
    issues.user_group_dev,
    issues.priority,
    issues.status_category,
    multi_issue.value as label_tag,
    issues.status_name,
    issues.issue_type,
    issues.created_date_category,
    issues.bug_discovered_on,
    issues.epic_name,
    issues.epic_issue_id,
    issues.has_code_changes,
    issues.issue_category,
    issues.team_handling,
    issues.story_points,
    issues.was_escalated,
    issues.times_reopened,
    issues.ticket_start_date,
    issues.target_kpi,
    issues.ticket_size,
    issues.impact_field,
    issues.first_assigned_at,
    issues.hours_to_resolution,
    issues.product_bug_type,
    issues.production_bug,
    issues.client_name_requester,
    issues.legal_request_type,
    issues.assigned_region_legal,
    issues.days_open,
    epics.issue_summary as epic_summary,
    epics.epic_name as epic_name_needed,
    epics.ticket_start_date as epic_start_date,
    epics.due_date as epic_due_date,
    epics.project_name as epic_project_name,
    concat('https://letsdeel.atlassian.net/browse/',epics.issue_key) as epic_link,
    epics.priority as epic_priority,
    epics.status_name as epic_status,
    multi_epic.value as epic_label_tag,
    epics.impact_field as epic_impact_field,
    epics.ticket_size as epic_ticket_size,
    epics.target_kpi as epic_target_kpi,
    ce.epic_are_issues_closed,
    pds.design_system_figma_first_pass,
    pds.design_system_documentation_first_pass,
    pds.design_system_storybook_first_pass,
    pds.design_system_improvement_tickets_solved,
    pds.design_system_consolidation_tickets_solved,
    pds.design_system_alignment_tickets_solved,
    pds.design_system_refactoring_tickets_solved,
    pds.design_system_redesign_tickets_solved,
    pds.total_design_system_refactoring_tickets_per_epic,
    case when array_to_string(issues.labels_array, ', ') like '%DES-Refactoring%' then 1 end as design_system_refactoring_ticket,
    array_to_string(epics.labels_array, ', ') as epic_label,
    array_to_string(issues.labels_array, ', ') as issues_label
    from
        {{ ref('fact_jira_issues') }} as epics
        left join {{ ref('fact_jira_issues') }} as issues
            on issues.epic_issue_id = epics.issue_id
        left join {{ source('jira','issue_multiselect_history') }} as multi_epic
            on multi_epic.issue_id = epics.issue_id
            and lower(multi_epic.field_id) like '%label%'
            and (lower(multi_epic.value) like '%q4_2021%'
            or lower(multi_epic.value) like '%q1_2022%'
            or lower(multi_epic.value) like '%q2_2022%'
            or lower(multi_epic.value) like '%q3_2022%'
            or lower(multi_epic.value) like '%q4_2022%')
            and multi_epic.is_active ilike '%true%'
        left join {{ source('jira','issue_multiselect_history') }} as multi_issue
            on multi_issue.issue_id = issues.issue_id
            and lower(multi_issue.field_id) like '%label%'
            and (lower(multi_issue.value) like '%q4_2021%'
            or lower(multi_issue.value) like '%q1_2022%'
            or lower(multi_issue.value) like '%q2_2022%'
            or lower(multi_issue.value) like '%q3_2022%'
            or lower(multi_issue.value) like '%q4_2022%')
            and multi_issue.is_active ilike '%true%'
        left join completed_epics ce
            on epics.epic_name = ce.epic_name
        left join platform_design_system_tickets pds
            on pds.epic_key = epics.issue_key
    where
        epics.issue_type = 'Epic'
--         and (lower(epics.label_tag) like '%q4_2021%'
--             or lower(epics.label_tag) like '%q1_2022%'
--             or lower(epics.label_tag) like '%q2_2022%'
--             or lower(epics.label_tag) like '%q3_2022%'
--             or lower(epics.label_tag) like '%q4_2022%')
