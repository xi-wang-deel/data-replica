select
    'http://letsdeel.atlassian.net/browse/' || fact_jira_issues.issue_key as issue_link,
    fact_jira_issues.assignee_name,
    fact_jira_issues.created_at,
    fact_jira_issues.form_name,
    case
        when fact_jira_issues.resolved_at is null
            then datediff('minute',  fact_jira_issues.sla_starting_timer, current_timestamp)
    end/60 as hours_from_created_to_now,
    employees.slack_user_id
from
     analytics.dbt_jira.fact_jira_issues
     as fact_jira_issues
left join
     transformation.core.int_deel_employees
     as employees on fact_jira_issues.assignee_email = employees.deel_work_email
where
    fact_jira_issues.form_name in ('HRX Expedite', 'Operational Expedite')
    and fact_jira_issues.status_name not in ('Solved', 'Resolved', 'Closed', 'Closed - Declined', 'Visa To Do', 'Declined', 'Done', 'Pending Requestor', 'Pending Requester', 'Pending Another Team')
    and hours_from_created_to_now > 24