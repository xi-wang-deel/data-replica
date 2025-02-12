
{% docs stg_vitally_deel_tasks__task_id %}
Vitally's unique ID for the Task
{% enddocs %}

{% docs stg_vitally_deel_tasks__account_id %}
The ID of the Vitally Account the Task is for
{% enddocs %}

{% docs stg_vitally_deel_tasks__category_id %}
The ID of the Vitally Note Category the Note belongs to
{% enddocs %}

{% docs stg_vitally_deel_tasks__assigned_to %}
The ID of the Vitally Admin who is assigned to the Task
{% enddocs %}

{% docs stg_vitally_deel_tasks__completed_by %}
The ID of the Vitally Admin who completed to the Task
{% enddocs %}

{% docs stg_vitally_deel_tasks__vitally_link %}
External link to view the object in the Vitally UI
{% enddocs %}

{% docs stg_vitally_deel_tasks__name %}
The subject or title of the Task
{% enddocs %}

{% docs stg_vitally_deel_tasks__description %}
The body of the Task, may include HTML
{% enddocs %}

{% docs stg_vitally_deel_tasks__project_name %}
Extracted title to the task's project
{% enddocs %}

{% docs stg_vitally_deel_tasks__is_task_completed %}
Returns TRUE if there completed date is present for a task
{% enddocs %}

{% docs stg_vitally_deel_tasks__is_task_late %}
Returns TRUE when a vitally task is completed after its due date, OR if it is incomplete and past its due date
{% enddocs %}

{% docs stg_vitally_deel_tasks__is_task_overdue %}
Returns TRUE if due date is prior to current date and task is not completed.
{% enddocs %}

{% docs stg_vitally_deel_tasks__is_task_missing_due_date %}
Returns TRUE if a vitally task is missing a due date
{% enddocs %}

{% docs stg_vitally_deel_tasks__is_task_open %}
Returns TRUE if due date is in the future and a task is incomplete
{% enddocs %}

{% docs stg_vitally_deel_tasks__due_date %}
The date-time of when the object is due
{% enddocs %}

{% docs stg_vitally_deel_tasks__completed_date %}
Truncated date for the completed_at timestamp
{% enddocs %}

{% docs stg_vitally_deel_tasks__completed_at %}
The timestamp of when the Task was completed
{% enddocs %}

{% docs stg_vitally_deel_tasks__created_at %}
Datetime the Task was created
{% enddocs %}

{% docs stg_vitally_deel_tasks__updated_at %}
Datetime the Task was last updated
{% enddocs %}

{% docs stg_vitally_deel_tasks__archived_at %}
Datetime the Task was deleted
{% enddocs %}

{% docs stg_vitally_deel_tasks__tags %}
An array of string tags to associate to the note
{% enddocs %}

{% docs stg_vitally_deel_tasks__traits %}
A key-value JSON object of custom note traits. See below for more details.
{% enddocs %}

{% docs stg_vitally_deel_tasks__projects %}
An array of project IDs and names { id, name }[]
{% enddocs %}

{% docs stg_vitally_deel_tasks__dbt_updated_at %}
Timestamp that the record was last updated in our database.
{% enddocs %}

{% docs stg_vitally_deel_tasks__project_id %}
Project ID that the task is connected to in Vitally.
{% enddocs %}
