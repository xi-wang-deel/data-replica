# stg_deel_public__employee_onboarding_steps_statuses

{% docs stg_deel_public__employee_onboarding_steps_statuses__duration_id %}
Join key to employee_onboarding_step_durations
{% enddocs %}

{% docs stg_deel_public__employee_onboarding_steps_statuses__employee_onboarding_step_id %}
Join key to employee_onboarding_steps
{% enddocs %}

{% docs stg_deel_public__employee_onboarding_steps_statuses__employee_onboarding_step_status_id %}
Unique identifier of employee onboarding step status
{% enddocs %}

{% docs stg_deel_public__employee_onboarding_steps_statuses__status %}
Human-readable status
{% enddocs %}

{% docs stg_deel_public__employee_onboarding_steps_statuses__created_at %}
When the status was created, i.e. when the onboarding step reached this status
{% enddocs %}

{% docs stg_deel_public__employee_onboarding_steps_statuses__reverted_at %}
When the onboarding step's status was reverted to this status.
For example, if the status was reverted from "done" to "start", the "start" row will contain the timestamp.
{% enddocs %}

{% docs stg_deel_public__employee_onboarding_steps_statuses__updated_at %}
When the status was last updated.
{% enddocs %}