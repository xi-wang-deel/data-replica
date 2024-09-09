select
    'http://letsdeel.atlassian.net/browse/' || fact_jira_issues.issue_key as issue_link,
    fact_jira_issues.assignee_name,
    fact_jira_issues.created_at,
    fact_jira_issues.oshd_request_type2,
    fact_jira_issues.status_name,
    employees.slack_user_id
from
     analytics.dbt_jira.fact_jira_issues
     as fact_jira_issues
left join
     analytics.dbt_jira.fact_jira_slas
     as jira_slas on fact_jira_issues.issue_id = jira_slas.issue_id
left join
     dev_transformation.core.int_deel_employees
     as employees on fact_jira_issues.assignee_email = employees.deel_work_email
where
    fact_jira_issues.status_name not in ('Solved', 'Resolved', 'Closed', 'Closed', 'Closed - Declined', 'Visa To Do', 'Declined')
    and fact_jira_issues.ops_service_help_desk_subgroup = 'Employee Experience Service Desk'
    and jira_slas.sla_name = 'Total Processing Time'
    and jira_slas.is_sla_breached