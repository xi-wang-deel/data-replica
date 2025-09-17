# int_jira_deel__daily_activity

## Primary key
{% docs int_jira_daily_activity__key %}
Surrogate key generated using issue_id and d_date.
{% enddocs %}

## IDs
{% docs int_jira_daily_activity__issue_id %}
Issue ID from JIRA.
{% enddocs %}

{% docs int_jira_daily_activity__assignee_id %}
User ID of the Agent assigned to the Issue.
{% enddocs %}

## Strings
{% docs int_jira_daily_activity__status %}
Status of the Issue at end of day (EOD). Status Values are defined internally by each project.
{% enddocs %}

{% docs int_jira_daily_activity__status_category %}
Status Category of the Issue at end of day (EOD). Allowed Values are common to all projects: To Do, In Progress, Done
{% enddocs %}

{% docs int_jira_daily_activity__team_assigned %}
Team Assigned to the Issue at end of day (EOD) - Team Owning the request
{% enddocs %}

{% docs int_jira_daily_activity__ops_sd_subcategory %}
Service Desk Custom Category Assigned to the ticket at end of day (EOD)
{% enddocs %}

{% docs int_jira_daily_activity__assignee %}
Agent assigned to the Issue at end of day (EOD)
{% enddocs %}

{% docs int_jira_daily_activity__assignee_email %}
Email of the Agent assigned to the Issue at end of day (EOD)
{% enddocs %}

## Booleans
{% docs int_jira_daily_activity__is_tpt_sla_breached %}
True if Total Processing Time SLA was already breached at that point in time.
{% enddocs %}

{% docs int_jira_daily_activity__is_created %}
True if Ticket is created at that point in Time.
{% enddocs %}

{% docs int_jira_daily_activity__is_reopened %}
True if Ticket is reopened at that point in Time.
{% enddocs %}

{% docs int_jira_daily_activity__is_backlog %}
True if Ticket is considered backlog at that point in Time.
{% enddocs %}

{% docs int_jira_daily_activity__is_solved %}
True if Ticket is solved at that point in Time.
{% enddocs %}

{% docs int_jira_daily_activity__resolved_on_this_date %}
True if the issue was resolved on this date.
{% enddocs %}

## Numerics
{% docs int_jira_daily_activity__d_day_number %}
Month Day number
{% enddocs %}

{% docs int_jira_daily_activity__days_since_created %}
Number of days since the Issue was created.
{% enddocs %}

## Dates
{% docs int_jira_daily_activity__d_date %}
Calendar date of the record.
{% enddocs %}

## Timestamps
## Semi-structured data
