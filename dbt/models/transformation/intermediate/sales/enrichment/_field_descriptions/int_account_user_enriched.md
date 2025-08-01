# int_account_user_enriched
{% docs int_account_user_enriched__first_name_enriched %}
First name from Salesforce if not null, otherwise from ZoomInfo
{% enddocs %}

{% docs int_account_user_enriched__last_name_enriched %}
Last name from Salesforce if not null, otherwise from ZoomInfo
{% enddocs %}

{% docs int_account_user_enriched__job_title_enriched %}
Job title from ZoomInfo if not null, otherwise from Deel admin
{% enddocs %}

{% docs int_account_user_enriched__department_enriched %}
Department from ZoomInfo if not null, otherwise mapped from Deel admin
{% enddocs %}

{% docs int_account_user_enriched__zoominfo_direct_phone_number %}
Phone number from Salesforce if not null, from ZoomInfo otherwise
{% enddocs %}

{% docs int_account_users__is_amplitude_enriched %}
Boolean if Amplitude is enriching the contact.
{% enddocs %}

{% docs int_account_users__is_cognism_enriched %}
Boolean if Cognism is enriching the contact.
{% enddocs %}

{% docs int_account_users__is_zoominfo_enriched %}
Boolean if Zoominfo is enriching the contact.
{% enddocs %}

{% docs int_account_users__is_org_profile_enriched %}
Boolean if Organization profiles is enriching the contact.
{% enddocs %}