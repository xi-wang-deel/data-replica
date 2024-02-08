# stg_deel_hr__mass_edit_requests

{% docs deel_hr__mass_edit_requests__mass_edit_request_id %}
Primary Key
{% enddocs %}

{% docs deel_hr__mass_edit_requests__organization_id %}
Related fk to organization
{% enddocs %}

{% docs deel_hr__mass_edit_requests__requester_profile_id %}
Profile ID of the mass edit requester
{% enddocs %}

{% docs deel_hr__mass_edit_requests__number_of_workers %}
Number of workers edited in mass edit request
{% enddocs %}

{% docs deel_hr__mass_edit_requests__created_at %}
Creation date of mass edit request
{% enddocs %}

# stg_deel_hr__hris_profiles

{% docs deel_hr__hris_profiles__hris_profile_id %}
Primary Key
{% enddocs %}

{% docs deel_hr__hris_profiles__oid %}
OID for the hris profile
{% enddocs %}

{% docs deel_hr__hris_profiles__user_id %}
User ID for the hris profile
{% enddocs %}

{% docs deel_hr__hris_profiles__organization_id %}
Organization that the hris profile belongs to
{% enddocs %}

{% docs deel_hr__hris_profiles__slack_user_id %}
Slack user ID of the hris profile
{% enddocs %}

{% docs deel_hr__hris_profiles__address_id %}
Address ID of the hris profile
{% enddocs %}

{% docs deel_hr__hris_profiles__worker_id %}
Worker ID of the hris profile
{% enddocs %}

{% docs deel_hr__hris_profiles__country %}
Location country of the person linked to the hris profile
{% enddocs %}

{% docs deel_hr__hris_profiles__state %}
State country of the person linked to the hris profile
{% enddocs %}

{% docs deel_hr__hris_profiles__work_email %}
Work email of the person linked to the hris profile
{% enddocs %}

{% docs deel_hr__hris_profiles__first_name %}
First name of the person linked to the hris profile
{% enddocs %}

{% docs deel_hr__hris_profiles__middle_name %}
Middle name of the person linked to the hris profile
{% enddocs %}

{% docs deel_hr__hris_profiles__last_name %}
Last name of the person linked to the hris profile
{% enddocs %}

{% docs deel_hr__hris_profiles__nationality %}
Nationality of the person linked to the hris profile
{% enddocs %}

{% docs deel_hr__hris_profiles__start_date %}
Start date of the person linked to the hris profile
{% enddocs %}

{% docs deel_hr__hris_profiles__date_of_birth %}
DOB of the person linked to the hris profile
{% enddocs %}

{% docs deel_hr__hris_profiles__created_at %}
Creation timestamp of the hris profile
{% enddocs %}

{% docs deel_hr__hris_profiles__updated_at %}
Last update timestamp of the hris profile
{% enddocs %}

# stg_deel_hr__integrations

{% docs stg_deel_hr__integrations__is_enabled_notification_plugin %}
Flag whether a notification plugin was enabled.
{% enddocs %}

{% docs stg_deel_hr__integrations__category %}
The category of integration in HR integrations table.
{% enddocs %}

{% docs stg_deel_hr__integrations__is_gp_plugin_enabled %}
Flag if any GP (Global Payroll) plugin is enabled for the integration.
{% enddocs %}

{% docs stg_deel_hr__integrations__legal_entity_ids %}
The IDs of legal entitites in array, associated with the integration.
{% enddocs %}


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
