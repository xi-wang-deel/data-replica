# int_organization_onboarding_steps

{% docs int_organization_onboarding_steps__onboarding_step_id %}
Primary key for the onboarding step
{% enddocs %}

{% docs int_organization_onboarding_steps__organization_id %}
Unique key
{% enddocs %}

{% docs int_organization_onboarding_steps__checklist_type %}
Type of the checklist associated with the onboarding step
{% enddocs %}

{% docs int_organization_onboarding_steps__current_step %}
Indicates the current step in the onboarding process
{% enddocs %}

{% docs int_organization_onboarding_steps__is_dismissible %}
Boolean for the step not being mandatory
{% enddocs %}

{% docs int_organization_onboarding_steps__current_step_completed_at %}
Timestamp of when the current step was completed
{% enddocs %}

{% docs int_organization_onboarding_steps__organization_created_at %}
Timestamp of when the organization was created
{% enddocs %}

{% docs int_organization_onboarding_steps__profile_type %}
Organization
{% enddocs %}

{% docs int_organization_onboarding_steps__minutes_spent_at_each_step %}
Minutes spent at each step
{% enddocs %}

{% docs int_organization_onboarding_steps__previous_step %}
The previous step in the onboarding process
{% enddocs %}

{% docs int_organization_onboarding_steps__seconds_spent_at_each_step %}
Seconds spent at each step
{% enddocs %}

{% docs int_organization_onboarding_steps__total_time_spent_on_all_steps %}
Total time spent on all steps in seconds (per organization)
{% enddocs %}

{% docs int_organization_onboarding_steps__previous_step_completed_at %}
Timestamp of when the previous step was completed
{% enddocs %}

{% docs int_organization_onboarding_steps__minutes_spent_since_org_creation %}
Minutes spent between Org creation and current step completion. 
{% enddocs %}