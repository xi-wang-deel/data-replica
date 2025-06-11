# int_deel_hr_plugin_connections

{% docs int_deel_hr_plugin_connections__unique_key %}
A surrogate key generated to uniquely identify each record in the plugin connections table.
{% enddocs %}

{% docs int_deel_hr_plugin_connections__plugin_installation_id %}
Unique key for each plugin installation for Deel Engage.
{% enddocs %}

{% docs int_deel_hr_plugin_connections__status %}
The current status of the plugin installation (e.g., ACTIVE, INACTIVE).
{% enddocs %}

{% docs int_deel_hr_plugin_connections__plugin_id %}
The unique identifier for the plugin associated with the installation.
{% enddocs %}

{% docs int_deel_hr_plugin_connections__app_name %}
The name of the app associated with the plugin installation.
{% enddocs %}

{% docs int_deel_hr_plugin_connections__organization_id %}
The unique identifier for the organization associated with the plugin installation.
{% enddocs %}

{% docs int_deel_hr_plugin_connections__billing_plugins_enabled %}
Indicates whether billing plugins are enabled for the organization (true/false).
{% enddocs %}

{% docs int_deel_hr_plugin_connections__billing_planned_stop_on_cycle_at %}
The planned stop date for the billing cycle.
{% enddocs %}

{% docs int_deel_hr_plugin_connections__billing_committed_until_cycle_at %}
The date until which the billing is committed.
{% enddocs %}

{% docs int_deel_hr_plugin_connections__billing_status_changed_at %}
The timestamp when the billing status last changed.
{% enddocs %}

{% docs int_deel_hr_plugin_connections__billing_created_at %}
The timestamp when the billing record was created.
{% enddocs %}

{% docs int_deel_hr_plugin_connections__row_combination_valid_from %}
The start date of the validity period for the combined plugin and billing record.
{% enddocs %}

{% docs int_deel_hr_plugin_connections__row_combination_valid_to %}
The end date of the validity period for the combined plugin and billing record.
{% enddocs %}

{% docs int_deel_hr_plugin_connections__is_current_record %}
Indicates whether the record is the most current version (true/false).
{% enddocs %}

{% docs int_deel_hr_plugin_connections__is_app_active %}
Indicates whether the app is currently active (true/false).
{% enddocs %}

{% docs int_deel_hr_plugin_connections__plugin_type %}
Indicates whether the plugin is a legacy plugin or a platform plugin.
{% enddocs %}

{% docs int_deel_hr_plugin_connections__is_slack_integration_installed %}
Indicates whether the Slack integration is installed (true/false).
{% enddocs %}

{% docs int_deel_hr_plugin_connections__plugin_end_date %}
The date when the plugin was uninstalled or deactivated.
{% enddocs %}