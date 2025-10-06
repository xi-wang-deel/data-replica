# int_jira_deel__sprints_history

## IDs 
{% docs int_jira_deel_sprints_history__sprint_history_pk_id %}
Table Primary Key.
{% enddocs %}

{% docs int_jira_deel_sprints_history__issue_id %}
Issue Unique Identifier.
{% enddocs %}

{% docs int_jira_deel_sprints_history__sprint_id %}
Sprint Unique Identifier.
{% enddocs %}

## Strings 
{% docs int_jira_deel_sprints_history__issue_type %}
Issue Type.
{% enddocs %}

{% docs int_jira_deel_sprints_history__priority %}
Issue Priority.
{% enddocs %}

{% docs int_jira_deel_sprints_history__project_name %}
Project Name.
{% enddocs %}

{% docs int_jira_deel_sprints_history__issue_key %}
Issue Key.
{% enddocs %}

{% docs int_jira_deel_sprints_history__sprint_name %}
Indicates Sprint Name defined by User.
{% enddocs %}

{% docs int_jira_deel_sprints_history__sprint_goal %}
Goal Defined by Sprint creator.
{% enddocs %}

{% docs int_jira_deel_sprints_history__sprint_name_or_current %}
Is true if issue was closed in this sprint.
{% enddocs %}

{% docs int_jira_deel_sprints_history__issue_sprint_status_closed %}
Is true if issue was closed in sprint.
{% enddocs %}

{% docs int_jira_deel_sprints_history__issue_sprint_status_open %}
Is true if issue was open in sprint.
{% enddocs %}

{% docs int_jira_deel_sprints_history__issue_sprint_status_created %}
Is true if issue was created in sprint.
{% enddocs %}

## Numerics 
{% docs int_jira_deel_sprints_history__diff_to_newest_sprint %}
Calculates issue sprints duration from creation to last one where it was closed or current.
{% enddocs %}

{% docs int_jira_deel_sprints_history__max_sprint %}
Last Sprint where issue was closed or current.
{% enddocs %}

## Booleans 
{% docs int_jira_deel_sprints_history__issue_added_during_sprint %}
Is true if issue was added at least one hour after the sprint start date.
{% enddocs %}

{% docs int_jira_deel_sprints_history__is_last_sprint %}
True if Last Sprint where issue was closed or current.
{% enddocs %}

## Dates 

## Timestamps 
{% docs int_jira_deel_sprints_history__created_at %}
Issue Created Timestamp.
{% enddocs %}

{% docs int_jira_deel_sprints_history__resolved_at %}
Issue Resolved Timestamp.
{% enddocs %}

{% docs int_jira_deel_sprints_history__first_sprint_added_time %}
Timestamp for the first time an issue was added to a sprint.
{% enddocs %}

{% docs int_jira_deel_sprints_history__sprint_start_date %}
Sprint start timestamp.
{% enddocs %}

{% docs int_jira_deel_sprints_history__sprint_end_date %}
Sprint end timestamp.
{% enddocs %}

{% docs int_jira_deel_sprints_history__sprint_complete_date %}
Sprint Completion timestamp.
{% enddocs %}

## Semi-structured data
