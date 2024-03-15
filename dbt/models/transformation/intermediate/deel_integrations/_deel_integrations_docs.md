# int_augmented_application_survey_submissions

{% docs int_augmented_application_survey_submissions__survey_submission_id %}
Id of the survey submission
{% enddocs %}

{% docs int_augmented_application_survey_submissions__submission_application_id %}
Application id as it appears in the submissions table. Reference to `deel_integrations.survey_applications`
{% enddocs %}

{% docs int_augmented_application_survey_submissions__submission_application_name %}
Application name as filled out in the survey submission
{% enddocs %}

# int_integration_schemas_mapped

{% docs int_integration_schemas_mapped__is_ms_teams_integration_activated %}
Flag indicating whether MS Teams integration was activated. (a notification plugin enabled and data synced)
{% enddocs %}


# int_integration_syncs

{% docs int_integration_syncs %}
**Data Owner:** Kadir Senkaya, Connectivity & Fintech  
**Slack Channel ID:** C05BE04PLTF  
**DEV Owner:** Integrations  
**Model description:** This table returns syncs against integrations except accounting integrations. One row per sync event.
{% enddocs %}

# int_integration_sync_activities

{% docs int_integration_sync_activities %}
**Data Owner:** Kadir Senkaya, Connectivity & Fintech  
**Slack Channel ID:** C05BE04PLTF  
**DEV Owner:** Integrations  
**Model description:** This table returns active months of integrations requiring ongoing syncs, such as Accounting, HRIS or ATS integrations. One row per integration per month.  
Activity means a successful sync in a month.
Active months start from when the integration was first activated until it is deleted or the current month.
{% enddocs %}

{% docs int_integration_sync_activities__is_active %}
Flag whether the integration is active in a given month.  
For ATS integrations 3-month rolling activity is applied. For other integrations, monthly activity is applied.
{% enddocs %}

{% docs int_integration_sync_activities__deleted_month %}
The month when integration was deleted.
{% enddocs %}

# int_integration_activities

{% docs int_integration_activities %}
**Data Owner:** Kadir Senkaya, Connectivity & Fintech  
**Slack Channel ID:** C05BE04PLTF  
**DEV Owner:** Integrations  
**Model description:** This table returns active months of integrations that don’t require ongoing syncs, such as partner-built integrations, Calendar or Slack. One row per integration per month.  
Activity means the integration is still active (not deleted).
Active months start from when the integration was first activated until it is deleted or the current month.
{% enddocs %}
