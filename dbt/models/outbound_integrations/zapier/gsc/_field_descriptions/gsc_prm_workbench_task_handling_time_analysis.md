# gsc_prm_workbench_task_handling_time_analysis

{% docs gsc_prm_workbench_task_handling_time_analysis__gsc_prm_workbench_task_handling_time_analysis_id %}
Unique surrogate key generated from task_type_name and completed_date to ensure uniqueness at the task type per day grain.
{% enddocs %}

{% docs gsc_prm_workbench_task_handling_time_analysis__avg_handling_time_from_in_progress_excluding_escalated_and_on_hold %}
Average handling time in minutes from when a task was moved to in-progress until completion, excluding time spent escalated or on hold. Calculated as the difference between moved_in_progress_at and completed_at, minus time_on_hold_after_in_progress_minutes and time_in_escalated_after_in_progress_minutes, with a minimum floor of 0.
{% enddocs %}
