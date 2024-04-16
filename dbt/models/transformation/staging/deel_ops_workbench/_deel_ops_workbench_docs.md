# stg_deel_ops_workbench__ops_workbench_tasks

{% docs stg_deel_ops_workbench__ops_workbench_tasks__task_id %}
Primary key
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_tasks__task_configuration_id %}
Task configuration attached to this task. Reference to ops_workbench.task_configurations.id
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_tasks__assignee_id %}
The user that is assigned to the case, null if not assigned. Reference to ops_workbench.ops_users.id
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_tasks__source_id %}
The source entity for which this task was created
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_tasks__created_by_user_id %}
Reference to the Ops User that created the task. Only applies to EOR_EXPENSES
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_tasks__name %}
Task name
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_tasks__description %}
Task description, kind of the same as Jira ticket description
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_tasks__status %}
Task status
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_tasks__country %}
Country code
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_tasks__redirect_to_url %}
Redirect URL to redirect the user to
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_tasks__sla_time_seconds_historic %}
SLA time in seconds at the moment of creating the task
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_tasks__high_priority %}
It is only informed when a task is marked as high priority, so that tasks appear at the top of the list to be completed faster. When the priority is removed, the value goes back to 0. It gives the order in which they appear in the list (higher value first)
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_tasks__created_at %}
Timestamp when the task was created
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_tasks__due_at %}
Timestamp when the task is due
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_tasks__updated_at %}
Timestamp when the task was updated
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_tasks__completed_at %}
Timestamp when the task was marked as completed
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_tasks___fivetran_synced %}
When the record was synced via Fivetran
{% enddocs %}


# stg_deel_ops_workbench__ops_workbench_task_logs

{% docs stg_deel_ops_workbench__ops_workbench_task_logs__log_id %}
Primary key
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_task_logs__task_id %}
The task for which this log was created
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_task_logs__actor_id %}
The profile that performed the action on a task
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_task_logs__previous_value %}
Previous state of the task property which was changed
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_task_logs__current_value %}
Current state of the task property which was changed
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_task_logs__log_type %}
Type of log
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_task_logs__actor_type %}
Actor who performed the action
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_task_logs__created_at %}
Timestamp from when the log was created
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_workbench_task_logs___fivetran_synced %}
When the record was synced via Fivetran
{% enddocs %}


# stg_deel_ops_workbench__ops_users

{% docs stg_deel_ops_workbench__ops_users__ops_users_id %}
Primary key
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_users__user_id %}
Foreign key to Users table from public schema (public.users.id)
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_users__created_at %}
Timestamp from when the OPS user was created
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_users__updated_at %}
Timestamp from the last time the OPS user was updated
{% enddocs %}

{% docs stg_deel_ops_workbench__ops_users___fivetran_synced %}
When the record was synced via Fivetran
{% enddocs %}


# stg_deel_ops_workbench__task_configurations

{% docs stg_deel_ops_workbench__task_configurations__task_configuration_id %}
Primary key
{% enddocs %}

{% docs stg_deel_ops_workbench__task_configurations__source_type %}
Type of task
{% enddocs %}

{% docs stg_deel_ops_workbench__task_configurations__sla_time_seconds %}
SLA time in seconds
{% enddocs %}

{% docs stg_deel_ops_workbench__task_configurations__created_at %}
Timestamp from when the task configuration was created.
{% enddocs %}

{% docs stg_deel_ops_workbench__task_configurations__updated_at %}
Timestamp from the last time the task configuration was updated.
{% enddocs %}

{% docs stg_deel_ops_workbench__task_configurations___fivetran_synced %}
When the record was synced via Fivetran
{% enddocs %}

# stg_deel_ops_workbench__custom_field_values

{% docs stg_deel_ops_workbench__custom_field_values__created_at %}
Timestamp from when the task configuration was created.
{% enddocs %}

{% docs stg_deel_ops_workbench__custom_field_values__updated_at %}
Timestamp from the last time the task configuration was updated.
{% enddocs %}

{% docs stg_deel_ops_workbench__custom_field_values___fivetran_synced %}
When the record was synced via Fivetran.
{% enddocs %}

{% docs stg_deel_ops_workbench__custom_field_values__custom_value_id %}
Primary key.
{% enddocs %}

{% docs stg_deel_ops_workbench__custom_field_values__custom_field_configuration_id %}
Reference to the Custom Field Configuration entity.
{% enddocs %}

{% docs stg_deel_ops_workbench__custom_field_values__task_id %}
Reference to the Task entity.
{% enddocs %}

{% docs stg_deel_ops_workbench__custom_field_values__custom_value %}
Value of custom field value.
{% enddocs %}

{% docs stg_deel_ops_workbench__custom_field_values__replacements %}
JSON object with the replacements for the redirect_to_url of the CustomFieldConfiguration.
{% enddocs %}


# stg_deel_ops_workbench__activity_logs

{% docs stg_deel_ops_workbench__activity_logs__activity_logs_id %}
Primary key
{% enddocs %}

{% docs stg_deel_ops_workbench__activity_logs__ops_users_id %}
Foreign key to `ops_workbench.ops_users` table, indicating the actor of this activity
{% enddocs %}

{% docs stg_deel_ops_workbench__activity_logs__affected_entity_id %}
ID of the entity on which the current activity is performed on

The model that connects to this ID depends on `affected_entity_type`.
For example, for affected entity type = 'OpsUser', `affected_entity_id` connects to `ops_workbench.ops_users`
{% enddocs %}

{% docs stg_deel_ops_workbench__activity_logs__activity_log_type %}
Column indicating the activity type
{% enddocs %}

{% docs stg_deel_ops_workbench__activity_logs__affected_entity_type %}
Type of the entity on which the current activity is performed on
{% enddocs %}

{% docs stg_deel_ops_workbench__activity_logs__affected_entity_name %}
Column indicating the name of the entity on which the current activity is performed
{% enddocs %}

{% docs stg_deel_ops_workbench__activity_logs__old_values %}
Comma-separated list of values indicating the old values related to the current activity
i.e. there can be multiple values for certain activity log types
Note, for `USER_STATUS_CHANGED` log type, "true" corresponds to online and "false" is offline
{% enddocs %}

{% docs stg_deel_ops_workbench__activity_logs__new_values %}
Comma-separated list of values indicating the new values related to the current activity
i.e. there can be multiple values for certain activity log types
Note, for `USER_STATUS_CHANGED` log type, "true" corresponds to online and "false" is offline
{% enddocs %}

{% docs stg_deel_ops_workbench__activity_logs__created_at %}
Timestamp when there is a new activity
{% enddocs %}


# stg_deel_ops_workbench__custom_field_configurations

{% docs stg_deel_ops_workbench__custom_field_configurations__created_at %}
Timestamp from when the task configuration was created.
{% enddocs %}

{% docs stg_deel_ops_workbench__custom_field_configurations__updated_at %}
Timestamp from the last time the task configuration was updated.
{% enddocs %}

{% docs stg_deel_ops_workbench__custom_field_configurations___fivetran_synced %}
When the record was synced via Fivetran.
{% enddocs %}

{% docs stg_deel_ops_workbench__custom_field_configurations__custom_field_configuration_id %}
Reference to the Custom Field Value entity.
{% enddocs %}

{% docs stg_deel_ops_workbench__custom_field_configurations__task_configuration_id %}
Reference to the Task Configuration entity.
{% enddocs %}

{% docs stg_deel_ops_workbench__custom_field_configurations__custom_field_name %}
Custom field name.
{% enddocs %}

{% docs stg_deel_ops_workbench__custom_field_configurations__dropdown_values %}
Custom field dropdown values.
{% enddocs %}

{% docs stg_deel_ops_workbench__custom_field_configurations__custom_field_type %}
Type of custom field.
{% enddocs %}

{% docs stg_deel_ops_workbench__custom_field_configurations__mandatory_level %}
Custom field type of mandatory level.
{% enddocs %}

{% docs stg_deel_ops_workbench__custom_field_configurations__reference %}
Reference to identify the CustomFieldConfiguration.
{% enddocs %}

{% docs stg_deel_ops_workbench__custom_field_configurations__redirect_to_url %}
String with the relative url structure where the field should redirect to.
{% enddocs %}

{% docs stg_deel_ops_workbench__custom_field_configurations__is_editable %}
Boolean indicating if the CustomFieldValue is editable by agents.
{% enddocs %}
