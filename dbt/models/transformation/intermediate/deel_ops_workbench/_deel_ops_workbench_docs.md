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

{% docs int_ops_workbench_tasks__is_breached_sla %}
True if completed or current time higher than due_at time
{% enddocs %}
