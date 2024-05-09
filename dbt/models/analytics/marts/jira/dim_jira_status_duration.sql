{{ config(
    materialized = 'table',
    database = env_var('SNOWFLAKE_ANALYTICS_DB'),
    schema = 'jira',
    tags = ['jira'],
) }}

with base as (
    select
        changelogs.issue_id,
        issues.created_at,
        changelogs.field_name,
        changelogs.field_value_name,
        changelogs.field_updated_at,
        changelogs.is_update_active,
        iff(changelogs.field_value_name ilike 'pending%', true, false) as is_pending_status,
        issues.legal_request_type,
        issues.first_sprint_added_time
    from {{ ref('base_jira_deel__field_history') }} as changelogs
        left join {{ ref('int_jira_deel__issues') }} as issues
            on changelogs.issue_id = issues.issue_id
    where
        changelogs.field_name = 'Status'
        and
        issues.legal_request_type is not null
),

date_diff_calculation as (
    select
        issue_id,
        created_at,
        field_name,
        first_sprint_added_time,
        field_value_name as status,
        field_updated_at as status_updated_at,
        greatest(field_updated_at, first_sprint_added_time) as status_updated_at_after_sprint_add,
        is_update_active,
        is_pending_status,
        lag(field_updated_at) over (partition by issue_id order by field_updated_at desc) as next_status_updated_at,
        lag(field_value_name) over (partition by issue_id order by field_updated_at desc) as next_status,
        coalesce(next_status_updated_at, current_timestamp()) as next_status_updated_at_or_now,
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
        issue_id,

        -- Duration in hours (including weekends)
        sum(case when status = 'New' then date_diff_hours else 0 end) as total_hours_as_new,
        sum(case when status = 'Backlog' then date_diff_hours else 0 end) as total_hours_as_backlog,
        sum(case when status = 'Blocked' then date_diff_hours else 0 end) as total_hours_as_blocked,
        sum(case when status in ('In  Progress', 'In Progress', 'Work in progress') then date_diff_hours else 0 end) as total_hours_as_in_progress,
        sum(case when status = 'Pending External' then date_diff_hours else 0 end) as total_hours_as_pending_external,
        sum(case when status = 'Awaiting Feedback' then date_diff_hours else 0 end) as total_hours_as_awaiting_feedback,
        sum(case when status = 'Pending Internal' then date_diff_hours else 0 end) as total_hours_as_pending_internal,
        sum(case when status in ('On-Hold', 'Hold') then date_diff_hours else 0 end) as total_hours_as_onhold,
        sum(case when status = 'Open' then date_diff_hours else 0 end) as total_hours_as_open,
        sum(case when status = 'Reopened' then date_diff_hours else 0 end) as total_hours_as_reopened,
        sum(case when status = 'Priority Triage' then date_diff_hours else 0 end) as total_hours_as_priority_triage,
        sum(case when status = 'Selected for Development' then date_diff_hours else 0 end) as total_hours_as_selected_for_dev,
        sum(case when status = 'Ready for Development' then date_diff_hours else 0 end) as total_hours_as_ready_for_dev,
        sum(case when status = 'Pending' then date_diff_hours else 0 end) as total_hours_as_pending,
        sum(case when status = 'Pending Call' then date_diff_hours else 0 end) as total_hours_as_pending_call,
        sum(case when status = 'Pending Requestor' then date_diff_hours else 0 end) as total_hours_as_pending_requestor,
        sum(case when status not in ('Resolved', 'Solved') then date_diff_hours else 0 end)
            as total_hours_until_final_solved_without_inbetween_temporary_solved,
        sum(case when status = 'In Review' then date_diff_hours else 0 end) as total_hours_as_in_review,
        sum(case when status = 'In Testing' then date_diff_hours else 0 end) as total_hours_as_in_testing,
        sum(case when status = 'Pending Merge' then date_diff_hours else 0 end) as total_hours_as_pending_merge,
        sum(case when status = 'Ready to Deploy' then date_diff_hours else 0 end) as total_hours_as_ready_to_deploy,
        sum(case when status = 'Pending Customer' then date_diff_hours else 0 end) as total_hours_as_pending_customer,
        sum(case when status = 'Pending External Party' then date_diff_hours else 0 end) as total_hours_as_pending_external_party,
        sum(case when status = 'HRX to Execute' then date_diff_hours else 0 end) as total_hours_as_hrx_to_execute,
        sum(case when status = 'Escalated' then date_diff_hours else 0 end) as total_hours_as_escalated,
        sum(case when status = 'Approval Required' then date_diff_hours else 0 end) as total_hours_as_approval_required,
        sum(case when status = 'Resolved on Branch' then date_diff_hours else 0 end) as total_hours_as_resolved_on_branch,
        sum(case when status = 'Resolved' then date_diff_hours else 0 end) as total_hours_as_resolved,
        sum(case when status = 'QA Blocked' then date_diff_hours else 0 end) as total_hours_as_qa_blocked,
        sum(case when status = 'Not Started' then date_diff_hours else 0 end) as total_hours_as_not_started,
        sum(case when status = 'In discovery' then date_diff_hours else 0 end) as total_hours_as_in_discovery,
        sum(case when status = 'In Design' then date_diff_hours else 0 end) as total_hours_as_in_design,
        sum(case when status = 'Parked' then date_diff_hours else 0 end) as total_hours_as_parked,
        sum(case when status = 'Archive' then date_diff_hours else 0 end) as total_hours_as_archive,
        sum(case when status in ('Clarification Needed', 'Clarification needed') then date_diff_hours else 0 end)
            as total_hours_as_clarification_needed,
        sum(case when status = 'Doc check in progress' then date_diff_hours else 0 end) as total_hours_as_doc_check_in_progress,
        sum(case when status = 'Sent to Vensure' then date_diff_hours else 0 end) as total_hours_as_sent_to_vensure,
        sum(case when status = 'Rebranding in progress' then date_diff_hours else 0 end) as total_hours_as_rebranding_in_progress,
        sum(case when status = 'Getting more info from reporter' then date_diff_hours else 0 end) as total_hours_as_getting_info_from_reporter,
        sum(case when status ilike 'upload % in progress' then date_diff_hours else 0 end) as total_hours_as_upload_in_progress,
        sum(case when status = 'Pending Another Team' then date_diff_hours else 0 end) as total_hours_as_pending_another_team,
        sum(case when status = 'Legal Review' then date_diff_hours else 0 end) as total_hours_as_legal_review,
        sum(case when lower(status) = 'pending entity setup' then date_diff_hours else 0 end) as total_hours_as_pending_entity_setup,
        sum(case when status = 'RFP Team to Execute' then date_diff_hours else 0 end) as total_hours_as_rfp_team_to_execute,
        sum(case when is_pending_status then date_diff_hours else 0 end) as total_hours_as_any_pending_status,

        -- MORE STATUSES TO ADD HERE.

        -- Duration in business hours (excluding weekends)
        sum(case when status = 'New' then date_diff_business_hours else 0 end) as total_business_hours_as_new,
        sum(case when status = 'Backlog' then date_diff_business_hours else 0 end) as total_business_hours_as_backlog,
        sum(case when status = 'Blocked' then date_diff_business_hours else 0 end) as total_business_hours_as_blocked,
        sum(case when status in ('In  Progress', 'In Progress', 'Work in progress') then date_diff_business_hours else 0 end)
            as total_business_hours_as_in_progress,
        sum(case when status = 'Pending External' then date_diff_business_hours else 0 end) as total_business_hours_as_pending_external,
        sum(case when status = 'Awaiting Feedback' then date_diff_business_hours else 0 end) as total_business_hours_as_awaiting_feedback,
        sum(case when status = 'Pending Internal' then date_diff_business_hours else 0 end) as total_business_hours_as_pending_internal,
        sum(case when status in ('On-Hold', 'Hold') then date_diff_business_hours else 0 end) as total_business_hours_as_onhold,
        sum(case when status = 'Open' then date_diff_business_hours else 0 end) as total_business_hours_as_open,
        sum(case when status = 'Reopened' then date_diff_business_hours else 0 end) as total_business_hours_as_reopened,
        sum(case when status = 'Priority Triage' then date_diff_business_hours else 0 end) as total_business_hours_as_priority_triage,
        sum(case when status = 'Selected for Development' then date_diff_business_hours else 0 end) as total_business_hours_as_selected_for_dev,
        sum(case when status = 'Ready for Development' then date_diff_business_hours else 0 end) as total_business_hours_as_ready_for_dev,
        sum(case when status = 'Pending' then date_diff_business_hours else 0 end) as total_business_hours_as_pending,
        sum(case when status = 'Pending Call' then date_diff_business_hours else 0 end) as total_business_hours_as_pending_call,
        sum(case when status in ('Pending Requestor', 'Pending Requester') then date_diff_business_hours else 0 end)
            as total_business_hours_as_pending_requestor,
        sum(case when status not in ('Resolved', 'Solved') then date_diff_business_hours else 0 end)
            as total_business_hours_until_final_solved_without_inbetween_temporary_solved,
        sum(case when status = 'In Review' then date_diff_business_hours else 0 end) as total_business_hours_as_in_review,
        sum(case when status = 'In Testing' then date_diff_business_hours else 0 end) as total_business_hours_as_in_testing,
        sum(case when status = 'Pending Merge' then date_diff_business_hours else 0 end) as total_business_hours_as_pending_merge,
        sum(case when status = 'Ready to Deploy' then date_diff_business_hours else 0 end) as total_business_hours_as_ready_to_deploy,
        sum(case when status = 'Pending Customer' then date_diff_business_hours else 0 end) as total_business_hours_as_pending_customer,
        sum(case when status = 'Pending External Party' then date_diff_business_hours else 0 end) as total_business_hours_as_pending_external_party,
        sum(case when status = 'HRX to Execute' then date_diff_business_hours else 0 end) as total_business_hours_as_hrx_to_execute,
        sum(case when status = 'Escalated' then date_diff_business_hours else 0 end) as total_business_hours_as_escalated,
        sum(case when status = 'Approval Required' then date_diff_business_hours else 0 end) as total_business_hours_as_approval_required,
        sum(case when status = 'Resolved on Branch' then date_diff_business_hours else 0 end) as total_business_hours_as_resolved_on_branch,
        sum(case when status = 'Resolved' then date_diff_business_hours else 0 end) as total_business_hours_as_resolved,
        sum(case when status = 'QA Blocked' then date_diff_business_hours else 0 end) as total_business_hours_as_qa_blocked,
        sum(case when status = 'Not Started' then date_diff_business_hours else 0 end) as total_business_hours_as_not_started,
        sum(case when status = 'In discovery' then date_diff_business_hours else 0 end) as total_business_hours_as_in_discovery,
        sum(case when status = 'In Design' then date_diff_business_hours else 0 end) as total_business_hours_as_in_design,
        sum(case when status = 'Parked' then date_diff_business_hours else 0 end) as total_business_hours_as_parked,
        sum(case when status = 'Archive' then date_diff_business_hours else 0 end) as total_business_hours_as_archive,
        sum(case when status = 'Clarification Needed' then date_diff_business_hours else 0 end) as total_business_hours_as_clarification_needed,
        sum(case when status = 'Doc check in progress' then date_diff_business_hours else 0 end) as total_business_hours_as_doc_check_in_progress,
        sum(case when status = 'Sent to Vensure' then date_diff_business_hours else 0 end) as total_business_hours_as_sent_to_vensure,
        sum(case when status = 'Rebranding in progress' then date_diff_business_hours else 0 end) as total_business_hours_as_rebranding_in_progress,
        sum(case when status = 'Getting more info from reporter' then date_diff_business_hours else 0 end)
            as total_business_hours_as_getting_info_from_reporter,
        sum(case when status ilike 'upload % in progress' then date_diff_business_hours else 0 end) as total_business_hours_as_upload_in_progress,
        sum(case when status = 'Pending Another Team' then date_diff_business_hours else 0 end) as total_business_hours_as_pending_another_team,
        sum(case when status = 'Legal Review' then date_diff_business_hours else 0 end) as total_business_hours_as_legal_review,
        sum(case when lower(status) = 'pending entity setup' then date_diff_business_hours else 0 end)
            as total_business_hours_as_pending_entity_setup,
        sum(case when status = 'RFP Team to Execute' then date_diff_business_hours else 0 end) as total_business_hours_as_rfp_team_to_execute,
        sum(case when is_pending_status then date_diff_business_hours else 0 end) as total_business_hours_as_any_pending_status,

        -- MORE STATUSES TO ADD HERE.

        -- Duration in hours (including weekends) only after the issue is added to a sprint
        sum(case when status = 'New' then date_diff_hours_after_sprint_add else 0 end) as total_hours_as_new_in_sprint,
        sum(case when status = 'Backlog' then date_diff_hours_after_sprint_add else 0 end) as total_hours_as_backlog_in_sprint,
        sum(case when status = 'Blocked' then date_diff_hours_after_sprint_add else 0 end) as total_hours_as_blocked_in_sprint,
        sum(case when status in ('In  Progress', 'In Progress', 'Work in progress') then date_diff_hours else 0 end)
            as total_hours_as_in_progress_in_sprint,
        -- MORE STATUSES TO ADD HERE.

        count(case when status = 'New' then date_diff_hours else 0 end) as total_times_as_new,
        count(case when status in ('In  Progress', 'In Progress', 'Work in progress') then date_diff_hours else 0 end) as total_times_as_in_progress,
        count(case when status = 'Pending Requestor' then date_diff_hours else 0 end) as total_times_as_pending_requestor,
        count(case when status = 'Pending Customer' then date_diff_hours else 0 end) as total_times_as_pending_customer,
        count(case when status = 'Open' then date_diff_hours else 0 end) as total_times_as_open,
        count(case when status = 'Reopened' then date_diff_hours else 0 end) as total_times_as_reopened,
        count(case when status = 'Cancel' then date_diff_hours else 0 end) as total_times_as_cancel,
        count(case when status = 'Clarification Needed' then date_diff_business_hours else 0 end) as total_times_as_clarification_needed,
        count(case when status = 'Doc check in progress' then date_diff_business_hours else 0 end) as total_times_as_doc_check_in_progress,
        count(case when status = 'Sent to Vensure' then date_diff_business_hours else 0 end) as total_times_as_sent_to_vensure,
        count(case when status = 'Rebranding in progress' then date_diff_business_hours else 0 end) as total_times_as_rebranding_in_progress

    from date_diff_calculation
    group by 1
)

select * from status_duration
