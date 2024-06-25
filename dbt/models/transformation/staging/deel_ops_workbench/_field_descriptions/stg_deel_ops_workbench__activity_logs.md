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