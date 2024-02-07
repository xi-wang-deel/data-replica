# amplitude_group_properties

{% docs amplitude_users__profile_id %}
The id associated with a user's account which can contain more than a user profile id 
associated with it. This is only used in the back-end of the app
{% enddocs %}

{% docs amplitude_users__profile_type %}
The worker type (employee, contractor, client, etc) of a specific profile under an user account
{% enddocs %}

{% docs amplitude_users__is_employee %}
If a specific worker profile is of the employee type or not.
{% enddocs %}

{% docs amplitude_users__group_properties %}
A dictionary to map status to value, based on dim_profile:
{
    team_status: team_status,
    org_status: org_status,
    country: country,
    deel_hr_enabled: deel_hr_enabled,
    num_active_contractor_contracts: num_active_contractor_contracts,
    num_active_employee_contracts: num_active_employee_contracts,
    num_active_direct_employee_contracts: num_active_direct_employee_contracts,
    num_active_hris_direct_employee_contracts: num_active_hris_direct_employee_contracts,
    num_active_client_contracts: num_active_client_contracts,
    created_at: created_at,
    organization_id: organization_id
}
{% enddocs %}

# amplitude_user_properties

{% docs amplitude_users__user_id %}
The id associated with a user's account which can contain more than a user profile id 
associated with it. This is only used in the back-end of the app
{
    user_id
}
{% enddocs %}

{% docs amplitude_users__user_properties %}
A dictionary to map status to value, based on dim_user:
{
    hashed_email: hashed_email
    hashed_phone_number: hashed_phone_number,
    deel_user_id: user_id
}
{% enddocs %}

# new_amplitude_group_properties

{% docs new_amplitude_users__profile_uuid %}
Front-end id used in the app for user profiles, that uniquely corresponds to a profile_id 
which is used in the back-end
{% enddocs %}

{% docs new_amplitude_users__profile_type %}
The worker type (employee, contractor, client, etc) of a specific profile under an user account
{% enddocs %}

{% docs new_amplitude_users__is_employee %}
If a specific worker profile is of the employee type or not.
{% enddocs %}

{% docs new_amplitude_users__group_properties %}
A dictionary to map status to value, based on dim_profile, dim_organization and fact_contracts data:
{
    team_status: team_status,
    org_status: org_status,
    country: country,
    deel_hr_enabled: is_deel_hr_enabled,
    org_role_latest: org_role_latest,
    team_role_latest: team_role_latest,
    job_title: job_title,
    onboarding_status: onboarding_status,
    num_active_contractor_contracts: num_active_contractor_contracts,
    num_active_employee_contracts: num_active_employee_contracts,
    num_active_direct_employee_contracts: num_active_direct_employee_contracts,
    num_active_hris_direct_employee_contracts: num_active_hris_direct_employee_contracts,
    num_active_client_contracts: num_active_client_contracts,
    created_at: created_at,
    organization_id: organization_id,
    deel_profile_id: profile_id,
    is_organization_churned: is_churn,
    global_payroll_enabled: is_global_payroll_enabled,
    is_deel_card_user: is_deel_card_user
}
{% enddocs %}

# new_amplitude_user_properties

{% docs new_amplitude_users__user_uuid %}
Front-end id used in the app for user accounts, that uniquely corresponds to a user_id 
which is used in the back-end
{% enddocs %}

{% docs new_amplitude_users__user_properties %}
A dictionary to map status to value, based on dim_user:
{
    hashed_email: hashed_email
}
{% enddocs %}