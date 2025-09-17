# base_jira_deel__field_history

## IDs
{% docs base_jira_deel_field_history__unique_pk_id %}
Primary Key for Changelogs Model.
{% enddocs %}

{% docs base_jira_deel__field_history__issue_id %}
Unique ID of the issue.
{% enddocs %}

{% docs base_jira_deel__field_history__author_id %}
ID of the user who triggered the change.
{% enddocs %}

{% docs base_jira_deel__field_history__field_id %}
ID of the field being changed.
{% enddocs %}

{% docs base_jira_deel__field_history__assigned_user_id %}
Unique ID of the JIRA user assigned to the issue at the time of the field change.
{% enddocs %}

## Strings
{% docs base_jira_deel__field_history__author_name %}
Name of the user who triggered the field change.
{% enddocs %}

{% docs base_jira_deel__field_history__field_name %}
Name of the field being changed.
{% enddocs %}

{% docs base_jira_deel__field_history__field_value_raw %}
Raw value of the field at the time of change.
{% enddocs %}

{% docs base_jira_deel__field_history__field_value_name %}
Readable value of the field option at the time of change.
{% enddocs %}

{% docs base_jira_deel__field_history__assigned_user_name %}
Name of the JIRA user assigned to the issue at the time of the field change.
{% enddocs %}

{% docs base_jira_deel__field_history__issue_status_category %}
The status category of the issue at the time of the field change.
{% enddocs %}

{% docs base_jira_deel__field_history__issue_status %}
The status of the issue at the time of the field change.
{% enddocs %}

{% docs base_jira_deel__field_history__issue_type %}
The type of the issue at the time of the field change.
{% enddocs %}

{% docs base_jira_deel__field_history__ops_sd_subcategory %}
The Ops SD (Service Desk) Subcategory at the time of the field change.
{% enddocs %}

{% docs base_jira_deel__field_history__assigned_team_name %}
Team name assigned to the issue at the time of the field change (from "Team owning the request" custom field).
{% enddocs %}

## Numerics
{% docs base_jira_deel__field_history__field_name_sequence_order_asc %}
Ascending sequence order of the field name.
{% enddocs %}

{% docs base_jira_deel__field_history__field_name_sequence_order_desc %}
Descending sequence order of the field name.
{% enddocs %}

## Booleans
{% docs base_jira_deel__field_history__is_update_active %}
Indicates whether the field update is active.
{% enddocs %}

## Dates / Timestamps
{% docs base_jira_deel__field_history__field_updated_at %}
Timestamp when the field was updated.
{% enddocs %}

## Semi-structured data
## (none listed in SQL)
