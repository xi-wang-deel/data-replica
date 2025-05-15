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

{% docs stg_deel_ops_workbench__task_configurations___team_id %}
Reference to the Ops Team entity
{% enddocs %}

{% docs stg_deel_ops_workbench__task_configurations__task_type_name %}
The name of task type.
{% enddocs %}

{% docs stg_deel_ops_workbench__task_configurations__task_config_description %}
Description for the task configuration.
{% enddocs %}

{% docs stg_deel_ops_workbench__task_configurations__task_config_type %}
The type of task configuration, can be `automatic`, `escalation` or `manual`.
{% enddocs %}

{% docs stg_deel_ops_workbench__task_configurations__slack_channel_to_notify %}
Slack channel to notify about the updates.
{% enddocs %}

{% docs stg_deel_ops_workbench__task_configurations__is_country_required %}
Boolean indicating if the task requires a country.
{% enddocs %}

{% docs stg_deel_ops_workbench__task_configurations__is_manually_created %}
Boolean indicating if the task is manually created.
{% enddocs %}

{% docs stg_deel_ops_workbench__task_configurations__is_sla_excluding_weekends %}
Boolean indicating if the SLA computation excludes the weekends.
{% enddocs %}

{% docs stg_deel_ops_workbench__task_configurations__sla_start_statuses %}
Task statuses for which the SLA should start.
{% enddocs %}

{% docs stg_deel_ops_workbench__task_configurations__sla_pause_statuses %}
Task statuses for which the SLA should pause.
{% enddocs %}

{% docs stg_deel_ops_workbench__task_configurations__jira_request_type_id %}
The external ID of a Jira Service Desk form migrated to Workbench.
{% enddocs %}

{% docs stg_deel_ops_workbench__task_configurations__is_jira_form_mirrored %}
Indicates whether the task configuration is mirroring a Jira Service Desk form.
{% enddocs %}

{% docs stg_deel_ops_workbench__task_configurations__is_task_config_archived %}
Indicates whether the task configuration is archived.
{% enddocs %}

{% docs stg_deel_ops_workbench__task_configurations__is_sla_paused_by_escalated_status %}
Indicates whether the task SLA is paused when its moved to ESCALATED
{% enddocs %}

{% docs stg_deel_ops_workbench__task_configurations__is_sla_paused_by_on_hold_status %}
Indicates whether the task SLA is paused when its moved to ON HOLD
{% enddocs %}

{% docs stg_deel_ops_workbench__task_configurations__is_sla_paused_by_status_change %}
Indicates whether the task SLA is paused by any status change
{% enddocs %}