# int_user

{% docs int_user__last_login_method %}
The method used for the most recent user login such as password google okta or totp. This is calculated by parsing the lastlogindata JSON object.
{% enddocs %}

{% docs int_user__user_contract_classifier %}
Classifies the user based on their active and inactive EOR and Contractor contracts. Possible values are active_eor_active_contractor active_eor_inactive_contractor inactive_eor_active_contractor or other.
{% enddocs %}

{% docs int_user__has_2fa %}
A boolean flag that is TRUE if the user has two-factor authentication 2FA enabled. This is derived from whether totp_secret is populated.
{% enddocs %}

{% docs int_user__has_mfa %}
A boolean flag that is TRUE if the user has multi-factor authentication MFA enabled via a registered mobile device.
{% enddocs %}

{% docs int_user__mfa_first_enabled_at %}
A timestamp for the first time the user enabled Mobile App MFA method.
{% enddocs %}

{% docs int_user__mfa_last_disabled_at %}
A timestamp for the last time the user disabled Mobile App MFA method.
{% enddocs %}

{% docs int_user__totp_used_and_then_disabled %}
A boolean flag that is TRUE if the user has used TOTP in the past based on the user_snapshot but it is currently disabled.
{% enddocs %}

{% docs int_user__unique_profiles_per_user %}
The total count of unique profiles for example client or contractor associated with this user ID.
{% enddocs %}

{% docs int_user__last_login_timestamp %}
Timestamp of the most recent user login regardless of the method used.
{% enddocs %}

{% docs int_user__was_seed_user_used_in_survey %}
A boolean flag that indicates if the user was part of the seed list for the 2024 navigation survey.
{% enddocs %}

{% docs int_user__was_amplitude_user_used_in_survey %}
A boolean flag that indicates if the user performed the Navigation - New event in Amplitude during the 2024 survey period.
{% enddocs %}