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
Number ID of the integration.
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
The timestamp when the integration was activated.
{% enddocs %}

{% docs stg_deel_integrations__integrations__is_notification_plugin_enabled %}
Flag indicating whether a notification plugin was enabled.
{% enddocs %}


# stg_deel_integrations__integration_schemas

{% docs stg_deel_integrations__integration_schemas__daily_num_active_integrations %}
The number of active integrations, updated daily in the source.
{% enddocs %}

{% docs stg_deel_integrations__integration_schemas__integration_name %}
The name of the integrated tool. e.g. `Slack`, `Asana`
{% enddocs %}

{% docs stg_deel_integrations__integration_schemas__integration_type %}
The type of the integration. e.g. `deel_hr`, `deel_accounting`, `sso`
{% enddocs %}

# stg_deel_integrations__resources

{% docs stg_deel_integrations__resources__resource_id %}
Number ID of the integration resource.
{% enddocs %}

{% docs stg_deel_integrations__resources__resource_uuid %}
UUID of the integration resource.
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
