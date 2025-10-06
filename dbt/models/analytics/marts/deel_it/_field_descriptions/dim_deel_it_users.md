# dim_deel_it_users

{% docs dim_deel_it_users__user_id %}
Unique identifier for the Deel IT user. Primary key for the users table.
{% enddocs %}

{% docs dim_deel_it_users__deel_hris_profile_uuid %}
UUID linking the user to their Deel HRIS profile for integration purposes.
{% enddocs %}

{% docs dim_deel_it_users__worker_id %}
Unique worker identifier from the Deel HRIS system, linking the user to their employment record.
{% enddocs %}

{% docs dim_deel_it_users__deel_profile_uuid %}
UUID linking the user to their Deel platform profile.
{% enddocs %}

{% docs dim_deel_it_users__organization_id %}
Foreign key to the organization this user belongs to.
{% enddocs %}

{% docs dim_deel_it_users__zendesk_id %}
Zendesk support ticket ID associated with this user.
{% enddocs %}

{% docs dim_deel_it_users__budget_used %}
Amount of budget the user has consumed on equipment purchases.
{% enddocs %}

{% docs dim_deel_it_users__country_code %}
ISO country code for the user's location.
{% enddocs %}

{% docs dim_deel_it_users__country_name %}
Full country name for the user's location.
{% enddocs %}

{% docs dim_deel_it_users__dse_completed %}
Whether the user has completed their Display Screen Equipment assessment.
{% enddocs %}

{% docs dim_deel_it_users__work_email_address %}
User's primary work email address.
{% enddocs %}

{% docs dim_deel_it_users__personal_email_address %}
User's personal email address if provided.
{% enddocs %}

{% docs dim_deel_it_users__email_target %}
Primary email address used for communications with this user.
{% enddocs %}

{% docs dim_deel_it_users__hardware_allowance_amount %}
Monetary amount allocated for hardware purchases by this user.
{% enddocs %}

{% docs dim_deel_it_users__hardware_allowance_currency %}
Currency for the hardware allowance amount.
{% enddocs %}

{% docs dim_deel_it_users__hardware_policy_name %}
Name of the hardware policy applied to this user.
{% enddocs %}

{% docs dim_deel_it_users__has_been_equipped %}
Whether this user has ever been equipped with any hardware.
{% enddocs %}

{% docs dim_deel_it_users__has_been_equipped_with_laptop %}
Whether this user has ever been equipped with a laptop specifically.
{% enddocs %}

{% docs dim_deel_it_users__has_logged_on %}
Whether this user has logged into the platform at least once.
{% enddocs %}

{% docs dim_deel_it_users__has_logged_on_more_then_once %}
Whether this user has logged into the platform multiple times.
{% enddocs %}

{% docs dim_deel_it_users__is_core %}
Whether this user is considered a core user based on their role or importance.
{% enddocs %}

{% docs dim_deel_it_users__is_manager %}
Whether this user has manager-level permissions and responsibilities.
{% enddocs %}

{% docs dim_deel_it_users__is_offboarded %}
Whether this user has been offboarded from the organization.
{% enddocs %}

{% docs dim_deel_it_users__organization_name %}
Name of the organization this user belongs to.
{% enddocs %}

{% docs dim_deel_it_users__region %}
Geographic region where the user is located.
{% enddocs %}

{% docs dim_deel_it_users__state %}
State or province where the user is located.
{% enddocs %}

{% docs dim_deel_it_users__user_name %}
Full name of the user.
{% enddocs %}

{% docs dim_deel_it_users__work_email_domain %}
Domain portion of the user's work email address.
{% enddocs %}

{% docs dim_deel_it_users__created_date %}
Date when the user account was first created.
{% enddocs %}

{% docs dim_deel_it_users__employee_start_date %}
Date when the user officially started employment.
{% enddocs %}

{% docs dim_deel_it_users__first_dse_submission_date %}
Date when the user first submitted their DSE assessment.
{% enddocs %}

{% docs dim_deel_it_users__first_login_at %}
Timestamp of the user's first login to the platform.
{% enddocs %}

{% docs dim_deel_it_users__last_login_at %}
Timestamp of the user's most recent login to the platform.
{% enddocs %}

{% docs dim_deel_it_users__lastest_dse_submission_date %}
Date of the user's most recent DSE assessment submission.
{% enddocs %}

{% docs dim_deel_it_users__offboarded_at %}
Timestamp when the user was offboarded.
{% enddocs %}

{% docs dim_deel_it_users__offboarded_date %}
Date when the user was offboarded.
{% enddocs %}

{% docs dim_deel_it_users__user_first_contract_date %}
Date of the user's first contract with the organization.
{% enddocs %}

{% docs dim_deel_it_users__user_first_laptop_contract_date %}
Date of the user's first laptop contract.
{% enddocs %}

{% docs dim_deel_it_users__user_last_laptop_contract_end_date %}
End date of the user's most recent laptop contract.
{% enddocs %}

{% docs dim_deel_it_users__seat_policy_type %}
Type of seat policy applied to this user (e.g., free, paid, premium).
{% enddocs %}
