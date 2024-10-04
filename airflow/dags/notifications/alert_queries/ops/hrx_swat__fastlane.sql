with base as (
    select
        'http://letsdeel.atlassian.net/browse/' || fact_jira_issues.issue_key as issue_link,
        fact_jira_issues.assignee_name,
        fact_jira_issues.created_at,
        fact_jira_issues.form_name,
        fact_jira_issues.status_name,
        case
            when fact_jira_issues.resolved_at is null
                then datediff('minute',  fact_jira_issues.sla_starting_timer, current_timestamp)
        end/60.0 as hours_from_created_to_now,
        '<@' || employees.slack_user_id || '> ' as slack_user_id,
        '<@' || manager.slack_user_id || '> ' as manager_slack_user_id
    from
        analytics.jira.fact_jira_issues as fact_jira_issues

    left join transformation.core.int_deel_employees as employees
        on fact_jira_issues.assignee_email = employees.deel_work_email

    left join transformation.core.int_deel_employees as manager
        on employees.manager_engage_org_profile_id = manager.engage_org_profile_id
    where
        fact_jira_issues.form_name in ('HRX Expedite', 'Operational Expedite')
        and fact_jira_issues.status_name not in ('Solved', 'Resolved', 'Closed', 'Closed - Declined', 'Visa To Do', 'Declined', 'Done', 'Pending Requestor', 'Pending Requester', 'Pending Another Team')
        and hours_from_created_to_now > 24
)

select 'Hi ' || slack_user_id || ',
    cc. ' || manager_slack_user_id || '
     Heads up for this user regarding the following:
     - Heads up Type: Jira breach
     - Breach Description: Fastlane ticket - Passed the 24hour mark, please action and resolve
     - Jira status: ' || status_name || '
     - Link to the case: ' || issue_link || '
     Details:
     - Issue created: ' || to_char(created_at, 'YYYY-MM-DD HH24:MI:SS') || '
     - Hours since created: ' || hours_from_created_to_now::number || ' hours'
    as message
from base