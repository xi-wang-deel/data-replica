# stg_deel_integrations__survey_applications

{% docs stg_deel_integrations__survey_applications__survey_application_id %}
Primary key
{% enddocs %}

{% docs stg_deel_integrations__survey_applications__logo_url %}
URL of the application logo
{% enddocs %}

{% docs stg_deel_integrations__survey_applications__name %}
Name of the application
{% enddocs %}

{% docs stg_deel_integrations__survey_applications__category %}
Category of the application
{% enddocs %}

{% docs stg_deel_integrations__survey_applications__tier %}
Application popularity tier
{% enddocs %}

{% docs stg_deel_integrations__survey_applications__is_postgres_deleted %}
Whether the contract is deleted from the postgres database
{% enddocs %}


# stg_deel_integrations__survey_submissions

{% docs stg_deel_integrations__survey_submissions__survey_submission_id %}
Primary key
{% enddocs %}

{% docs stg_deel_integrations__survey_submissions__organization_id %}
Reference to `deel_public.organizations` table
{% enddocs %}

{% docs stg_deel_integrations__survey_submissions__user_id %}
Reference to `deel_public.users` table
{% enddocs %}

{% docs stg_deel_integrations__survey_submissions__variant %}
Survey variant identifier
{% enddocs %}

{% docs stg_deel_integrations__survey_submissions__created_at %}
When the submission was created
{% enddocs %}

{% docs stg_deel_integrations__survey_submissions__apps_survey_data %}
Data for the survey corresponding to a list of applications
{% enddocs %}

# stg_deel_integrations__calendar_usage

{% docs stg_deel_integrations__calendar_usage__calendar_usage_id %}
Calendar usage id. Primary key
{% enddocs %}

{% docs stg_deel_integrations__calendar_usage__organization_id %}
Reference to `deel_public.organizations` table
{% enddocs %}

{% docs stg_deel_integrations__calendar_usage__count_times_link_used %}
How many times the calendar link was used
{% enddocs %}

{% docs stg_deel_integrations__calendar_usage__created_at %}
When the record with integration was created
{% enddocs %}

{% docs stg_deel_integrations__calendar_usage__updated_at %}
Last time when the record with integration was updated
{% enddocs %}

# stg_deel_integrations__integrations

{% docs stg_deel_integrations__integrations__integration_id %}
Old number ID of the integration.
{% enddocs %}

{% docs stg_deel_integrations__integrations__integration_uuid %}
UUID of the integration.
{% enddocs %}

{% docs stg_deel_integrations__integrations__integration_schema_id %}
Number ID of the schema related to the integration.
{% enddocs %}

{% docs stg_deel_integrations__integrations__integration_schema_uuid %}
UUID of the schema related to the integration.
{% enddocs %}

{% docs stg_deel_integrations__integrations__is_active %}
Flag indicating whether the integration is active.
{% enddocs %}

{% docs stg_deel_integrations__integrations__is_test %}
Flag indicating whether the integration a test integration.
{% enddocs %}

{% docs stg_deel_integrations__integrations__activated_at %}
The timestamp when the integration was activated (first used).
{% enddocs %}

{% docs stg_deel_integrations__integrations__is_notification_plugin_enabled %}
Flag indicating whether a notification plugin was enabled.
{% enddocs %}

{% docs stg_deel_integrations__integrations__is_sso_plugin_enabled %}
Flag indicating whether a sso plugin was enabled.
{% enddocs %}

{% docs stg_deel_integrations__integrations__integration_category %}
The category of the integration e.g. `ats`, `accounting`, `calendar`, `expense management`, `hris` etc.
{% enddocs %}


# stg_deel_integrations__integration_schemas

{% docs stg_deel_integrations__integration_schemas__daily_num_active_integrations %}
The number of active integrations, updated daily in the source.
{% enddocs %}

{% docs stg_deel_integrations__integration_schemas__integration_name %}
The name of the integration. e.g. `slack`, `bamboohr`, `xero` etc.
{% enddocs %}

{% docs stg_deel_integrations__integration_schemas__integration_type %}
The type of the integration. e.g. `deel_hr`, `deel_accounting`, `sso`
{% enddocs %}

# stg_deel_integrations__resources

{% docs stg_deel_integrations__resources__resource_id %}
Number ID of the integration resource.
{% enddocs %}

{% docs stg_deel_integrations__resources__resource_uuid %}
UUID of the integration sync attempt.
{% enddocs %}

{% docs stg_deel_integrations__resources__resource_type %}
The type of resource was synced. Can one one of:
- `notification`
- `scheduled_notification`
- `person`
- `sync`
- `ticket`
{% enddocs %}

{% docs stg_deel_integrations__resources__resource_status %}
The status of the resource. Can one one of:
- `notification_sent`
- `scheduled_notification_created`
- `scheduled_notification_sent`
- `people_match_unmatched`
- `sync_complete`
- `ticket_created`
{% enddocs %}

{% docs stg_deel_integrations__resources__data_json %}
Raw data of the resource used to the sync.
{% enddocs %}

{% docs stg_deel_integrations__resources__reference_id %}
The external ID associated with the sync attempt, reference to other entitites in Deel e.g. invoice, payslip etc.
{% enddocs %}


# stg_deel_integrations__integrations_base

{% docs stg_deel_integrations__integrations_base %}
Data Owner: Kadir Senkaya, Connectivity & Fintech  

Slack Channel ID: C05BE04PLTF  

Dev Owner: Integrations  

This table returns one row for each integration created by organization_id.  

Integrations lifecycle is the following:
- created: when user clicks connect, indicates integration_id was created
- connected: when the setup of the integration was completed
- activated: when a resource was synced successfully (a plugin/module/notification was enabled)
- deleted: when integration was deleted/disconnected
{% enddocs %}


{% docs stg_deel_integrations__integrations_base__integration_base_id %}
The unique ID of the table.
{% enddocs %}

{% docs stg_deel_integrations__integrations_base__integration_built_by %}
Who built the integration. Can be `deel` or `partner`.
{% enddocs %}

{% docs stg_deel_integrations__integrations_base__is_activated %}
Flag whether the integration is activated.
{% enddocs %}

{% docs stg_deel_integrations__integrations_base__integration_connected_at %}
Timestamp when the integration was connected.
{% enddocs %}

{% docs stg_deel_integrations__integrations_base__integration_managed_by %}
The team associated with the integration. Can be one of `api`, `connectors`, `strategic integrations`.
{% enddocs %}

{% docs stg_deel_integrations__integrations_base__build_method%}
The build method indicating the infrastructure used to build the integration.
- `connectors`: using connectors infra
- `direct`: the partner's public API
- `partner based`: the partner using Deel API
{% enddocs %}


# stg_deel_integrations__events

{% docs stg_deel_integrations__events__event_id %}
The unique ID for the integration event. The event can be related to integration sync or plugin, currently only for syncs.
{% enddocs %}

{% docs stg_deel_integrations__events__integration_id %}
The ID of the integration.
{% enddocs %}

{% docs stg_deel_integrations__events__resource_id %}
The ID of resource that is synced against the integration.
{% enddocs %}

{% docs stg_deel_integrations__events__raw_external_employee_id %}
The raw employee reference ID for the sync.
{% enddocs %}

{% docs stg_deel_integrations__events__external_employee_id %}
The external employee ID for the sync.
Created as a surrogate key using integration_id and employee_reference_id from the source data.
{% enddocs %}

{% docs stg_deel_integrations__events__legal_entity_id %}
Legal entity ID associated with the sync.
{% enddocs %}

{% docs stg_deel_integrations__events__event_type %}
The type of the event.
{% enddocs %}

{% docs stg_deel_integrations__events__event_status %}
The status of the event.
{% enddocs %}

{% docs stg_deel_integrations__events__event_category %}
The category of the event, currently `sync` only.
{% enddocs %}

{% docs stg_deel_integrations__events__accounting_plugin %}
The accounting integration plugin associated with the sync.
{% enddocs %}

{% docs stg_deel_integrations__events__error_message %}
The error message if the sync results in an error.
{% enddocs %}

{% docs stg_deel_integrations__events__is_synced %}
True if the sync is successful.
{% enddocs %}

{% docs stg_deel_integrations__events__is_error %}
True if the sync is error.
{% enddocs %}

{% docs stg_deel_integrations__events__is_gp_resource %}
True if sync is associated with GP (global payroll).
{% enddocs %}

{% docs stg_deel_integrations__events__is_invoice %}
True if sync is associated with invoice.
{% enddocs %}
