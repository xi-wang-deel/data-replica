with base as (
    select
        'http://letsdeel.atlassian.net/browse/' || fact_jira_issues.issue_key as issue_link,
        fact_jira_issues.assignee_name,
        fact_jira_issues.created_at,
        fact_jira_issues.oshd_request_type2,
        fact_jira_issues.status_name,
        '<@' || employees.slack_user_id || '> ' as slack_user_id,
        '<@' || manager.slack_user_id || '> ' as manager_slack_user_id
    from
         analytics.jira.fact_jira_issues as fact_jira_issues

    left join analytics.jira.fact_jira_slas as jira_slas
        on fact_jira_issues.issue_id = jira_slas.issue_id

    left join transformation.core.int_deel_employees as employees
        on fact_jira_issues.assignee_email = employees.deel_work_email

    left join transformation.core.int_deel_employees as manager
        on employees.manager_engage_org_profile_id = manager.engage_org_profile_id

    where
        fact_jira_issues.status_name not in ('Solved', 'Resolved', 'Closed', 'Closed', 'Closed - Declined', 'Visa To Do', 'Declined')
        and fact_jira_issues.ops_service_help_desk_subgroup = 'Employee Experience Service Desk'
        and jira_slas.sla_name = 'Total Processing Time'
        and jira_slas.is_sla_breached
)

select 'Hi ' || coalesce(slack_user_id, '') || ',
    cc. ' || coalesce(manager_slack_user_id, '') || '
     Heads up for this user regarding the following:
     - Heads up Type: Jira breach
     - Breach Description: TPT Breach - Please action & resolve the ticket
     - Jira status: ' || coalesce(status_name, '') || '
     - Link to the case: ' || coalesce(issue_link, '') || '
     Details:
     - Issue created: ' || coalesce(to_char(created_at, 'YYYY-MM-DD HH24:MI:SS'), '') || '
     - OSHD Request Type: ' || coalesce(oshd_request_type2, '')
    as message
from base
