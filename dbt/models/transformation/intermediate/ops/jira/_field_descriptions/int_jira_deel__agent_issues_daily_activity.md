# int_jira_deel__agent_issues_daily_activity

## Primary ID
{% docs int_jira_deel__agent_issues_daily_activity__unique_key %}
Unique key on an issue x agent x day granularity. Formed using 'date', 'agent_user_id' and 'issue_id'.
{% enddocs %}

## IDs
{% docs int_jira_deel__agent_issues_daily_activity__issue_day_key %}
Unique key on a ticket x day granularity. Formed using 'date' and 'issue_id'.
{% enddocs %}

{% docs int_jira_deel__agent_issues_daily_activity__agent_day_key %}
Unique key on an agent x day granularity. Formed using 'date' and 'agent_user_id'.
{% enddocs %}

{% docs int_jira_deel__agent_issues_daily_activity__issue_id %}
Unique ID of the issue from JIRA.
{% enddocs %}

{% docs int_jira_deel__agent_issues_daily_activity__agent_user_id %}
Unique ID of the user that is actioning on an issue eg. breached SLA, solved ticket etc.
{% enddocs %}

{% docs int_jira_deel__agent_issues_daily_activity__eod_assigned_agent_id %}
Unique ID of the agent that was assigned to the issue at the end of the day.
{% enddocs %}

## Strings
{% docs int_jira_deel__agent_issues_daily_activity__eod_status %}
Status of the issue at the end of the day.
{% enddocs %}

{% docs int_jira_deel__agent_issues_daily_activity__eod_assigned_agent_name %}
Name of the agent that was assigned to the issue at the end of the day.
{% enddocs %}

{% docs int_jira_deel__agent_issues_daily_activity__eod_assigned_team_name %}
Name of the team that was assigned to the ticket at the end of the day (from "team owning the request" custom field).
{% enddocs %}

{% docs int_jira_deel__agent_issues_daily_activity__eod_status_category %}
Status category of the ticket at the end of the day.
{% enddocs %}

{% docs int_jira_deel__agent_issues_daily_activity__eod_ops_sd_subcategory %}
Ops SD subcategory at the end of the day.
{% enddocs %}

{% docs int_jira_deel__agent_issues_daily_activity__linked_oshd_what_is_lacking_escalation_reasons %}
Array containing the reasons for escalation in the linked OSHD issues, if applicable.
{% enddocs %}

## Dates
{% docs int_jira_deel__agent_issues_daily_activity__d_date %}
Date spine.
{% enddocs %}

## Numerics
{% docs int_jira_deel__agent_issues_daily_activity__d_day_number %}
Date spine day of month.
{% enddocs %}

{% docs int_jira_deel__agent_issues_daily_activity__days_since_created %}
Number of days since the issue was created.
{% enddocs %}

{% docs int_jira_deel__agent_issues_daily_activity__first_reply_breach_count_by_agent %}
Number of FRT breached by the agent on the issue on each day.
{% enddocs %}

{% docs int_jira_deel__agent_issues_daily_activity__reply_breach_count_by_agent %}
Number of reply time SLAs breached by the agent on the issue on each day.
{% enddocs %}

{% docs int_jira_deel__agent_issues_daily_activity__resolution_time_breach_count_by_agent %}
Number of resolution time SLAs breached by the agent on the issue on each day.
{% enddocs %}

{% docs int_jira_deel__agent_issues_daily_activity__processing_time_breach_count_by_agent %}
Number of processing time SLAs breached by the agent on the issue on each day.
{% enddocs %}

{% docs int_jira_deel__agent_issues_daily_activity__times_resolved_by_agent %}
Number of times the issue was solved by the agent on each day.
{% enddocs %}

{% docs int_jira_deel__agent_issues_daily_activity__public_comment_count_by_agent %}
Number of public comments left by the agent on this issue on this day.
{% enddocs %}

{% docs int_jira_deel__agent_issues_daily_activity__internal_comment_count_by_agent %}
Number of internal comments left on the issue by the agent
{% enddocs %}

{% docs int_jira_deel__agent_issues_daily_activity__times_assigned_to_agent %}
Number of times the issue was assigned to the agent on each day.
{% enddocs %}

{% docs int_jira_deel__agent_issues_daily_activity__times_handled_by_agent %}
Number of times the issue was handled by the agent on each day.
{% enddocs %}

{% docs int_jira_deel__agent_issues_daily_activity__issue_csat_score_for_agent %}
CSAT score rated for this issue, linked to the agent assigned at the time of the rating.
{% enddocs %}

## Booleans
{% docs int_jira_deel__agent_issues_daily_activity__is_issue_created %}
Boolean to indicate the day the issue was created.
{% enddocs %}

{% docs int_jira_deel__agent_issues_daily_activity__was_first_resolved_by_agent %}
Boolean to indicate the date that the issue was solved for the first time and by which agent.
{% enddocs %}

{% docs int_jira_deel__agent_issues_daily_activity__was_finally_resolved_by_agent %}
Boolean to indicate the date that the issue was solved for the last time and by which agent.
{% enddocs %}

{% docs int_jira_deel__agent_issues_daily_activity__is_first_escalated_by_agent %}
Boolean to indicate the day the issue was first escalated and by which agent.
{% enddocs %}

## Timestamps
## Semi-structured data
