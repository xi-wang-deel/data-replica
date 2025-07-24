# dim_organization

{% docs dim_organization__max_discount_ic_end_at %}
The latest discount end date per organization if the organization has an IC pricing discount applied to one of its contracts
{% enddocs %}

{% docs dim_organization__mrr %}
Revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month
{% enddocs %}

{% docs dim_organization__mrr_eor %}
Revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month. Only for EOR contracts.
{% enddocs %}

{% docs dim_organization__mrr_other %}
Revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month. Only for non-fixed, milestone, payg, shield and EOR contracts. 
{% enddocs %}

{% docs dim_organization__mrr_shield %}
Revenue mapped to revenue streams where is_mrr is true, and recorded in the last completed month. Only for shielded contracts or shield revenue stream.
{% enddocs %}


{% docs dim_organization__last_month_revenue %}
Revenue recorded in the last completed month, including all streams
{% enddocs %}

{% docs dim_organization__last_month_revenue_gp %}
Revenue recorded in the last completed month, including only Global Payroll revenue category
{% enddocs %}

{% docs dim_organization__last_month_revenue_peo %}
Revenue recorded in the last completed month, including only PEO revenue category
{% enddocs %}

{% docs dim_organization__last_month_revenue_non_saas %}
Revenue mapped to revenue streams where is_saas is false, and recorded in the last completed month
{% enddocs %}

{% docs dim_organization__last_month_revenue_saas %}
Revenue mapped to revenue streams where is_saas is true, and recorded in the last completed month
{% enddocs %}

{% docs dim_organization__latest_revenue_saas_change %}
Percent (%) change in realized SaaS revenue during the last two completed months. This compares the sum in both months to see how large of a change the organization exhibited.
{% enddocs %}

{% docs dim_organization__latest_revenue_change %}
Percent (%) change in realized revenue (all streams) during the last two completed months. This compares the sum in both months to see how large of a change the organization exhibited.
{% enddocs %}


{% docs dim_organization__total_arr %}
Annual recurring revenue, a projects of revenue where is_arr is true. We utilize the last completed month and multiply the value by 12.
{% enddocs %}

{% docs dim_organization__total_workforce %}
Total number of employees associated with the company
{% enddocs %}

{% docs dim_organization__is_trading_company %}
Flag responsible to define trading companies using Trading Firm TM tag. Trading companies had contracts canceled in September23.
{% enddocs %}

{% docs dim_organization__is_hris_gender_field_enabled %}
Whether the organization has HRIS Gender Demographic Field enabled
{% enddocs %}

{% docs dim_organization__is_hris_ethnicity_field_enabled %}
Whether the organization has HRIS Ethnicity Demographic Field enabled
{% enddocs %}

{% docs dim_organization__is_hris_neurodiversity_field_enabled %}
Whether the organization has HRIS Neurodiversity Demographic Field enabled
{% enddocs %}

{% docs dim_organization__is_hris_pronouns_field_enabled %}
Whether the organization has HRIS Pronouns Demographic Field enabled
{% enddocs %}

{% docs dim_organization__is_hris_sexual_orientation_field_enabled %}
Whether the organization has HRIS Sexual Orientation Demographic Field enabled
{% enddocs %}

{% docs dim_organization__is_hris_religious_beliefs_field_enabled %}
Whether the organization has HRIS Religious Beliefs Demographic Field enabled
{% enddocs %}

{% docs dim_organization__is_hris_veteran_status_field_enabled %}
Whether the organization has HRIS Veteran Status Demographic Field enabled
{% enddocs %}

{% docs dim_organization__is_hris_disability_status_field_enabled %}
Whether the organization has HRIS Disability Status Demographic Field enabled
{% enddocs %}

{% docs dim_organization__is_daily_digest_active %}
Is the email daily digest activated for this organization
{% enddocs %}

{% docs dim_organization__total_arr_non_saas %}
Annual recurring revenue where the revenue stream has is_saas as false
{% enddocs %}

{% docs dim_organization__total_arr_saas %}
Annual recurring revenue where the revenue stream has is_saas as true
{% enddocs %}

{% docs dim_organization__total_revenue %}
Total revenue over an organization's existence. Includes all revenues streams
{% enddocs %}

{% docs dim_organization__total_revenue_contractor %}
Total revenue for Contractor Fees revenue category, collected through organization's existence
{% enddocs %}

{% docs dim_organization__total_revenue_eor %}
Total revenue for EOR revenue category, collected through organization's existence
{% enddocs %}

{% docs dim_organization__total_revenue_other %}
Total revenue for revenue category outside of EOR, Shield, and Contractor Fees, collected through organization's existence
{% enddocs %}

{% docs dim_organization__total_revenue_saas %}
Total revenue for revenue steams where is_saas is true, collected through organization's existence
{% enddocs %}

{% docs dim_organization__total_revenue_shield %}
Total revenue for Shield revenue category, collected through organization's existence
{% enddocs %}

{% docs dim_organization__total_revenue_gp %}
Total revenue for Global payroll revenue category, collected through organization's existence
{% enddocs %}

{% docs dim_organization__total_revenue_peo %}
Total revenue for PEO revenue category, collected through organization's existence
{% enddocs %}

{% docs dim_organization__count_total_contracts_active %}
Total number of active contracts
{% enddocs %}

{% docs dim_organization__count_eor_contracts_active %}
Total number of active contracts, only for EOR contracts
{% enddocs %}

{% docs dim_organization__count_milestone_contracts_active %}
Total number of active contracts, only for milestone contracts
{% enddocs %}

{% docs dim_organization__count_fixed_contracts_active %}
Total number of active contracts, only for ongoing_time_based contracts
{% enddocs %}

{% docs dim_organization__count_payg_contracts_active %}
Total number of active contracts, only for pay_as_you_go_time_based and payg_tasks contracts
{% enddocs %}

{% docs dim_organization__count_shielded_contracts_active %}
Total number of active contracts, only for shielded contracts
{% enddocs %}

{% docs dim_organization__count_gp_contracts_active %}
Total number of active contracts, only for Global Payroll contracts
{% enddocs %}

{% docs dim_organization__count_peo_contracts_active %}
Total number of active contracts, only for PEO contracts
{% enddocs %}

{% docs dim_organization__count_total_contracts_active_w_premium %}
Total number of active contracts, only for premium contracts
{% enddocs %}

{% docs dim_organization__count_hris_contracts_active %}
Total number of active contracts, only for HRIS contracts
{% enddocs %}

{% docs dim_organization__count_hourly_eor_contracts_active %}
Total number of active hourly EOR contracts
{% enddocs %}

{% docs dim_organization__count_usp_contracts_active %}
Total number of active contracts, only for USP embedded contracts
{% enddocs %}

{% docs dim_organization__count_countries_five_eor %}
Number of employment countries with 5 or more EOR contracts active.
{% enddocs %}

{% docs dim_organization__count_countries_three_eor %}
Number of employment countries with 3 or more EOR contracts active.
{% enddocs %}

{% docs dim_organization__account_owner %}
Name of the account's owner at Deel
{% enddocs %}

{% docs dim_organization__account_owner_email %}
Email of the accounts owner at Deel
{% enddocs %}

{% docs dim_organization__sf_onboarding_manager_name %}
Name of the on-boarding manager of the organization
{% enddocs %}

{% docs dim_organization__csm %}
Name of the CSM agent/team responsible for the account
{% enddocs %}

{% docs dim_organization__csm_email %}
NEmail of the CSM agent/team
{% enddocs %}

{% docs dim_organization__alliance_account_name %}
Name of the connected alliance account, if one exists
{% enddocs %}

{% docs dim_organization__alliance_manager %}
Name of the alliance account's manager, if one exists
{% enddocs %}

{% docs dim_organization__is_org_equity_enabled %}
Boolean retuns true if org is an eor equity service enabled org. This is only required for eor employees
{% enddocs %}

{% docs dim_organization__is_org_enabled_as_deel_grant %}
Returns true if the org is enabled for deel grant for eor equity service
{% enddocs %}

{% docs dim_organization__is_org_enabled_as_direct_grant %}
Returns true if the org is enabled for direct grant for eor equity service
{% enddocs %}

{% docs dim_organization__org_equity_enabled_at %}
Timestamp when the org became eor equity service enabled. This is only required for eor employees
{% enddocs %}

{% docs dim_organization__onboarding_check_list_completed_at %}
Date the organization has completed all onboarding steps on the platform
{% enddocs %}

{% docs deel_public_organization__count_gp_entities_milestone_due_today %}
Number of active GP entities with a payroll or payment milestones due today. An active GP entity means the entity has at least one payroll settings (pay group) active 
{% enddocs %}

{% docs deel_public_organization__count_gp_entities_milestone_overdue %}
Number of GP entities with a payroll or payment milestones overdue An active GP entity means the entity has at least one payroll settings (pay group) active
{% enddocs %}

{% docs deel_public_organization__count_gp_entities_submission_milestone_overdue %}
Number of GP entities with a submission milestones overdue. An active GP entity means the entity has at least one payroll settings (pay group) active
{% enddocs %}

{% docs deel_public_organization__count_gp_entities_approval_milestone_overdue %}
Number of GP entities with a approval milestones overdue. An active GP entity means the entity has at least one payroll settings (pay group) active
{% enddocs %}

{% docs deel_public_organization__count_gp_entities_payment_receipt_milestone_overdue %}
Number of GP entities with a payment receipt milestones overdue. An active GP entity means the entity has at least one payroll settings (pay group) active
{% enddocs %}

{% docs dim_organization__active_gp_country_codes_list %}
A list of active GP entities country codes.
{% enddocs %}

{% docs dim_organization__count_profiles_eligible_for_equity %}
Number of hris profiles that are equity eligible.
Profiles are not eligible if any of the below is met:
- only has active shield contract
- has active eor contract but the hris profile is not enabled for eor equity service
{% enddocs %}

{% docs dim_organization__count_hris_not_lw_contracts_active %}
Total number of active contracts, only for HRIS workers whose app experience is not lightweight
{% enddocs %}

{% docs dim_organization__has_active_order_form %}
Organization has an active order form today (current_date is between the start and end date one of the org's order form)
{% enddocs %}

{% docs dim_organization__has_active_or_signed_order_form %}
Organization either has an active order form today, or the order form is already signed and the start date is in the future
{% enddocs %}

{% docs dim_organization__first_order_form_signed_date %}
Earliest date that an order form was signed
{% enddocs %}

{% docs dim_organization__last_order_form_signed_date %}
Last date that an order form was signed
{% enddocs %}

{% docs dim_organization__first_order_form_start_date %}
First start date across all order forms in the org
{% enddocs %}

{% docs dim_organization__last_order_form_end_date %}
Last end date across all order forms in the org
{% enddocs %}