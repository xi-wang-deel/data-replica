# dim_shareholders

{% docs dim_shareholders_shareholder_id %}
The shareholder unique identifier
{% enddocs %}

{% docs dim_shareholders_identity_profile_id %}
Id of the identity profile
{% enddocs %}

{% docs dim_shareholders_type %}
If the shareholder is an individual or a company
{% enddocs %}

{% docs dim_shareholders_kyc_status %}
Verification status for this shareholder
{% enddocs %}

{% docs dim_shareholders_is_verified %}
Has the shareholder been verified by the fincrime team
{% enddocs %}

{% docs dim_shareholders_is_blocked %}
Has the shareholder been blocked from the platform
{% enddocs %}

{% docs dim_shareholders_profile_created_at %}
The date time the shareholder profile was created
{% enddocs %}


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
Boolean retuns true if org is an equity enabled org. This is only required for eor employees
{% enddocs %}

{% docs dim_organization__org_equity_enabled_at %}
Timestamp when the org became equity enabled. This is only required for eor employees
{% enddocs %}

{% docs dim_organization__onboarding_check_list_completed_at %}
Date the organization has completed all onboarding steps on the platform
{% enddocs %}

{% docs dim_organization__default_insights_enabled_at %}
the estimated insights enabled at when insights_enabled_at is not available before 2024 Feb; for detail logic, please refer to macro get_default_insights_enabled_at 
{% enddocs %}


# fact_poa_verifications

{% docs fact_poa_verifications__poa_verification_id %}
Id of verification
{% enddocs %}

{% docs fact_poa_verifications__profile_id %}
Link to profile table
{% enddocs %}

{% docs fact_poa_verifications__status %}
Verification status
{% enddocs %}

{% docs fact_poa_verifications__rejection_reasons %}
The list of rejection reasons
{% enddocs %}

{% docs fact_poa_verifications__rejection_comment %}
Other rejection reasons
{% enddocs %}

{% docs fact_poa_verifications__verifier_error %}
Error text returned by verifier
{% enddocs %}

{% docs fact_poa_verifications__billing_country %}
Billing country code
{% enddocs %}

{% docs fact_poa_verifications__billing_state %}
Billing state
{% enddocs %}

{% docs fact_poa_verifications__created_at %}
Time when verification record was created
{% enddocs %}

{% docs fact_poa_verifications__updated_at %}
Time when verification record was updated
{% enddocs %}

{% docs fact_poa_verifications__completed_at %}
Time when verification record was completed (status = approved, rejected)
{% enddocs %}

{% docs fact_poa_verifications__personal_info %}
Json with personal data
{% enddocs %}

{% docs fact_poa_verifications__billing_address %}
Json with billing data
{% enddocs %}

{% docs fact_poa_verifications__created_date_category %}
Column for back-office cleanliness dashboard
{% enddocs %}


# dim_organization_settings

{% docs dim_organization_settings__organization_id %}
"Reference to organization table"
{% enddocs %}

{% docs dim_organization_settings__organization_settings_id %}
"primary key"
{% enddocs %}

{% docs dim_organization_settings__key %}
"key to identify the setting"
{% enddocs %}

{% docs dim_organization_settings__value %}
"setting value"
{% enddocs %}

{% docs dim_organization_settings__created_at %}
""
{% enddocs %}

{% docs dim_organization_settings__updated_at %}
""
{% enddocs %}

{% docs dim_organization_settings___fivetran_synced %}
""
{% enddocs %}

# fact_contracts_activity

{% docs fact_contracts_activity__is_end_of_quarter_or_now %}
Flag to identify if the day of activity is the last day of the quarter or the current day
{% enddocs %}

{% docs fact_contracts_activity__is_month_last_day_or_now %}
Flag to identify if the day of activity is the last day of the month or the current day
{% enddocs %}

{% docs fact_contracts_activity__annual_salary_usd %}
Annual salary in USD
{% enddocs %}

{% docs fact_contracts_activity__eor_active_type %}
Type of eor active state
{% enddocs %}

{% docs fact_contracts_activity__eor_legal_name %}
EOR legal entity name.
{% enddocs %}

{% docs fact_contracts_activity__eor_name %}
EOR short name - used for analytical purposes.
{% enddocs %}

{% docs fact_contracts_activity__eor_termination_type %}
EOR termination type
{% enddocs %}

{% docs fact_contracts_activity__hiring_country %}
Hiring country
{% enddocs %}

{% docs fact_contracts_activity__is_background_check_eligible %}
Boolean showing whether it is background check eligible
{% enddocs %}

{% docs fact_contracts_activity__is_effective %}
Boolean showing whether the contract is after effective date
{% enddocs %}

{% docs fact_contracts_activity__is_msa %}
Boolean showing whether the contract type has msa
{% enddocs %}

{% docs fact_contracts_activity__is_new_contract %}
Boolean showing whether the contract is a new contract
{% enddocs %}

{% docs fact_contracts_activity__is_payroll_active %}
Boolean showing whether the eor contract has an active payroll
{% enddocs %}

{% docs fact_contracts_activity__job_title_group %}
Grouping of the job title family
{% enddocs %}

{% docs fact_contracts_activity__next_date %}
Next date
{% enddocs %}

{% docs fact_contracts_activity__previous_date %}
Previous date
{% enddocs %}

{% docs fact_contracts_activity__start_date %}
Start date of the employee/contractor
{% enddocs %}

# int_profile

{% docs int_profile__onboarding_status %}
The onboarding status of each user profile.
{% enddocs %}

# running_active_clients

{% docs running_active_clients %}
**Data Owner**: Kadir Senkaya, Marco Mong
**Model description**: This table returns one row per day on running 30, 14, 7 days of unique active clients.
{% enddocs %}

{% docs running_active_clients__running_30d_active_clients %}
The number of unique active clients in the last 30 days
{% enddocs %}

{% docs running_active_clients__running_14d_active_clients %}
The number of unique active clients in the last 14 days
{% enddocs %}

{% docs running_active_clients__running_7d_active_clients %}
The number of unique active clients in the last 7 days
{% enddocs %}

{% docs running_active_clients__window_start_date_30d %}
The initial date of the timeframe window used for counting active clients within the 30 days timeframe.
{% enddocs %}

{% docs running_active_clients__window_start_date_14d %}
The initial date of the timeframe window used for counting active clients within the 14 days timeframe.
{% enddocs %}

{% docs running_active_clients__window_start_date_7d %}
The initial date of the timeframe window used for counting active clients within the 7 days timeframe.
{% enddocs %}

{% docs running_active_clients__window_end_date %}
The last date of the timeframe window used for counting active clients within the 30/14/7 days timeframe.
{% enddocs %}

{% docs running_active_clients__running_30d_insights_enabled_active_clients %}
The number of unique insight enabled active clients in the last 30 days. Note that we assumed all orgs which enabled insights before 2024 Feb at their created timestamp or insights initial timestamp, whichever is later.
{% enddocs %}

{% docs running_active_clients__running_14d_insights_enabled_active_clients %}
The number of unique insight enabled active clients in the last 14 days. Note that we assumed all orgs which enabled insights before 2024 Feb at their created timestamp or insights initial timestamp, whichever is later.
{% enddocs %}

{% docs running_active_clients__running_7d_insights_enabled_active_clients %}
The number of unique insight enabled active clients in the last 7 days. Note that we assumed all orgs which enabled insights before 2024 Feb at their created timestamp or insights initial timestamp, whichever is later.
{% enddocs %}
