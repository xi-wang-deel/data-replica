# int_profile

{% docs int_profile__is_churn %}
True/False - if its a client profile and the last payment was made more than 2 months ago then it is considered churned
{% enddocs %}

{% docs int_profile__last_paid_invoice %}
Timestamp of the last paid invoice (only consider type PAYMENT)
{% enddocs %}

{% docs int_profile__last_sf_contact_id %}
Last salesforce contract id
{% enddocs %}

{% docs int_profile__team_status %}
The status of the team belonging. Accepted values are team_member, no_team, team_owner (manager)
{% enddocs %}

{% docs int_profile__org_status %}
The status of the organization belonging. Accepted values are org_member, org_owner, no_org
{% enddocs %}

{% docs int_profile__onboarding_status %}
The onboarding status of each user profile.
{% enddocs %}

{% docs int_profile__is_opportunity_with_that_domain %}

{% enddocs %}

{% docs int_profile__is_first_profile_with_domain %}
True/False - checks if this is the first profile for this domain
{% enddocs %}

{% docs int_profile__is_self_signup %}
True/False - checks if the profile was self signed up. To be True, the check has to pass the following conditions domain_type = 'professional_domain' and team_status in ('no_team', 'team_owner') and org_status in ('no_org', 'org_owner') and is_opportunity_with_that_domain = false and is_first_profile_with_domain = true
{% enddocs %}

{% docs int_profile__is_earned_wage_access_user %}
True if Earned Wage Access is enabled for this user
{% enddocs %}

{% docs int_profile__card_user_id %}
Deel card user id
{% enddocs %}

{% docs int_profile__is_deel_card_user %}
Is the profile using a Deel card
{% enddocs %}

{% docs int_profile__got_deel_card_at %}
Timestamp of when the profile got its Deel card
{% enddocs %}

{% docs int_profile__has_active_deel_card %}
Does the profile have a Deel card and have at least one active Deel card
{% enddocs %}

{% docs int_profile__is_active_deel_card_user %}
Does the profile have a Deel card, have at least one active Deel card, and at least one card transaction is approved
{% enddocs %}

{% docs int_profile__total_advances %}
Total number of received advances for the profile
{% enddocs %}

{% docs int_profile__advance_user_type %}
Type of the advance usage. Accepted values are : no advances, repeat (when multiple advances), one-time (got advance only once)
{% enddocs %}

{% docs int_profile__preferred_withdrawal_method %}
The preferred method of withdrawal. Only for contractors
{% enddocs %}

{% docs int_profile__preferred_withdrawal_currency %}
The currency of the preferred withdrawal. Only for contractors
{% enddocs %}

{% docs int_profile__total_contractor_uploaded_files %}
Total number of uploaded files per contractor. Only for contractors
{% enddocs %}

{% docs int_profile__user_source_type %}
Source of the user. Currently the source might be : referral and firstbase
{% enddocs %}

{% docs int_profile__is_eligible_for_advance %}
True if contractor is eligible for deel advance
{% enddocs %}

{% docs int_profile__profile_current_admin_tags %} 
Array with all current tags the profile has in admin
{% enddocs %}

{% docs int_profile__engage_billing_status %}
status of the billing situation of the engage plugin for a given company
{% enddocs %}

{% docs int_profile__first_client_invoice_at %}
The first instance when the user pays or gets paid through Deel
{% enddocs %}

{% docs int_profile__last_email_login_at %}
Last login date per email
{% enddocs %}

{% docs int_profile__email_onboarded_at %}
Date when an email started to use the platform or was deemed Onboarded
{% enddocs %}

{% docs int_profile__is_demo_profile %}
A profile is considered demo if it appears in stg_deel_demo__profile. 
{% enddocs %}

{% docs int_profile__count_ic_mass_work_uploads %}
Number of csv uploads made by the client for the mass work statement upload feature for work submissions (hourly report)
{% enddocs %}

{% docs int_profile__count_ic_mass_work_uploads_with_errors %}
Number of csv uploads that returned errors after upload that is made by the client for the new mass work statement upload feature for work submissions (hourly report).
{% enddocs %}

{% docs int_profile__first_name_english_characters %}
First name with non-English characters translated to English characters
{% enddocs %}

{% docs int_profile__last_name_english_characters %}
Last name with non-English characters translated to English characters
{% enddocs %}

{% docs int_profile__is_expense_card_enabled %}
Taking the profile + status from expense cards data, this boolean indicates if an expense card is enabled for that profile
{% enddocs %}

{% docs int_profile__poc_products_list %}
A string list of tagged products assigned to the profile separated by `,`
{% enddocs %}

{% docs int_profile__last_contractor_invoice_paid_at %}
max date of last paid invoice for contractor
{% enddocs %}