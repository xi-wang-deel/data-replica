# int_jira_deel__events_history

## IDs
{% docs int_jira_deel_events_history__unique_pk_id %}
Unique surrogate key for the event row, generated using issue_id, event_category, event_started_at, event_ended_at, event_name, and following_event_name.
{% enddocs %}

{% docs int_jira_deel_events_history__issue_id %}
Unique ID of the JIRA issue.
{% enddocs %}

{% docs int_jira_deel_events_history__event_assigned_user_id %}
Unique ID of the user assigned to the issue for this event.
{% enddocs %}

{% docs int_jira_deel_events_history__issue_key %}
Key of the JIRA issue (human-readable identifier).
{% enddocs %}

## Strings
{% docs int_jira_deel_events_history__event_category %}
Category to identify the event tracked.
{% enddocs %}

{% docs int_jira_deel_events_history__author_name %}
The name of the user who triggered the event.
{% enddocs %}

{% docs int_jira_deel_events_history__event_starting_name %}
The name or type of the starting event. An event can be a simple field change like status change or assignment change, or custom events such as handling.
{% enddocs %}

{% docs int_jira_deel_events_history__event_starting_value_raw %}
Raw value associated with the starting event.
{% enddocs %}

{% docs int_jira_deel_events_history__event_starting_value_name %}
Human-readable value for the starting event.
{% enddocs %}

{% docs int_jira_deel_events_history__event_ending_name %}
Name or type of the subsequent event.
{% enddocs %}

{% docs int_jira_deel_events_history__event_ending_value_raw %}
Raw value associated with the subsequent event.
{% enddocs %}

{% docs int_jira_deel_events_history__event_ending_value_name %}
Human-readable value associated with the subsequent event.
{% enddocs %}

{% docs int_jira_deel_events_history__event_status %}
Status of the JIRA issue at the time of the event.
{% enddocs %}

{% docs int_jira_deel_events_history__event_assignee %}
Name of the user assigned to the issue at the time of the event.
{% enddocs %}

{% docs int_jira_deel_events_history__event_status_category %}
Category of the status at the time of the event.
{% enddocs %}

{% docs int_jira_deel_events_history__event_assigned_team %}
Team assigned to the issue at the time of the event.
{% enddocs %}

{% docs int_jira_deel_events_history__event_issue_type %}
Type of the JIRA issue (e.g., Bug, Task, Story).
{% enddocs %}

{% docs int_jira_deel_events_history__event_ops_sd_subcategory %}
Ops Service Desk subcategory for the event.
{% enddocs %}

## Booleans
{% docs int_jira_deel_events_history__is_event_category_first_activity %}
True if the event is the first occurrence within its category for the issue.
{% enddocs %}

{% docs int_jira_deel_events_history__is_event_category_last_activity %}
True if the event is the last occurrence within its category for the issue.
{% enddocs %}

## Numerics
{% docs int_jira_deel_events_history__event_category_activity_sequence_order_asc %}
Chronological order of subevents within an event category, ascending.
{% enddocs %}

{% docs int_jira_deel_events_history__event_category_activity_sequence_order_desc %}
Chronological order of subevents within an event category, descending.
{% enddocs %}

{% docs int_jira_deel_events_history__event_duration_in_seconds %}
Duration of the event in seconds (difference between event_started_at and event_ended_at).
{% enddocs %}

{% docs int_jira_deel_events_history__response_time_in_seconds %}
Time in seconds between the event start and the first response (minimum 0).
{% enddocs %}


## Timestamps
{% docs int_jira_deel_events_history__event_started_at %}
Timestamp when the event started.
{% enddocs %}

{% docs int_jira_deel_events_history__event_ended_at %}
Timestamp when the event ended. Defaults to resolved_at or current_timestamp if null.
{% enddocs %}

{% docs int_jira_deel_events_history__response_time_at %}
Timestamp of the first response related to this event.
{% enddocs %}

## Semi Structured Data
