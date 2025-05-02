# int_ops_workload_tasks

{% docs int_ops_workload_tasks__unique_key %}
Unique idenfier for the model
{% enddocs %}

{% docs int_ops_workload_tasks__task_id %}
Unique idenfier for the task, relevant to the task type
{% enddocs %}

{% docs int_ops_workload_tasks__duration_hours %}
Time taken for the task to be completed in hours. This isn't necessarily the time between created and completed as it may have been paused.
{% enddocs %}

{% docs int_ops_workload_tasks__task_id_type %}
Type of ID that the task id refers to eg ticket_id, contract_id
{% enddocs %}

{% docs int_ops_workload_tasks__task_subtype %}
Subtype of the task, specific to each task type
{% enddocs %}

{% docs int_ops_workload_tasks__task_type %}
Type of the task, specific to each tool
{% enddocs %}

{% docs int_ops_workload_tasks__team %}
The team that carries out the task
{% enddocs %}

{% docs int_ops_workload_tasks__operational_unit %}
The Operational Unit linked to the task. This is normally the same as team, however it can differ for GSC.
{% enddocs %}

{% docs int_ops_workload_tasks__tool %}
The tool where the task is sourced from; jira, zendesk, workbench or admin
{% enddocs %}

{% docs int_ops_workload_tasks__completed_at %}
Timestamp when the task was completed
{% enddocs %}

{% docs int_ops_workload_tasks__started_at %}
Timestamp when the task was started
{% enddocs %}

