# base_jira_deel__slas

## IDs
{% docs base_jira_deel_slas__unique_key %}
Primary key of table. Formed using sla_id, issue_id, sla_start_time
{% enddocs %}

{% docs base_jira_deel_slas__issue_id %}
Issue ID from JIRA.
{% enddocs %}

{% docs base_jira_deel_slas__sla_breach_assignee_id %}
Unique ID of the JIRA user assigned to the issue at the time that the SLA was breached.
{% enddocs %}

## Strings
{% docs base_jira_deel_slas__sla_name %}
Name of the SLA applied.
{% enddocs %}

{% docs base_jira_deel_slas__sla_category %}
Standardised SLA mapping, updating using the Google sheet. This aims unify SLAs that represent the same metric but have different names in different projects.
{% enddocs %}

{% docs base_jira_deel_slas__sla_breach_assignee_name %}
Name of the JIRA user assigned to the issue at the time that the SLA was breached.
{% enddocs %}

## Numerics
{% docs base_jira_deel_slas__sla_occurrence_order_asc %}
Data Team Rank function to track each SLA interaction per Issue ID.
{% enddocs %}

{% docs base_jira_deel_slas__sla_occurrence_order_desc %}
Data Team Rank function to track each SLA interaction per Issue ID.
{% enddocs %}

## Booleans
{% docs base_jira_deel_slas__is_sla_paused %}
True if SLA is currently paused.
{% enddocs %}

{% docs base_jira_deel_slas__sla_breached_at %}
SLA breach time, Only registered for SLAs with breach tag used accross all SOP projects:  Total Processing Time, Pending Requestor SLA, L3 Processing Time.
{% enddocs %}

{% docs base_jira_deel_slas__is_sla_first_occurrence %}
Indicates the SLA first iteration in case the SLA can be retriggered several times.
{% enddocs %}

{% docs base_jira_deel_slas__is_sla_last_occurrence %}
Indicates the SLA last iteration in case the SLA can be retriggered several times.
{% enddocs %}

{% docs base_jira_deel_slas__is_sla_to_be_filtered %}
Data Team Rank Filter to remove unwanted SLA interactions.
{% enddocs %}

## Dates / Timestamps
{% docs base_jira_deel_slas__sla_start_time %}
Timestamp that Considers latest Creation/Reopening Date to start timing SLA Calculation.
{% enddocs %}

{% docs base_jira_deel_slas__sla_stop_time %}
Stops Timestamp for SLA Calculation.
{% enddocs %}

{% docs base_jira_deel_slas__is_sla_breached %}
True if SLA was breached.
{% enddocs %}

{% docs base_jira_deel_slas__sla_goal_duration_hs %}
Indicates SLA completion target in hours.
{% enddocs %}

{% docs base_jira_deel_slas__sla_goal_duration_seconds %}
Indicates SLA completion target in seconds.
{% enddocs %}

{% docs base_jira_deel_slas__sla_remaining_time_hs %}
Indicates remaining hours until the SLA is breached.
{% enddocs %}

{% docs base_jira_deel_slas__elapsed_time_business_hs_open %}
Spent business hours until the SLA clock was stopped.
{% enddocs %}

{% docs base_jira_deel_slas__elapsed_time_calendar_hs_open %}
Spent hours until the SLA clock was stopped.
{% enddocs %}

{% docs base_jira_deel_slas__elapsed_time_business_seconds_open %}
Spent business seconds until the SLA clock was stopped.
{% enddocs %}

{% docs base_jira_deel_slas__elapsed_time_calendar_seconds_open %}
Spent calendar seconds until the SLA clock was stopped.
{% enddocs %}

{% docs base_jira_deel_slas__first_status_update_after_breach_at %}
First Status Update Timestamp after SLA breach took place. Only registered for SLAs with breach tag used accross all SOP projects:  Total Processing Time, Pending Requestor SLA, L3 Processing Time.
{% enddocs %}

{% docs base_jira_deel_slas__first_comment_after_breach_at %}
First Comment Timestamp after SLA breach took place. Only registered for SLAs with breach tag used accross all SOP projects:  Total Processing Time, Pending Requestor SLA, L3 Processing Time.
{% enddocs %}

