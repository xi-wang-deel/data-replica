# braze_users_organizations

{% docs braze_users_organizations__user_profile_organization_key %}
Surrogate key of user ID, profile ID, organization, unique for each row being sent to Braze
{% enddocs %}

{% docs braze_users_organizations__account_owner_name %}
Account owner of organization in salesforce
{% enddocs %}

{% docs braze_users_organizations__account_owner_email_alias %}
Email alias of account owner of organization in salesforce
{% enddocs %}

{% docs braze_users_organizations__dhr_setup_date %}
Date of Deel HR setup. Setup is defined as the moment an organization moves all workers to Deel HR
{% enddocs %}

{% docs braze_users_organizations__dhr_aha_date %}
Date of organization's aha moment.
Aha moment is defined as the moment an organization approves a time-off request for the first time
{% enddocs %}

{% docs braze_users_organizations__dhr_habit_date %}
Date at which an organization is considered to be habitually using Deel HR. 
Organizations are considered to be habitual users once they have completed 5 Deel HR actions
{% enddocs %}

{% docs braze_users_organizations__property_changed %}
True if the property has been changed since the last sync, and should be updated in the braze_users table
{% enddocs %}

{% docs braze_users_organizations__role %}
The user's role in the organization, e.g. ORGANIZATION_ADMIN
{% enddocs %}

{% docs braze_users_organizations__is_eligible_for_deel_advance %}
True if the profile is eligible for Deel advance
{% enddocs %}

{% docs braze_users_organizations__active_eor_country_list %}
List of countries where the organization has at least one active EOR contract 
{% enddocs %}

{% docs braze_users_organizations__active_ic_country_list %}
List of countries where the organization has at least one active IC contract 
{% enddocs %}

{% docs braze_users_organizations__active_gp_country_list %}
List of countries where the organization has at least one active GP contract 
{% enddocs %}

{% docs braze_users_organizations__active_immigration_country_list %}
List of countries where the organization has at least one active immigration contract 
{% enddocs %}

{% docs braze_users_organizations__has_active_immigration %}
True if the organization has at least one active immigration contract 
{% enddocs %}

{% docs braze_users_organizations__max_num_eors_by_country %}
What's the highest number of EORs the organizations has in the same country
{% enddocs %}

{% docs braze_users_organizations__has_had_timeoff_request %}
True if the organization has had a time-off request
{% enddocs %}

{% docs braze_users_organizations__has_used_workflows %}
True if the organization has used the workflows feature
{% enddocs %}

{% docs braze_users_organizations__is_deel_engage_enabled %}
True if organization has Deel Engage enabled on Platform, as displayed in Product Activation tab in Admin
{% enddocs %}

{% docs braze_users_organizations__has_ic_invoice_outstanding_5d_plus %}
True if the highest number of days between the due date and current date, pulled from the oldest outstanding invoice, is greater than or equal to 5
{% enddocs %}

{% docs braze_users_organizations__has_gp_invoice_outstanding_3d_plus %}
True if the highest number of days between the due date and current date, pulled from the oldest outstanding invoice, is greater than or equal to 3
{% enddocs %}

{% docs braze_users_organizations__has_gp_invoice_pending_2d_plus %}
True if the highest number of days between the issued and current date, pulled from the oldest pending invoice is greater than or equal to 2
{% enddocs %}

{% docs braze_users_organizations__has_ic_invoice_pending_2d_plus %}
True if the highest number of days between the issued and current date, pulled from the oldest pending invoice is greater than or equal to 2
{% enddocs %}

{% docs braze_users_organizations__has_peo_invoice_outstanding_3d_plus %}
True if the highest number of days between the due date and current date, pulled from the oldest outstanding invoice, is greater than or equal to 3
{% enddocs %}

{% docs braze_users_organizations__has_usp_invoice_outstanding_3d_plus %}
True if the highest number of days between the due date and current date, pulled from the oldest outstanding invoice, is greater than or equal to 3
{% enddocs %}

{% docs braze_users_organizations__legal_entity_country_list %}
Aggregated list of codes of the countries in which an org has legal entities in
{% enddocs %}

{% docs braze_users_organizations__healthcare_benefit_available_country_list %}
Flag indicating if any of the org's active contracts have a healthcare benefit available.
{% enddocs %}

{% docs braze_users_organizations__life_insurance_benefit_available_country_list %}
Flag indicating if any of the org's active contracts have a life insurance benefit available.
{% enddocs %}

{% docs braze_users_organizations__pension_benefit_available_country_list %}
Flag indicating if any of the org's active contracts have a pension benefit available.
{% enddocs %}

{% docs braze_users_organizations__meal_voucher_benefit_available_country_list %}
Flag indicating if any of the org's active contracts have a meal voucher benefit available.
{% enddocs %}

{% docs braze_users_organizations__fertility_benefit_available_country_list %}
Flag indicating if any of the org's active contracts have a fertility benefit available.
{% enddocs %}

{% docs braze_users_organizations__mental_health_benefit_available_country_list %}
Flag indicating if any of the org's active contracts have a mental health benefit available.
{% enddocs %}

{% docs braze_users_organizations__healthcare_benefit_mandatory_country_list %}
Flag indicating if a healthcare benefit is mandatory for any of the org's active contracts.
{% enddocs %}

{% docs braze_users_organizations__life_insurance_benefit_mandatory_country_list %}
Flag indicating if a life insurance benefit is mandatory for any of the org's active contracts.
{% enddocs %}

{% docs braze_users_organizations__pension_benefit_mandatory_country_list %}
Flag indicating if a pension benefit is mandatory for any of the org's active contracts.
{% enddocs %}

{% docs braze_users_organizations__meal_voucher_benefit_mandatory_country_list %}
Flag indicating if a meal voucher benefit is mandatory for any of the org's active contracts.
{% enddocs %}

{% docs braze_users_organizations__fertility_benefit_mandatory_country_list %}
Flag indicating if a fertility benefit is mandatory for any of the org's active contracts.
{% enddocs %}

{% docs braze_users_organizations__mental_health_benefit_mandatory_country_list %}
Flag indicating if a mental health benefit is mandatory for any of the org's active contracts.
{% enddocs %}

{% docs braze_users_organizations__top_recommended_product %}
The highest recommended product for an organization, as determined by the product recommendation engine
{% enddocs %}

{% docs braze_users_organizations__top_2_highest_recommended_products %}
A comma-separated list containing the top two recommended products for an organization, as determined by the product recommendation engine
{% enddocs %}

{% docs braze_users_organizations__top_3_highest_recommended_products %}
A comma-separated list containing the top three recommended products for an organization, as determined by the product recommendation engine
{% enddocs %}

