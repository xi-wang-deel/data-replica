# stg_roots_engage_ninja__ooo_type

{% docs roots_engage_ninja__ooo_type_engage_ninja_ooo_type_id %}
Primary key for each record
{% enddocs %}

{% docs roots_engage_ninja__ooo_type_company_id %}
Related id to Roots company table
{% enddocs %}

{% docs roots_engage_ninja__ooo_type_hris_id %}
Related id / email for Roots hris system
{% enddocs %}

{% docs roots_engage_ninja__ooo_type_name %}
Name of the OOO type
{% enddocs %}

{% docs roots_engage_ninja__ooo_type_hris_units %}
Number of HRIS units per type
{% enddocs %}

{% docs roots_engage_ninja__ooo_type_is_active %}
Boolean for if OOO type is active
{% enddocs %}

{% docs roots_engage_ninja__ooo_type_is_archived %}
Boolean for if OOO type is archived
{% enddocs %}

{% docs roots_engage_ninja__ooo_type_is_public_holiday %}
Boolean for if OOO type is a public holiday type
{% enddocs %}

{% docs roots_engage_ninja__ooo_type_is_pto %}
Boolean for if OOO type is PTO
{% enddocs %}

{% docs roots_engage_ninja__ooo_type_created_at %}
Timestamp for record creation
{% enddocs %}


# stg_roots_engage_ninja__profile

{% docs roots_engage_ninja__profile_engage_ninja_profile_id %}
Primary key for each record
{% enddocs %}

{% docs roots_engage_ninja__profile_user_id %}
Related id to user table
{% enddocs %}

{% docs roots_engage_ninja__profile_roots_user_id %}
Related Roots user table
{% enddocs %}

{% docs roots_engage_ninja__profile_slack_user_id %}
User's Slack id
{% enddocs %}

{% docs roots_engage_ninja__profile_company_id %}
Related id to company table
{% enddocs %}

{% docs roots_engage_ninja__profile_location_id %}
Related id to location table
{% enddocs %}

{% docs roots_engage_ninja__profile_custom_working_schedule_id %}
Related id to working schedule table
{% enddocs %}

{% docs roots_engage_ninja__profile_employment_status_id %}
Related id to employment status table
{% enddocs %}

{% docs roots_engage_ninja__profile_department_id %}
Related id to department table
{% enddocs %}

{% docs roots_engage_ninja__profile_reports_to_id %}
Related id to profile table
{% enddocs %}

{% docs roots_engage_ninja__profile_first_name %}
User first name
{% enddocs %}

{% docs roots_engage_ninja__profile_last_name %}
User last name
{% enddocs %}

{% docs roots_engage_ninja__profile_personal_email %}
User personal email
{% enddocs %}

{% docs roots_engage_ninja__profile_hris_id %}
Blend of work emails and id's
{% enddocs %}

{% docs roots_engage_ninja__profile_local_timezone %}
Local timezone of user
{% enddocs %}

{% docs roots_engage_ninja__profile_job_title %}
Job title
{% enddocs %}

{% docs roots_engage_ninja__profile_country %}
Residence country
{% enddocs %}

{% docs roots_engage_ninja__profile_is_authorized %}
Boolean for authorization
{% enddocs %}

{% docs roots_engage_ninja__profile_deactivated_on_date %}
Deactivated date for profile
{% enddocs %}

{% docs roots_engage_ninja__profile_start_date %}
Start date for profile
{% enddocs %}

{% docs roots_engage_ninja__profile_joined_on_date %}
Joined date 
{% enddocs %}

{% docs roots_engage_ninja__profile_engage_profile_created_at %}
Timestamp for record creation
{% enddocs %}


# stg_roots_engage_ninja__pto_day

{% docs roots_engage_ninja__pto_day_engage_ninja_pto_day_id %}
Primary key for each record
{% enddocs %}

{% docs roots_engage_ninja__pto_day_engage_ninja_pto_request_id %}
Related id to PTO Request table
{% enddocs %}

{% docs roots_engage_ninja__pto_day_local_timezone %}
Local timezone of PTO request
{% enddocs %}

{% docs roots_engage_ninja__pto_day_hours %}
Number of hours for each day
{% enddocs %}

{% docs roots_engage_ninja__pto_day_adjusted_hours %}
Adjusted hourly value
{% enddocs %}

{% docs roots_engage_ninja__pto_day_pto_date %}
Date of PTO
{% enddocs %}

{% docs roots_engage_ninja__pto_day_personal_start_time_at %}
PTO start time
{% enddocs %}

{% docs roots_engage_ninja__pto_day_personal_end_time_at %}
PTO end time
{% enddocs %}

{% docs roots_engage_ninja__pto_day_created_at %}
Timestamp for record creation
{% enddocs %}



# stg_roots_engage_ninja__pto_request

{% docs roots_engage_ninja__pto_request_engage_ninja_pto_request_id %}
Primary key for each record
{% enddocs %}

{% docs roots_engage_ninja__pto_request_original_approver_id %}
Related id to user table
{% enddocs %}

{% docs roots_engage_ninja__pto_request_approver_id %}
Related id to user table
{% enddocs %}

{% docs roots_engage_ninja__pto_request_profile_id %}
Related id to profile table 
{% enddocs %}

{% docs roots_engage_ninja__pto_request_ooo_type_id %}
Related id to OOO type table
{% enddocs %}

{% docs roots_engage_ninja__pto_request_status %}
Status of PTO request
{% enddocs %}

{% docs roots_engage_ninja__pto_request_is_modified %}
Boolean for whether request has been modified
{% enddocs %}

{% docs roots_engage_ninja__pto_request_is_retroactive %}
Boolean for whether request is for retroactive PTO
{% enddocs %}

{% docs roots_engage_ninja__pto_request_is_muted %}
Boolean for whether request has been muted
{% enddocs %}

{% docs roots_engage_ninja__pto_request_returned_early_on_date %}
Date for when requester returned early
{% enddocs %}

{% docs roots_engage_ninja__pto_request_start_date %}
Start date of request
{% enddocs %}

{% docs roots_engage_ninja__pto_request_end_date %}
End date of request
{% enddocs %}

{% docs roots_engage_ninja__pto_request_modified_at %}
Timestamp for last time record was modified
{% enddocs %}

{% docs roots_engage_ninja__pto_request_end_time %}
Timestamp for when PTO ends
{% enddocs %}

{% docs roots_engage_ninja__pto_request_start_time %}
Timestamp for when PTO starts
{% enddocs %}

{% docs roots_engage_ninja__pto_request_status_updated_at %}
Timestamp for last time record was updated
{% enddocs %}

{% docs roots_engage_ninja__pto_request_created_at %}
Timestamp for record creation
{% enddocs %}





## stg_roots_engage_ninja__user

{% docs roots_engage_ninja_users__email %}
Email for engage user.
{% enddocs %}
