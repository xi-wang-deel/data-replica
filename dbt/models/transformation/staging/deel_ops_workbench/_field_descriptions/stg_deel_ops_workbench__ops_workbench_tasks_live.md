# stg_deel_ops_workbench__ops_workbench_tasks_live

{% docs stg_deel_ops_workbench__ops_workbench_tasks_live__task_id %}
ID of the Ops Workbench task.
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_tasks_live__task_configuration_id %}
Task configuration attached to this task. Reference to ops_workbench.task_configurations.id
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_tasks_live__assignee_id %}
The user that is assigned to the case, null if not assigned. Reference to ops_workbench.ops_users.id
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_tasks_live__source_id %}
The source entity for which this task was created
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_tasks_live__created_by_user_id %}
Reference to the Ops User that created the task. Only applies to EOR_EXPENSES
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_tasks_live__name %}
Task name
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_tasks_live__description %}
Task description, kind of the same as Jira ticket description
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_tasks_live__status %}
Task status
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_tasks_live__country %}
Country code
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_tasks_live__country_name %}
Country full name
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_tasks_live__redirect_to_url %}
Redirect URL to redirect the user to
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_tasks_live__sla_time_seconds_historic %}
SLA time in seconds at the moment of creating the task
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_tasks_live__high_priority %}
It is only informed when a task is marked as high priority, so that tasks appear at the top of the list to be completed faster. When the priority is removed, the value goes back to 0. It gives the order in which they appear in the list (higher value first)
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_tasks_live__created_at %}
Timestamp when the task was created
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_tasks_live__due_at %}
Timestamp when the task is due
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_tasks_live__updated_at %}
Timestamp when the task was updated
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_tasks_live__completed_at %}
Timestamp when the task was marked as completed
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_tasks_live___fivetran_synced %}
When the record was synced via Fivetran
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_tasks_live__is_task_completed %}
Indicates if the task has been marked as completed or closed.
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_tasks_live__task_origin %}
Origin of the task.
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_tasks_live__sla_paused_at %}
TBD
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_tasks_live__sla_started_at %}
TBD
{% enddocs %}