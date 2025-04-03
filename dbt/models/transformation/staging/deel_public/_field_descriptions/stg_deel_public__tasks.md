# stg_deel_public__tasks

{% docs stg_deel_public__tasks__task_id %}
PK of the table
{% enddocs %}

{% docs stg_deel_public__tasks__organization_id %}
FK to organizations.id
{% enddocs %}

{% docs stg_deel_public__tasks__creation_context_entity_id %}
The id of the entity the task is associated with
{% enddocs %}

{% docs stg_deel_public__tasks__task_type_id %}
FK to task_types
{% enddocs %}

{% docs stg_deel_public__tasks__assignment_id %}
FK to hris_assignments
{% enddocs %}

{% docs stg_deel_public__tasks__description %}
optional description/body of the task
{% enddocs %}

{% docs stg_deel_public__tasks__display_name %}
gives an ability to override the task type display name
{% enddocs %}

{% docs stg_deel_public__tasks__updated_by %}
FK to hris_organization_users. The hris organization user that last updated the task
{% enddocs %}

{% docs stg_deel_public__tasks__creation_context_entity_type %}
The type of the entity the task is associated with
{% enddocs %}

{% docs stg_deel_public__tasks__created_by %}
FK to hris_organization_users. The hris organization user that created the task
{% enddocs %}

{% docs stg_deel_public__tasks__status %}
The status of the task
{% enddocs %}

{% docs stg_deel_public__tasks__resolved_by %}
FK to hris_organization_users. The hris organization user that resolved the task
{% enddocs %}

{% docs stg_deel_public__tasks__priority %}
The priority of the task
{% enddocs %}

{% docs stg_deel_public__tasks__reminder_sent %}
has the reminder been sent already
{% enddocs %}

{% docs stg_deel_public__tasks__remind_at %}
when should the reminder be sent to the assignee/s
{% enddocs %}

{% docs stg_deel_public__tasks__created_at %}
The date the task was created
{% enddocs %}

{% docs stg_deel_public__tasks__resolved_at %}
The date the task was resolved
{% enddocs %}

{% docs stg_deel_public__tasks__updated_at %}
The date and time the task was last updated
{% enddocs %}

{% docs stg_deel_public__tasks__due_date %}
The date the task is due
{% enddocs %}

{% docs stg_deel_public__tasks__expired_at %}
The date the task expires
{% enddocs %}

{% docs stg_deel_public__tasks__data %}
any additional information needed for this task
{% enddocs %}
