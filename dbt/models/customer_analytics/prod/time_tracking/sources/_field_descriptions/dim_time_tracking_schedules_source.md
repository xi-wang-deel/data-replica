# dim_time_tracking_schedules_source

{% docs dim_time_tracking_schedules_source__daily_break_hours %}
Number of break hours in that day's work schedule
{% enddocs %}

{% docs dim_time_tracking_schedules_source__schedule_name %}
The name of the work schedule
{% enddocs %}

{% docs dim_time_tracking_schedules_source__work_hours_per_week %}
Number of work hours per week
{% enddocs %}

{% docs dim_time_tracking_schedules_source__schedule_details %}
JSON object containing the details of the schedule, including:

day_of_week: The day that the schedule refers to
start_time: Time when schedule day starts
end_time: Time when schedule day ends
work_hours: The total of work hours required on this specific day
{% enddocs %}