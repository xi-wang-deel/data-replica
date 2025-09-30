# base_jira_deel__issues

## IDs
{% docs base_jira_deel_issues__assignee_id %}
Unique ID of the jira user currently assigned to the issue
{% enddocs %}

## Strings / Custom
{% docs base_jira_deel_issues__risk_issue_summary %}
Risk project Summary - restricted field
{% enddocs %}

{% docs base_jira_deel_issues__risk_issue_description %}
Risk project Description - restricted field
{% enddocs %}

{% docs jira_deel_issue__custom_issue_type %}
A normalized version of the issue type name, used for grouping issues by teams at a higher level.

This field takes the original `issue_type` (e.g., `"Payroll - Salary"`), extracts the first part before the hyphen (e.g., `"Payroll"`), and replaces any spaces with underscores (e.g., `"Feature Request"` becomes `"Feature_Request"`). This ensures consistent naming for analysis and easier filtering or grouping in dashboards.

Examples:
- `"Payroll - Salary"` → `"Payroll"`
- `"Feature Request - Platform"` → `"Feature_Request"`

Useful for aggregating issue types without environment-specific or team-specific suffixes.
{% enddocs %}

## Booleans
{% docs base_jira_deel_issues__is_user_group_dev %}
Indicates if user is in DEV user group
{% enddocs %}

{% docs base_jira_deel_issues__is_reporter_employee_experience %}
True if user is in HRX group
{% enddocs %}

## Semi-structured data
{% docs base_jira_deel_issues__labels_array %}
Service Desk:  Array with all Labels -
Source: JIRA  - labels aggregated in an array in issue_multiselect_history - 
Business Owner: .
{% enddocs %}

## Dates / Timestamps
{% docs base_jira_deel_issues__first_sprint_added_time %}
Service Desk:  The first time an issue was added to a sprint -
Source: JIRA  -1st customfield_10020 time in issue_multiselect_history - 
Business Owner: .
{% enddocs %}

{% docs base_jira_deel_issues__tpt_breached_at %}
Service Desk:  Timestamp when label TPT_Breached is inserted -
Source: JIRA  - Timestamp when label TPT_Breached is inserted in issue_multiselect_history - 
Business Owner: Mateus Meneghini.
{% enddocs %}

{% docs base_jira_deel_issues__pending_requestor_breached_at %}
Service Desk:  Timestamp when label Pending_Requestor_Breached is inserted -
Source: JIRA  - Timestamp when label Pending_Requestor_Breached is inserted in issue_multiselect_history - 
Business Owner: Mateus Meneghini.
{% enddocs %}

{% docs base_jira_deel_issues__l3_breached_at %}
Service Desk:  Timestamp when label l3-sla-breached is inserted -
Source: JIRA  - Timestamp when label l3-sla-breached is inserted in issue_multiselect_history - 
Business Owner: Mateus Meneghini.
{% enddocs %}


