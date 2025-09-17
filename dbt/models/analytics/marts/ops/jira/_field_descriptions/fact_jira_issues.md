# fact_jira_issues


## IDs

## Strings

{% docs fact_jira_issues__customfield_14117_voters_departments %}
Product Feedback Project: List of Voters Departments -
label: List of Voters Departments - 
Source: JIRA  -customfield_14117 users Departments - 
Business Owner: mihir.vibhu@deel.com.
{% enddocs %}

{% docs fact_jira_issues__assignees %}
Array containing all ever users assigned to the issue at any point in time
{% enddocs %}

{% docs fact_jira_issues__assignee_department %}
Assignee Deel Engange Department
{% enddocs %}

{% docs fact_jira_issues__assignee_direct_manager_email %}
Assignee Deel Engange direct Manager Email
{% enddocs %}

{% docs fact_jira_issues__assignee_direct_manager_name %}
Assignee Deel Engange direct Manager Name
{% enddocs %}

{% docs fact_jira_issues__reporter_department %}
Reporter Department defined in the Deel platform
{% enddocs %}

{% docs fact_jira_issues__reporter_direct_manager_email %}
Reporter Direct Manager email defined in the Deel platform
{% enddocs %}

{% docs fact_jira_issues__reporter_direct_manager_name %}
Reporter Direct Manager Name defined in the Deel platform
{% enddocs %}

{% docs fact_jira_issues__account_owner_department %}
Account Owner Department defined in the Deel platform
{% enddocs %}

{% docs fact_jira_issues__account_owner_direct_manager_email %}
Account Owner Direct Manager email defined in the Deel platform
{% enddocs %}

{% docs fact_jira_issues__account_owner_direct_manager_name %}
Account Owner Direct Manager Name defined in the Deel platform
{% enddocs %}

{% docs fact_jira_issues__oshd_main_or_escalated %}
Custom logic to define if an OSHD subtaks was created (main) or escalated(escalated from another team)
{% enddocs %}

{% docs fact_jira_issues__documents_oshd_tier %}
OSHD Tier assigned to Jira issues related to Documents.
{% enddocs %}

{% docs fact_jira_issues__verification_oshd_tier %}
OSHD Tier assigned to Jira issues related to Verification.
{% enddocs %}

{% docs fact_jira_issues__oshd_number_of_escalated_tickets %}
Custom logic to calculate if an OSHD subtaks escalated(escalated from another team)
{% enddocs %}

{% docs fact_jira_issues__oshd_duration_min_of_escalated_tickets %}
Custom logic to calculate the handling duration an OSHD subtaks escalated(escalated from another team).How much time did it take to resolve escalated issues (in minutes)?
{% enddocs %}


## Booleans
{% docs fact_jira_issues__is_coreops_sla_response_breached %}
Custom logic to flag if an OPS response SLA was breached
{% enddocs %}

{% docs fact_jira_issues__is_coreops_sla_resolution_breached %}
Custom logic to flag if an OPS Resolution SLA was breached
{% enddocs %}

{% docs fact_jira_issues__is_any_coreops_sla_breached %}
Custom logic to flag if an OPS SLA was breached
{% enddocs %}

## Numerics
{% docs fact_jira_issues__department_resolution_time_stop_time %}
Department Resolution Time Stop Timestamp to do calculations in jira_issues view on a ticket level for GSC
{% enddocs %}

## Dates

## Timestamps

## Semi Structured
{% docs fact_jira_issues__total_prms_per_country %}
Indicates the total number of PRMs assigned to the employment country field inserted in the jira ticket
{% enddocs %}












