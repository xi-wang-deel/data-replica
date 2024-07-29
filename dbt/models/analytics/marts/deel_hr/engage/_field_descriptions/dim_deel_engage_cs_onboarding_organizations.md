# dim_deel_engage_cs_onboarding_organizations

{% docs dim_deel_engage_cs_onboarding_organizations__organization_id %}
unique key
{% enddocs %}

{% docs dim_deel_engage_cs_onboarding_organizations__organization_created_step_date %}
salesforce Onboarding
{% enddocs %}

{% docs dim_deel_engage_cs_onboarding_organizations__sf_onboarding_date %}
project created in Gainsight
{% enddocs %}

{% docs dim_deel_engage_cs_onboarding_organizations__project_created_in_gs_date %}
account created - time when the org was created
{% enddocs %}

{% docs dim_deel_engage_cs_onboarding_organizations__kick_off_call_date %}
kick off call
{% enddocs %}

{% docs dim_deel_engage_cs_onboarding_organizations__engage_enabled_date %}
engage enabled
{% enddocs %}

{% docs dim_deel_engage_cs_onboarding_organizations__module_closed_date %}
ending with each module
{% enddocs %}

{% docs dim_deel_engage_cs_onboarding_organizations__onboarding_completed_date %}
onboarding completed
{% enddocs %}

{% docs dim_deel_engage_cs_onboarding_organizations__days_spent_in_onboarding %}
time spent in the cs onboarding pipeline
{% enddocs %}

{% docs dim_deel_engage_cs_onboarding_organizations__days_to_sf_onboarding %}
The number of days between the organization creation date and the Salesforce onboarding project creation date
{% enddocs %}

{% docs dim_deel_engage_cs_onboarding_organizations__days_to_project_created_in_gs %}
The number of days between the Salesforce onboarding project creation date and the project creation date in Gainsight
{% enddocs %}

{% docs dim_deel_engage_cs_onboarding_organizations__days_to_kick_off_call %}
The number of days between the Gainsight project creation date and the kickoff call date
{% enddocs %}

{% docs dim_deel_engage_cs_onboarding_organizations__days_to_engage_enabled %}
The number of days between the kickoff call date and the earliest date any Engage feature was enabled
{% enddocs %}

{% docs dim_deel_engage_cs_onboarding_organizations__days_to_module_closed %}
The number of days between the Engage features enabled date and the module closed date
{% enddocs %}

{% docs dim_deel_engage_cs_onboarding_organizations__days_to_onboarding_completed %}
The number of days between the module closed date and the onboarding completed date
{% enddocs %}
