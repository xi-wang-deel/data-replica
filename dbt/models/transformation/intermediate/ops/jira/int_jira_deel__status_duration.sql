-- int_jira_deel__status_duration.sql

{{ config(
    materialized = 'table',
    schema = 'ops',
    tags = ['jira']
) }}
--statuses to be used in alphabetical order
{% set statuses = [
    'Approval Required',
    'Archive',
    'Awaiting Feedback',
    'Backlog',
    'Blocked',
    'Cancel',
    'Doc check in progress',
    'Escalated',
    'Getting more info from reporter',
    'HRX to Execute',
    'In Design',
    'In Review',
    'In Testing',
    'In discovery',
    'Legal Review',
    'New',
    'Not Started',
    'Open',
    'Parked',
    'Pending',
    'Pending Another Team',
    'Pending Call',
    'Pending Customer',
    'Pending Entity Setup',
    'Pending External',
    'Pending External Party',
    'Pending Internal',
    'Pending Future Pricing Update',
    'Pending Merge',
    'Pending Requestor',
    'Pending Requester',
    'Priority Triage',
    'QA Blocked',
    'Ready for Development',
    'Ready to Deploy',
    'Rebranding in progress',
    'Reopened',
    'RFP Team to Execute',
    'Resolved',
    'Resolved on Branch',
    'Selected for Development',
    'Sent to Vensure'
] %}

{% set sprint_statuses = [
    'New',
    'Backlog',
    'Blocked'
] %}

{% set gsc_statuses = [
'Pending Requestor',
'Pending Customer',
'Pending Another Team',
'Legal Review',
'Pending Entity Setup',
'Pending Future Pricing Update'
] %}

with base as (
    select
        changelogs.issue_id,
        issues.created_at,
        issues.first_sprint_added_time,
        changelogs.field_name,
        changelogs.field_value_name,
        changelogs.field_updated_at,
        changelogs.is_update_active,
        iff(changelogs.field_value_name ilike 'pending%', true, false) as is_pending_status

    from {{ ref('base_jira_deel__field_history') }} as changelogs
        left join {{ ref('base_jira_deel__issues') }} as issues
            on changelogs.issue_id = issues.issue_id
    where
        changelogs.field_name = 'Status'
),

date_diff_calculation as (
    select
        issue_id,
        first_sprint_added_time,
        field_value_name as status,
        field_updated_at as status_updated_at,
        greatest(field_updated_at, first_sprint_added_time) as status_updated_at_after_sprint_add,
        is_pending_status,
        lag(field_updated_at) over (partition by issue_id order by field_updated_at desc) as next_status_updated_at,
        lag(field_value_name) over (partition by issue_id order by field_updated_at desc) as next_status,
        coalesce(next_status_updated_at, current_timestamp()) as next_status_updated_at_or_now,
        datediff(seconds, status_updated_at, next_status_updated_at_or_now) as date_diff_seconds,
        datediff(minutes, status_updated_at, next_status_updated_at_or_now) / 60 as date_diff_hours,
        iff(
            (datediff(minutes, status_updated_at_after_sprint_add, next_status_updated_at_or_now) / 60) < 0,
            0,
            datediff(minutes, status_updated_at_after_sprint_add, next_status_updated_at_or_now) / 60
        ) as date_diff_hours_after_sprint_add,
        {{ datediff_hours_excluding_weekends('status_updated_at', 'next_status_updated_at_or_now') }} as date_diff_business_hours
    from base
),

status_duration as (
    select

        -- IDs
        issue_id,

        -- Numerics
        -- Duration in hours (including weekends), business hours (excluding weekends), (including weekends) only after the issue is added to a sprint & counts
        {% for status in statuses %}
            sum(case when status = '{{ status }}' then date_diff_hours else 0 end)
                as total_hours_as_{{ status|lower|replace(" ", "_")|replace("-", "_") }},
            sum(case when status = '{{ status }}' then date_diff_business_hours else 0 end)
                as total_business_hours_as_{{ status|lower|replace(" ", "_")|replace("-", "_") }},
            count(case when status = '{{ status }}' then date_diff_hours else 0 end)
                as total_times_as_{{ status|lower|replace(" ", "_")|replace("-", "_") }},
        {% endfor %}

        {% for status in sprint_statuses %}
            sum(case when status = '{{ status }}' then date_diff_hours_after_sprint_add else 0 end)
                as total_hours_as_{{ status|lower|replace(" ", "_")|replace("-", "_") }}_in_sprint,
        {% endfor %}


        -- Duration in seconds (including weekends)
        {% for status in gsc_statuses %}
            sum(case when status = '{{ status }}' then date_diff_seconds else 0 end)
                as total_seconds_as_{{ status|lower|replace(" ", "_")|replace("-", "_") }},
        {% endfor %}

        -- Exceptions to be added here:

        sum(case when status in ('In  Progress', 'In Progress', 'Work in progress') then date_diff_hours else 0 end) as total_hours_as_in_progress,
        sum(case when status in ('In  Progress', 'In Progress', 'Work in progress') then date_diff_business_hours else 0 end)
            as total_business_hours_as_in_progress,
        sum(case when status in ('In  Progress', 'In Progress', 'Work in progress') then date_diff_hours else 0 end)
            as total_hours_as_in_progress_in_sprint,
        count(case when status in ('In  Progress', 'In Progress', 'Work in progress') then date_diff_hours else 0 end) as total_times_as_in_progress,
        sum(case when status in ('On-Hold', 'Hold') then date_diff_hours else 0 end) as total_hours_as_onhold,
        sum(case when status in ('On-Hold', 'Hold') then date_diff_business_hours else 0 end) as total_business_hours_as_onhold,
        sum(case when status ilike 'upload % in progress' then date_diff_hours else 0 end) as total_hours_as_upload_in_progress,
        sum(case when status ilike 'upload % in progress' then date_diff_business_hours else 0 end) as total_business_hours_as_upload_in_progress,
        sum(case when status in ('Clarification Needed', 'Clarification needed') then date_diff_hours else 0 end)
            as total_hours_as_clarification_needed,
        sum(case when status in ('Clarification Needed', 'Clarification needed') then date_diff_business_hours else 0 end)
            as total_business_hours_as_clarification_needed,
        count(case when status = 'Clarification Needed' then date_diff_business_hours else 0 end) as total_times_as_clarification_needed,
        sum(case when status not in ('Resolved', 'Solved') then date_diff_hours else 0 end)
            as total_hours_until_final_solved_without_inbetween_temporary_solved,
        sum(case when status not in ('Resolved', 'Solved') then date_diff_business_hours else 0 end)
            as total_business_hours_until_final_solved_without_inbetween_temporary_solved,
        sum(case when is_pending_status then date_diff_hours else 0 end) as total_hours_as_any_pending_status,
        sum(case when is_pending_status then date_diff_business_hours else 0 end) as total_business_hours_as_any_pending_status

    from date_diff_calculation
    group by 1
)

select *

from
    status_duration
