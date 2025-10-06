# dim_deel_engage_cs_onboarding_organizations

{% docs dim_deel_engage_cs_onboarding_organizations__unique_key %}
Unique key
{% enddocs %}

{% docs dim_deel_engage_cs_onboarding_organizations__organization_id %}
The unique identifier for the organization being onboarded
{% enddocs %}

{% docs dim_deel_engage_cs_onboarding_organizations__onboarding_step %}
The specific step within the onboarding process that the organization is currently in or has completed
{% enddocs %}

{% docs dim_deel_engage_cs_onboarding_organizations__onboarding_step_completed_date %}
The date on which the organization completed the respective onboarding step
{% enddocs %}

{% docs dim_deel_engage_cs_onboarding_organizations__previous_onboarding_step_completed_date %}
The completion date of the previous onboarding step for the organization
{% enddocs %}

{% docs dim_deel_engage_cs_onboarding_organizations__days_spent_in_step %}
The number of days the organization spent in the respective onboarding step
{% enddocs %}

{% docs dim_deel_engage_cs_onboarding_organizations__start_of_onboarding_date %}
Identifies the earliest non-null `onboarding_step_completed_date` where the `onboarding_step` is marked as 'project_created_in_gs', representing the actual start of the onboarding process for an organization
{% enddocs %}

