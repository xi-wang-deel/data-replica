# fact_jira__daily_activity

## Primary Key
{% docs fact_jira__daily_activity__key %}
Unique daily activity key for the issue.
{% enddocs %}

## IDs
{% docs fact_jira__daily_activity__issue_id %}
Issue identifier from JIRA.
{% enddocs %}

{% docs fact_jira__daily_activity__assignee_id %}
Identifier of the agent assigned to the issue.
{% enddocs %}

## Strings
{% docs fact_jira__daily_activity__status %}
Current status of the issue.
{% enddocs %}

{% docs fact_jira__daily_activity__status_category %}
Category of the issue status (e.g., Done, In Progress).
{% enddocs %}

{% docs fact_jira__daily_activity__team_assigned %}
Name of the team currently assigned to the issue.
{% enddocs %}

{% docs fact_jira__daily_activity__ops_sd_subcategory %}
Operations subcategory related to the issue.
{% enddocs %}

{% docs fact_jira__daily_activity__assignee %}
Name of the agent assigned to the issue.
{% enddocs %}

{% docs fact_jira__daily_activity__linked_oshd_what_is_lacking_escalation_reasons %}
Reasons for escalation linked to what is lacking in OSHD.
{% enddocs %}

{% docs fact_jira__daily_activity__assignee_email %}
Email address of the agent assigned to the issue.
{% enddocs %}

## Numerics
{% docs fact_jira__daily_activity__d_day_number %}
Date spine day of month.
{% enddocs %}

{% docs fact_jira__daily_activity__days_since_created %}
Number of days since the issue was created.
{% enddocs %}

## Booleans
{% docs fact_jira__daily_activity__is_tpt_sla_breached %}
Indicates if the TPT SLA was breached for this issue.
{% enddocs %}

{% docs fact_jira__daily_activity__is_frt_breached %}
Indicates if the FRT SLA was breached for this issue.
{% enddocs %}

{% docs fact_jira__daily_activity__is_reply_time_breached %}
Indicates if the reply time SLA was breached for this issue.
{% enddocs %}

{% docs fact_jira__daily_activity__is_created %}
Indicates if the issue was created on this date.
{% enddocs %}

{% docs fact_jira__daily_activity__is_reopened %}
Indicates if the issue was reopened after being marked as Done.
{% enddocs %}

{% docs fact_jira__daily_activity__is_backlog %}
Indicates if the issue is currently in backlog (not Done).
{% enddocs %}

{% docs fact_jira__daily_activity__is_solved %}
Indicates if the issue status is Done.
{% enddocs %}

{% docs fact_jira__daily_activity__was_escalated %}
Indicates if the issue was escalated.
{% enddocs %}

## Dates
{% docs fact_jira__daily_activity__d_date %}
Calendar Date of the daily activity.
{% enddocs %}

## Timestamps
# (none)

## Semi-structured data
# (none)

