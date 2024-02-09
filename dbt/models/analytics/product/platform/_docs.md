 # fact_background_checks

{% docs fact_background_checks__applicant_id %}
"Related profile id for background check applicant"
{% enddocs %}

{% docs fact_background_checks__background_check_account_id %}
"TBD"
{% enddocs %}

{% docs fact_background_checks__background_check_id %}
"Id for each record"
{% enddocs %}

{% docs fact_background_checks__contract_id %}
"Numerical contract D from Deel platform"
{% enddocs %}

{% docs fact_background_checks__contract_oid %}
"Hashed ID for the contract, used on Deel Platform."
{% enddocs %}

{% docs fact_background_checks__invoicing_legal_entity_id %}
"id for the requesting legal entity"
{% enddocs %}

{% docs fact_background_checks__organization_id %}
"Related id to organization table"
{% enddocs %}

{% docs fact_background_checks__application_url %}
"Url to background check"
{% enddocs %}

{% docs fact_background_checks__candidate_country %}
"the candidates country"
{% enddocs %}

{% docs fact_background_checks__is_standalone %}
"boolean for whether the bgc has a contract or not"
{% enddocs %}

{% docs fact_background_checks__requested_check %}
"what type of check will be performed"
{% enddocs %}

{% docs fact_background_checks__status %}
"Current contract status. One of the following values: 

| status                            | definition                                       |
|-----------------------------------|--------------------------------------------------|
| new                               |                                                  |
| under_review                      |                                                  |
| waiting_for_employee_contract     |                                                  |
| waiting_for_client_sign           |                                                  |
| waiting_for_contractor_sign       |                                                  |
| waiting_for_eor_sign              |                                                  |
| waiting_for_employee_sign         |                                                  |
| processing_payment                |                                                  |
| awaiting_deposit_paymen           |                                                  |
| in_progress                       |                                                  |
| rejected                          |                                                  |
| waiting_for_client_payment        |                                                  |
| user_cancelled                    |                                                  |
| cancelled                         |                                                  |
| completed                         |                                                  |"
{% enddocs %}

{% docs fact_background_checks__time_since_contract_creation %}
"how long it takes from the contract creation date to the bgc creation date"
{% enddocs %}

{% docs fact_background_checks__contract_created_at %}
"timestamp for contract creation"
{% enddocs %}

{% docs fact_background_checks__created_at %}
"timestamp for bgc creation"
{% enddocs %}

{% docs fact_background_checks__updated_at %}
"timestamp for bgc last update"
{% enddocs %}


# manual_vs_product_background_checks

{% docs  manual_vs_product_background_checks__background_check_id %}
Unique identifier for background check
{% enddocs %}

{% docs  manual_vs_product_background_checks__status %}
status of the background check
{% enddocs %}

{% docs  manual_vs_product_background_checks__created_at %}
date in which the background check was created
{% enddocs %}

{% docs  manual_vs_product_background_checks__type %}
flag which indiciates whether the background check was part done manually or automatically through Deel/Certn
{% enddocs %}

## historical_users_2fa

{% docs  historical_users_2fa__historical_user_2fa_id%}
unique surrogate key
{% enddocs %}

{% docs historical_users_2fa__user_id %}
the user_id that corresponds to the user signing in
{% enddocs %}

{% docs historical_users_2fa__is_2fa_enabled %}
a flag that indiciates whether the user has 2fa enabled or not
{% enddocs %}

{% docs historical_users_2fa__is_90_day_active_user %}
a flag that indicates whether the user signed in within the last 90 days relative to the spine date
{% enddocs %}

{% docs historical_users_2fa__is_7_day_trusted_user_device %}
a flag that indicates whether the user had a trusted device within the last 7 days relative to the spine date
{% enddocs %}

{% docs historical_users_2fa__is_personal_email %}
a flag that indicates whether the email ends in a common email domain, it is flagged as a personal email
{% enddocs %}

{% docs historical_users_2fa__spine_date %}
a continuous series of dates used to ensure every date in the last 30 days 
{% enddocs %}

{% docs historical_users_2fa__is_backup_email_verified %}
boolean value that checks if the backup email was verified on that day, or any subsequent days until it was unverified
{% enddocs %}

{% docs historical_users_2fa__backup_updated_date %}
a date at which a backup email was either verified, or unverified
{% enddocs %}

# dim_notifications

{% docs dim_notifications__hris_profile_id %}
Unique identifier for the hris profile
{% enddocs %}

{% docs dim_notifications__notification_id %}
unique identifier for the record
{% enddocs %}

{% docs dim_notifications__organization_id %}
unique identifier for the records organization
{% enddocs %}

{% docs dim_notifications__profile_id %}
unique identifier for the records profile
{% enddocs %}

{% docs dim_notifications__action_text %}
What action is the user prompted to perform
{% enddocs %}

{% docs dim_notifications__code %}
Notification type code which describes the action
{% enddocs %}

{% docs dim_notifications__deel_team %}
what team is responsible of the notification
{% enddocs %}

{% docs dim_notifications__description %}
Notification description
{% enddocs %}

{% docs dim_notifications__icon %}
What icon is shown to the user
{% enddocs %}

{% docs dim_notifications__origin_code %}
where is the notification orginated
{% enddocs %}

{% docs dim_notifications__title %}
notification title shown
{% enddocs %}

{% docs dim_notifications__is_read %}
if teh user has read the notification or not
{% enddocs %}

{% docs dim_notifications__created_at %}
timestamp for record creation
{% enddocs %}

{% docs dim_notifications__seen_at %}
timestamp for record read
{% enddocs %}

{% docs dim_notifications__updated_at %}
timestamp for record last update
{% enddocs %}

 # dim_email_notification_settings

{% docs dim_email_notification_settings__email_preferences_id %}
Unique Id of the record
{% enddocs %}

{% docs dim_email_notification_settings__organization_id %}
Unique Id for the records organization
{% enddocs %}

{% docs dim_email_notification_settings__profile_id %}
Unique Id for the records profile
{% enddocs %}

{% docs dim_email_notification_settings__daily_digest_hour %}
when did the user choose to receive its emails
{% enddocs %}

{% docs dim_email_notification_settings__group_template_description %}
description of the group template
{% enddocs %}

{% docs dim_email_notification_settings__group_template_permission %}
who has permission to use the group template
{% enddocs %}

{% docs dim_email_notification_settings__group_template_title %}
title of the group template
{% enddocs %}

{% docs dim_email_notification_settings__is_group_template_hidden %}
is the group template hidden from creation
{% enddocs %}

{% docs dim_email_notification_settings__is_opt_out %}
Whether the user has opted out of this particulate email group
{% enddocs %}

{% docs dim_email_notification_settings__notification_format %}
does the user want the daily digest or not
{% enddocs %}

{% docs dim_email_notification_settings__created_at %}
timestamp for record creation
{% enddocs %}

{% docs dim_email_notification_settings__deleted_at %}
timestamp for record deletion
{% enddocs %}

{% docs dim_email_notification_settings__updated_at %}
timestamp for record last update
{% enddocs %}

