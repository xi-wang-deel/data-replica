# int_gainsight_success_plan

{% docs int_gainsight_success_plan__location_code %}
Country code associated with the country in the success_plan_location field.
{% enddocs %}

{% docs int_gainsight_success_plan__owner_email %}
Gainsight user email of the success plan owner.
{% enddocs %}

{% docs int_gainsight_success_plan__owner_name %}
Gainsight user name of the success plan owner.
{% enddocs %}

{% docs int_gainsight_success_plan__manager_email %}
Gainsight user email of the manager of the success plan owner.
{% enddocs %}

{% docs int_gainsight_success_plan__manager_name %}
Gainsight user name of the manager of the success plan owner.
{% enddocs %}

{% docs int_gainsight_success_plan__pim_email %}
Payroll Implementation Manager email.
{% enddocs %}

{% docs int_gainsight_success_plan__pim_name %}
Payroll Implementation Manager name.
{% enddocs %}

{% docs int_gainsight_success_plan__pim_manager_email %}
Email of the Payroll Implementation Manager manager.
{% enddocs %}

{% docs int_gainsight_success_plan__pim_manager_name %}
Name of the Payroll Implementation Manager manager.
{% enddocs %}

{% docs int_gainsight_success_plan__opportunity_owner_segment %}
Segment the user is supporting, mapped to SMB / MM / ENT. In case of multiple segments specified 'no_business_unit_attributed' will be used.
{% enddocs %}

{% docs int_gainsight_success_plan__hours_system_sync %}
Hours between Onboarding Project Onboarding Assignment Timestamp and Success Plan Created At.
{% enddocs %}

{% docs int_gainsight_success_plan__is_cancelled %}
Returns TRUE if the Success Plan is cancelled as of the current date.'
{% enddocs %}

{% docs int_gainsight_success_plan__cancelled_date %}
Date when the success plan status was changed to Cancelled - this is created through an activity timeline triggered on the status change for a given SP. Please note we backfill some data using the closed_date, this is due to the cancellation event being created after Gainsight implementation.
{% enddocs %}

{% docs int_gainsight_success_plan__latest_commitment_month %}
Latest planned go-live month, as established on the last available 1st day of the month (if status is 'in progress', 'not started yet' or 'planned').
{% enddocs %}
