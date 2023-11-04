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
