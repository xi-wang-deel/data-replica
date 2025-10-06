# int_account_users

{% docs int_account_users__account_user_id %}
Surrogate key generated from lead_id if one exists, otherwise contact_id
{% enddocs %}

{% docs int_account_users__account_id %}
account_id tied to the user's Contact on Salesforce
{% enddocs %}

{% docs int_account_users__organization_id %}
organization tied to the Contact's account on Salesforce
{% enddocs %}

{% docs int_account_users__hubspot_id %}
Hubspot ID of the user's Contact if he/she has one, otherwise from their Lead
{% enddocs %}

{% docs int_account_users__amplitude_device_id %}
Amplitude Device ID of the user's Contact if he/she has one, otherwise from their Lead. Used for connecting users to their 
touch-points from Amplitude
{% enddocs %}

{% docs int_account_users__amplitude_session_id %}
Amplitude Session ID of the user's Contact if he/she has one, otherwise from their Lead. Used for connecting users to their 
touch-points from Amplitude
{% enddocs %}

{% docs int_account_users__deel_user_id %}
Deel User ID tied to the user's Contact on Deel admin, matched on email and last organization ID
{% enddocs %}

{% docs int_account_users__deel_client_profile_id %}
Client Profile ID tied to the user's Contact on Deel admin, matched on email and last organization ID
{% enddocs %}

{% docs int_account_users__account_user_email %}
Email of the user's Contact if he/she has one, otherwise from their Lead
{% enddocs %}

{% docs int_account_users__account_user_created_at %}
The creation timestamp of the user's Contact or Lead, whichever is first
{% enddocs %}

{% docs int_account_users__account_user_session_join_key %}
Mapping of account users tied to Amplitude sessions based on session ID and device ID
{% enddocs %}

{% docs int_account_users__account_user_email_domain %}
The email domain of the email address of the accout user.
{% enddocs %}

{% docs int_account_users__has_excluded_email_domain %}
Flag indicating if user has an email domain that should be excluded from lead scoring.
{% enddocs %}

{% docs int_account_users__lead_contact_id %}
ID generated from lead_id if one exists, otherwise contact_id
{% enddocs %}

{% docs int_account_users__sdr_owner_id %}
User ID of the lead/contact's SDR Owner
{% enddocs %}

{% docs int_account_users__sdr_owner_name %}
Name of the lead/contact's SDR Owner
{% enddocs %}

{% docs int_account_users__partner_lead_source %}
Lead source of the partner that generated the lead
{% enddocs %}

{% docs int_account_users__utm_source %}
UTM source for the lead, based on the Salesforce Lead/Contact
{% enddocs %}

{% docs int_account_users__utm_medium %}
UTM medium for the lead, based on the Salesforce Lead/Contact
{% enddocs %}

{% docs int_account_users__utm_campaign %}
UTM campaign for the lead, based on the Salesforce Lead/Contact
{% enddocs %}

{% docs int_account_users__utm_content %}
UTM content for the lead, based on the Salesforce Lead/Contact
{% enddocs %}

{% docs int_account_users__utm_term %}
UTM term for the lead, based on the Salesforce Lead/Contact
{% enddocs %}

{% docs int_account_users__utm_place %}
UTM place for the lead, based on the Salesforce Lead/Contact
{% enddocs %}

{% docs int_account_users__owner_id %}
User ID of the lead/contact's Owner
{% enddocs %}

{% docs int_account_users__account_user_phone_number %}
Phone number of the user
{% enddocs %}

{% docs int_account_users__is_personal_email %}
Boolean if the email is personal
{% enddocs %}

{% docs int_account_users__account_user_status %}
Status of the user
{% enddocs %}



