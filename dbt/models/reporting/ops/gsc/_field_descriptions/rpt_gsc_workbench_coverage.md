# rpt_gsc_workbench_coverage

{% docs rpt_gsc_workbench_coverage__previous_gsc_workbench_schedule_id %}
Unique identifier of the previous GSC workbench schedule that ended before this task's due time. Only populated for tasks due within 1 hour of the current schedule start.
{% enddocs %}

{% docs rpt_gsc_workbench_coverage__previous_agent_name %}
Name of the agent who was scheduled in the previous shift. Shows 'Not Scheduled' when no previous schedule exists within 1 hour of the task due time.
{% enddocs %}

{% docs rpt_gsc_workbench_coverage__previous_agent_email %}
Email address of the agent who was scheduled in the previous shift. Shows 'not_scheduled' when no previous schedule exists within 1 hour of the task due time.
{% enddocs %}

{% docs rpt_gsc_workbench_coverage__previous_schedule_name %}
Name of the previous schedule that ended before this task's due time. Only populated for tasks due within 1 hour of the current schedule start.
{% enddocs %}

{% docs rpt_gsc_workbench_coverage__minutes_from_schedule_start_to_due %}
Time difference in minutes between the schedule start timestamp and the task due timestamp. Positive values indicate the task is due after the schedule starts.
{% enddocs %}

{% docs rpt_gsc_workbench_coverage__minutes_since_previous_schedule_end %}
Time difference in minutes between when the previous schedule ended and when this task is due. Only populated for tasks due within 1 hour of the current schedule start.
{% enddocs %}

{% docs rpt_gsc_workbench_coverage__has_schedule_config %}
Boolean flag indicating whether the task was matched to a schedule configuration.
{% enddocs %}

{% docs rpt_gsc_workbench_coverage__is_due_within_hour_of_schedule_start %}
Boolean flag indicating whether the task is due within 1 hour (60 minutes) of the schedule start time. Used to identify tasks that may need previous agent context.
{% enddocs %}

{% docs rpt_gsc_workbench_coverage__previous_schedule_end_timestamp_utc %}
UTC timestamp when the previous schedule ended. Only populated for tasks due within 1 hour of the current schedule start.
{% enddocs %}
