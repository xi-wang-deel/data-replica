# int_ops_workbench_tasks

{% docs int_ops_workbench_tasks__requester_profile_id %}
User ID from task description, link to dim_profile table
{% enddocs %}

{% docs int_ops_workbench_tasks__admin_link %}
Concatenated link to access workbench task in admin directly
{% enddocs %}

{% docs int_ops_workbench_tasks__assignee_email %}
Assignee email from dim_user table
{% enddocs %}

{% docs int_ops_workbench_tasks__time_in_escalated_minutes %}
Time task was in "ESCALATED" status in minutes
{% enddocs %}

{% docs int_ops_workbench_tasks__time_on_hold_minutes %}
Time task was in "ON_HOLD" status in minutes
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

{% docs int_ops_workbench_tasks__first_status_change_at %}
First time task status was changed in the task logs
{% enddocs %}

{% docs int_ops_workbench_tasks__last_reopened_at %}
This column works in conjunction with `is_reopened` and when `is_reopened = true`.
Timestamp when the task was most recently transitioned to status escalated, in progress, on hold, or to do.
{% enddocs %}

{% docs int_ops_workbench_tasks__is_breached_sla %}
True if completed or current time higher than due_at time
{% enddocs %}

{% docs int_ops_workbench_tasks__is_reopened %}
Whether or not the task had status either closed or completed at some point and was transitioned to status escalated, in progress, on hold, or to do at some time after
{% enddocs %}

{% docs int_ops_workbench_tasks__time_to_last_reopened_seconds %}
Seconds between when the task was last reopened and when the task was last closed or completed before that
{% enddocs %}


# int_ops_workbench_daily_user_status

{% docs int_ops_workbench_daily_user_status__unique_key %}
Primary surrogate key
{% enddocs %}

{% docs int_ops_workbench_daily_user_status__ops_users_id %}
Foreign key, linked to ops workbench user id
{% enddocs %}

{% docs int_ops_workbench_daily_user_status__online_duration_seconds %}
Duration of user being in online status for the given day in seconds
{% enddocs %}

{% docs int_ops_workbench_daily_user_status__online_duration_minutes %}
Duration of user being in online status for the given day in minutes
{% enddocs %}

{% docs int_ops_workbench_daily_user_status__online_duration_hours %}
Duration of user being in online status for the given day in hours
{% enddocs %}

{% docs int_ops_workbench_daily_user_status__offline_duration_seconds %}
Duration of user being in offline status for the given day in seconds
{% enddocs %}

{% docs int_ops_workbench_daily_user_status__offline_duration_minutes %}
Duration of user being in offline status for the given day in minutes
{% enddocs %}

{% docs int_ops_workbench_daily_user_status__offline_duration_hours %}
Duration of user being in offline status for the given day in hours
{% enddocs %}

{% docs int_ops_workbench_daily_user_status__total_duration_seconds %}
Sum of online and offline durations for user and day in seconds
{% enddocs %}

{% docs int_ops_workbench_daily_user_status__date %}
Day for a given user
{% enddocs %}
