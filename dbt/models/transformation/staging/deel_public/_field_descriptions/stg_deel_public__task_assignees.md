# stg_deel_public__task_assignees

{% docs stg_deel_public__task_assignees__task_id %}
foreign key to tasks
{% enddocs %}

{% docs stg_deel_public__task_assignees__task_assignee_id %}
PK of the table
{% enddocs %}

{% docs stg_deel_public__task_assignees__assignee %}
fk to hris organization users to define who is the assignee of the task
{% enddocs %}

{% docs stg_deel_public__task_assignees__dismissed_at %}
when the task was dismissed for this assignee
{% enddocs %}
