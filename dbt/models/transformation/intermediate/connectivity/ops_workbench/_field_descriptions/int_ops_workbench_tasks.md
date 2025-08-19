# int_ops_workbench_tasks

{% docs int_ops_workbench_tasks__requester_profile_id %}
User ID from task description, link to dim_profile table
{% enddocs %}

{% docs int_ops_workbench_tasks__admin_link %}
Concatenated link to access workbench task in admin directly
{% enddocs %}

{% docs int_ops_workbench_tasks__assignee_email %}
Task assignee user email.
{% enddocs %}

{% docs int_ops_workbench_tasks__time_in_escalated_minutes %}
Total time the task remained in "ESCALATED" status in minutes.
{% enddocs %}

{% docs int_ops_workbench_tasks__time_on_hold_minutes %}
Total time the task remained in "ON_HOLD" status in minutes.
{% enddocs %}

{% docs int_ops_workbench_tasks__time_on_hold_after_in_progress_minutes %}
Total time the task remained in "ON_HOLD" status in minutes, only counting time after the task was moved to "IN_PROGRESS".
{% enddocs %}

{% docs int_ops_workbench_tasks__time_in_escalated_after_in_progress_minutes %}
Total time the task remained in "ESCALATED" status in minutes, only counting time after the task was moved to "IN_PROGRESS".
{% enddocs %}

{% docs int_ops_workbench_tasks__time_paused_after_in_progress_minutes %}
Total time the task SLA was paused in minutes (escalated + on hold), only counting time after the task was moved to "IN_PROGRESS".
{% enddocs %}

{% docs int_ops_workbench_tasks__time_paused_seconds %}
Time that the task SLA was paused in seconds (usually on hold and escalated), including weekends
{% enddocs %}

{% docs int_ops_workbench_tasks__time_paused_business_seconds %}
Time that the task SLA was paused in seconds (usually on hold and escalated), excluding weekends
{% enddocs %}

{% docs int_ops_workbench_tasks__completed_at %}
Last time task status was changed to "COMPLETED"
{% enddocs %}

{% docs int_ops_workbench_tasks__moved_in_progress_at %}
First time task status was changed to "IN_PROGRESS"
{% enddocs %}

{% docs int_ops_workbench_tasks__moved_to_do_at %}
First time task status was changed to "TO_DO"
{% enddocs %}

{% docs int_ops_workbench_tasks__assigned_at %}
First time task was assigned to agent
{% enddocs %}

{% docs int_ops_workbench_tasks__escalated_at %}
First time task status was changed to "ESCALATED"
{% enddocs %}

{% docs int_ops_workbench_tasks__on_hold_at %}
First time task status was changed to "ON HOLD"
{% enddocs %}

{% docs int_ops_workbench_tasks__first_status_change_at %}
First time task status was changed in the task logs
{% enddocs %}

{% docs int_ops_workbench_tasks__last_reopened_at %}
This column works in conjunction with `is_reopened` and when `is_reopened = true`.
Timestamp when the task was most recently transitioned to status escalated, in progress, on hold, or to do.
{% enddocs %}

{% docs int_ops_workbench_tasks__is_breached_sla %}
True if completed time or current time higher than due_at time
{% enddocs %}

{% docs int_ops_workbench_tasks__is_close_to_breach_sla %}
True if completed time or current time is closer than 2 days from the due_date.
{% enddocs %}

{% docs int_ops_workbench_tasks__is_reopened %}
Whether or not the task had status either closed or completed at some point and was transitioned to status escalated, in progress, on hold, or to do at some time after
{% enddocs %}

{% docs int_ops_workbench_tasks__time_to_last_reopened_seconds %}
Seconds between when the task was last reopened and when the task was last closed or completed before that
{% enddocs %}

{% docs int_ops_workbench_tasks__created_by_user_email %}
The email address of the user who created the task.
{% enddocs %}

{% docs int_ops_workbench_tasks__is_deprecated_task %}
Indicates if the task is deprecated in the task configuration.
{% enddocs %}

{% docs int_ops_workbench_tasks__creation_actor_type %}
Indicates if the task was created by the system or user.
{% enddocs %}

{% docs int_ops_workbench_tasks__conclusion_actor_type %}
Indicates if the task was concluded by system or user.
{% enddocs %}

{% docs int_ops_workbench_tasks__custom_fields_details %}
JSON object mapping each custom field name to its corresponding value for the task.
{% enddocs %}

{% docs int_ops_workbench_tasks__number_of_sales_credits %}
Count of unique sales credits linked to a Workbench task.
{% enddocs %}

{% docs int_ops_workbench_tasks__is_sla_paused_by_escalated_status %}
Set as FALSE bc field was upstream deprecated
{% enddocs %}

{% docs int_ops_workbench_tasks__is_sla_paused_by_on_hold_status %}
Set as FALSE bc field was upstream deprecated
{% enddocs %}

{% docs int_ops_workbench_tasks__is_sla_paused_by_status_change %}
Set as FALSE bc field was upstream deprecated
{% enddocs %}