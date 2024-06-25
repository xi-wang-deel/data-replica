

# stg_deel_hr__resources

{% docs stg_deel_hr__resources %}
**Data Owner:** Kadir Senkaya, Connectivity & Fintech  
**Slack Channel ID:** C05BE04PLTF  
**DEV Owner:** Integrations  
**Model description:** This table returns resource sync attempts against HRIS integrations. One row per sync attempt.
{% enddocs %}

{% docs stg_deel_hr__resources__is_slack_notification_synced %}
Flag whether a Slack notification resource was synced.
{% enddocs %}

{% docs stg_deel_hr__resources__provisioning_status %}
The status of the user provisioning associated with an HR resource.  
Can be one of `account_created`, `failed`, `pending`, `NULL`.
{% enddocs %}

{% docs stg_deel_hr__resources__is_provisioning_enabled %}
Flag whether a user provisioning was was enabled.
{% enddocs %}

{% docs stg_deel_hr__resources__message %}
The message associated with the sync attempt.
{% enddocs %}

{% docs stg_deel_hr__resources__type %}
The type of resource associated with the sync attempt.  
e.g. `gp_employee`, `employee`, `person`, `time_off`, `payslip` etc.
{% enddocs %}

{% docs stg_deel_hr__resources__time_off_ids %}
The IDs of time_off resource in array.
{% enddocs %}

{% docs stg_deel_hr__resources__employee_resource_id %}
The employee ID associated with the sync attempt.
{% enddocs %}

{% docs stg_deel_hr__resources__hourly_report_id %}
The hourly report ID associated with the sync attempt.
{% enddocs %}

{% docs stg_deel_hr__resources__reference %}
The external reference associated with the sync attempt.
{% enddocs %}

{% docs stg_deel_hr__resources__old_resource_id %}
The old resource_id as integer.
{% enddocs %}

{% docs stg_deel_hr__resources__raw_gp_external_employee_id %}
The raw external ID of the employee from the provider where GP data synced.
{% enddocs %}

{% docs stg_deel_hr__resources__gp_external_employee_id %}
The external ID of the employee from the provider where GP data synced.
Created as a surrogate key using integration_id and employee_id from the raw data.
{% enddocs %}

{% docs stg_deel_hr__resources__error_message %}
The error message for the sync attempts failed.
{% enddocs %}
