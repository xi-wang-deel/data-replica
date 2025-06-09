# fact_deel_it_organizations

{% docs fact_deel_it_organizations__cognism_id %}
Hofy use a third party SaaS plugin for salesforce called Cognism that enriches our customer organization data with useful metadata (headcount, industry and more). They do an entity matching on the organization and provide a unique identifier for each corporate entity. We include is here as a know good third party matching key.
{% enddocs %}

{% docs fact_deel_it_organizations__deel_organization_uuid %}
Deel Organization UUID pulled from the Deel IT platform. The field will populate if the customer already is a Deel IT customer and is synced. Syncing is managed by Deel IT Backend. Please use this with is_deel_it_ready flag when retrieving Deel IT customers as it can be the case that the customer has a Deel IT UUID but not ready.
{% enddocs %}

{% docs fact_deel_it_organizations__is_deel_it_ready %}
Deel IT ready flag status for organization migration to Deel IT.
{% enddocs %}

{% docs fact_deel_it_organizations__deel_last_updated_at %}
Deel IT last updated at timestamp. 
{% enddocs %}

{% docs fact_deel_it_organizations__default_subsidiary_id %}
Foreign key to subsidiaries that gives which of this organizations should be considered the default. Typically this denotes the HQ country of the organization.
{% enddocs %}

{% docs fact_deel_it_organizations__hofy_organization_id %}
Hofy's internal platform identifier for a customer organization. These are incrementing integers. We have an organization entry for every organization that has ever had an account, including those who do trials and then churn. One organization can have multiple subsidiaries which we refer to in our data model as billing entities.
{% enddocs %}

{% docs fact_deel_it_organizations__hofy_organization_int_id %}
Hofy no longer produces integer IDs for organizations. As Deel requires these for integration into the organizations model we generate one that is unique and repeatable.
{% enddocs %}

{% docs fact_deel_it_organizations__hofy_salesforce_account_id %}
The salesforce account ID for this organization. When a deal is closed with a new customer the accounts team will create their account in the Hofy platform, then copy paste the Hofy organization id back into salesforce. Not all salesforce accounts get an entry in this table as organizations that do not convert never get a hofy platform organization id.
{% enddocs %}

{% docs fact_deel_it_organizations__partner_organization_id %}
Foreign key on self table where a customer organization was brought to us by a partner
{% enddocs %}

{% docs fact_deel_it_organizations__referral_partner_account_id %}
Where an organization was acquired through a referral, which organization refered them
{% enddocs %}

{% docs fact_deel_it_organizations__account_executive_owner %}
Legacy hofy salesforce account owner for this organization
{% enddocs %}

{% docs fact_deel_it_organizations__account_website_domain %}
Top level domain address of the customers website
{% enddocs %}

{% docs fact_deel_it_organizations__auto_approval_enabled %}
Whether the organization requires all employee orders to be manually approved or automatically approved
{% enddocs %}

{% docs fact_deel_it_organizations__byod_activation_fee_amount %}
Activation fee charged for managing a customer purchased device on the Deel IT platform
{% enddocs %}

{% docs fact_deel_it_organizations__byod_activation_fee_currency %}
Currency for byod_activation_fee_amount
{% enddocs %}

{% docs fact_deel_it_organizations__byod_storage_fee_amount %}
Storage fee charged for managing a customer purchased device on the Deel IT platform
{% enddocs %}

{% docs fact_deel_it_organizations__byod_storage_fee_currency %}
Currency for byod_storage_fee_amount
{% enddocs %}

{% docs fact_deel_it_organizations__company_headcount_salesforce %}
The total employee headcount for this customer organization, populated by Cognism in the first instance but patched by our account execs under their discretion. We use this to categorise our customers in `company_size_segment`, and include here so we can remap to Deel customer size segments.
{% enddocs %}

{% docs fact_deel_it_organizations__company_size_segment %}
Hofys internal banding for customer size segments, included here so we can reconcile reports back to Hofys existing BI reports.
{% enddocs %}

{% docs fact_deel_it_organizations__company_size_segment_simple %}
Simplified version of company size segment into small, medium and large
{% enddocs %}

{% docs fact_deel_it_organizations__contract_signed_quarter %}
Calendar quarter in which the customer signed terms with Deel IT
{% enddocs %}

{% docs fact_deel_it_organizations__count_all_contracts %}
Count of all contracts this customers has placed with Deel IT
{% enddocs %}

{% docs fact_deel_it_organizations__count_all_users %}
Count of all Deel IT users for this organization
{% enddocs %}

{% docs fact_deel_it_organizations__count_contract_countries %}
Count of unique countries where this organization has contracts by user location
{% enddocs %}

{% docs fact_deel_it_organizations__count_contract_regions %}
Count of all unique regions where this organization has contracts by user location
{% enddocs %}

{% docs fact_deel_it_organizations__count_devices_over_platform_tier_limit %}
Count of devices on platform for the organizatoin over their license tier limit
{% enddocs %}

{% docs fact_deel_it_organizations__count_dse_completed_users %}
Number of users in this org who have completed a DSE workstation assessment
{% enddocs %}

{% docs fact_deel_it_organizations__count_equipped_users %}
Count of users in this org that we have equipped with anything
{% enddocs %}

{% docs fact_deel_it_organizations__count_laptop_equipped_users %}
Count of users in this org that we have equipped with a laptop
{% enddocs %}

{% docs fact_deel_it_organizations__count_managers %}
Count of manager role users in this org
{% enddocs %}

{% docs fact_deel_it_organizations__count_managers_logged_in %}
Count of manager role users in this org that have logged in at least once
{% enddocs %}

{% docs fact_deel_it_organizations__count_managers_logged_in_more_then_once %}
Count of manager role users in this org that have logged in more than once
{% enddocs %}

{% docs fact_deel_it_organizations__count_users_first_three_months %}
Count of users in this org three months after they onboarded
{% enddocs %}

{% docs fact_deel_it_organizations__country_penetration %}
Percentage of the countries in which this organization operates that we have send equipment to
{% enddocs %}

{% docs fact_deel_it_organizations__created_quarter %}
Calendar quarter in which the organization was created
{% enddocs %}

{% docs fact_deel_it_organizations__credit_limit_amount %}
The organizations currency credit limit
{% enddocs %}

{% docs fact_deel_it_organizations__credit_limit_currency %}
Currency for credit_limit_amount
{% enddocs %}

{% docs fact_deel_it_organizations__currency %}
Default currency for this organization
{% enddocs %}

{% docs fact_deel_it_organizations__customer_acquisition_channel_l1 %}
Legacy acquisition channel from Hofys salesforce
{% enddocs %}

{% docs fact_deel_it_organizations__customer_since %}
Date since which this organization has been a customer
{% enddocs %}

{% docs fact_deel_it_organizations__customer_starting_terms_type %}
Terms and conditions under which this customer originally signed
{% enddocs %}

{% docs fact_deel_it_organizations__customer_success_owner %}
Legacy Hofy salesforce customer success owner
{% enddocs %}

{% docs fact_deel_it_organizations__days_pursuit_to_first_order %}
Day from when we first made contact with a potential customer to them placing their first order
{% enddocs %}

{% docs fact_deel_it_organizations__days_pursuit_to_signed %}
Day from when we first made contact with a potential customer to them signing up to Hofy
{% enddocs %}

{% docs fact_deel_it_organizations__days_signed_to_first_order %}
Days between signing terms with Hofy and the customer placing their first order
{% enddocs %}

{% docs fact_deel_it_organizations__days_since_onboarded %}
Days since the customer completed onboarding till today
{% enddocs %}

{% docs fact_deel_it_organizations__deel_customer_type %}
Whether this customer is Deel, was referred by deel or came through the Deel API
{% enddocs %}

{% docs fact_deel_it_organizations__default_contract_end_option_accessories %}
What should be the default action at the end of a rental contract for accessories
{% enddocs %}

{% docs fact_deel_it_organizations__default_contract_end_option_devices %}
What should be the default action at the end of a rental contract for devices (laptops tablets and phones)
{% enddocs %}

{% docs fact_deel_it_organizations__default_contract_extend_option_accessories %}
What should be the default action when a customer extends a rental contract for accessories
{% enddocs %}

{% docs fact_deel_it_organizations__default_contract_extend_option_devices %}
What should be the default action when a customer extends a rental contract for devices (laptops tablets and phones)
{% enddocs %}

{% docs fact_deel_it_organizations__default_payment_type %}
Customers default payment type configuration
{% enddocs %}

{% docs fact_deel_it_organizations__default_subsidiary_country %}
Country in which this organizations default subsidiary is based
{% enddocs %}

{% docs fact_deel_it_organizations__default_subsidiary_country_code %}
Geographical region for where the customer is located. We take the two digit ISO country code for where the "main subsidiary" of the organization is located, as entered into salesforce by the account execs.
{% enddocs %}

{% docs fact_deel_it_organizations__default_subsidiary_name %}
Name of this organizations default subsidiary
{% enddocs %}

{% docs fact_deel_it_organizations__default_subsidiary_registered_company_number %}
A catch all field to store the local region government identifer for each organization. In the UK this would be the Companys House registration number for example, but we store IDs from different registration regimes all in the same field.
{% enddocs %}

{% docs fact_deel_it_organizations__device_acquisition_type %}
Whether this org defaults to purchase or rental
{% enddocs %}

{% docs fact_deel_it_organizations__device_has_extended_service %}
Whether this organizatoin adds extended service to all contract by default
{% enddocs %}

{% docs fact_deel_it_organizations__device_has_extended_warranty %}
Whether this organizatoin adds extended warranty to all contract by default
{% enddocs %}

{% docs fact_deel_it_organizations__device_rental_payment_schema %}
Default payment schema (upfront, monthly, annual) for new contracts
{% enddocs %}

{% docs fact_deel_it_organizations__device_rental_term %}
Default term number of months for all new rentals
{% enddocs %}

{% docs fact_deel_it_organizations__device_service_bundle_name %}
Which bundle type to use by default for all new contracts
{% enddocs %}

{% docs fact_deel_it_organizations__device_service_has_loaner %}
Whether this organization pays for the loaner service by default
{% enddocs %}

{% docs fact_deel_it_organizations__device_service_length %}
Default service length for all new contracts
{% enddocs %}

{% docs fact_deel_it_organizations__device_service_payment_schema %}
Default payment schema for all new service packages
{% enddocs %}

{% docs fact_deel_it_organizations__device_tracked_limit %}
Max number of devices this org is permitted to track on the Deel IT platform according to their SaaS tier
{% enddocs %}

{% docs fact_deel_it_organizations__device_warranty_payment_schema %}
Default payment schema for all new warranties
{% enddocs %}

{% docs fact_deel_it_organizations__devices_requiring_config %}
Whether new devices need to be configured before sending to users
{% enddocs %}

{% docs fact_deel_it_organizations__devices_with_hofy_agent_installed %}
Whether new devices should have the Deel IT agent pre installed on them
{% enddocs %}

{% docs fact_deel_it_organizations__domain %}
The web domain for the customer organization with the pre-pending `www.` removed. We capture this in salesforce at account creation and where missing patch it with the email domain of the customer's users (managment level).
{% enddocs %}

{% docs fact_deel_it_organizations__employees_on_hofy %}
Number of employees this organization has on the platform
{% enddocs %}

{% docs fact_deel_it_organizations__final_deal_target_amount_gbp %}
Total expected value the sales rep thought we'd get from this customer
{% enddocs %}

{% docs fact_deel_it_organizations__first_90_days_pct_of_target %}
How much of the target deel amount was was within the first 90 days
{% enddocs %}

{% docs fact_deel_it_organizations__first_order_quarter %}
Calendar quarter in which the organization placed its first order
{% enddocs %}

{% docs fact_deel_it_organizations__first_terms_and_conditions_name %}
New of the terms and conditions under which the organization signed
{% enddocs %}

{% docs fact_deel_it_organizations__has_device_config_requirements %}
Whether the organization required devices be configured before dispatch to users
{% enddocs %}

{% docs fact_deel_it_organizations__has_enabled_hris %}
Whether this organizatoin has enabled and HRIS integration
{% enddocs %}

{% docs fact_deel_it_organizations__has_non_manager_orders %}
Whether this organization lets people who are not managers place equipment orders
{% enddocs %}

{% docs fact_deel_it_organizations__has_salesforce_account %}
Whether the organization has a legacy Hofy salesforce account
{% enddocs %}

{% docs fact_deel_it_organizations__has_uploaded_own_assets %}
Whether the organization has uploaded its own assets to the platform
{% enddocs %}

{% docs fact_deel_it_organizations__has_used_asset_clearance %}
Whether the organization has ever used the asset clearance service
{% enddocs %}

{% docs fact_deel_it_organizations__has_used_data_erasure %}
Whether the organization has ever used the data erasure service
{% enddocs %}

{% docs fact_deel_it_organizations__has_used_rentals %}
Whether the organization has ever taken out a rental contract
{% enddocs %}

{% docs fact_deel_it_organizations__has_used_store_and_reuse %}
Whether the organization has ever used the store and reuse service
{% enddocs %}

{% docs fact_deel_it_organizations__hofy_account_owner %}
Legacy Hofy salesforce account owner
{% enddocs %}

{% docs fact_deel_it_organizations__hofy_opportunity_owner %}
Legacy Hofy salesforce opportunity owner
{% enddocs %}

{% docs fact_deel_it_organizations__hofy_sales_territory %}
Legacy Hofy salesforce sales territory
{% enddocs %}

{% docs fact_deel_it_organizations__host_agent_enabled %}
Whether this organization currently has the host agent enabled
{% enddocs %}

{% docs fact_deel_it_organizations__hris_platform %}
Which HRIS platform this org has integrated by name
{% enddocs %}

{% docs fact_deel_it_organizations__id_deprecated %}
Deprecated integer ID for hofy organizations. Used in wider deel models where an integer id is required
{% enddocs %}

{% docs fact_deel_it_organizations__id_to_md5_to_hex %}
Hash of the organization ID used to generate integer ids for orgs that were created after we stopped issuing them
{% enddocs %}

{% docs fact_deel_it_organizations__industry_l1 %}
Legacy hofy salesforce industry name
{% enddocs %}

{% docs fact_deel_it_organizations__industry_l1_source %}
Legacy hofy salesforce source name for the industry field eg linkedin
{% enddocs %}

{% docs fact_deel_it_organizations__is_currently_inactive %}
Whether the organizatoin is currently set to inactive on the platform
{% enddocs %}

{% docs fact_deel_it_organizations__is_deel %}
Whether the organization is deel itself
{% enddocs %}

{% docs fact_deel_it_organizations__is_revenue_generating %}
Whether this organization has generated any revenue that should be reported in Deel revenue reporting
{% enddocs %}

{% docs fact_deel_it_organizations__is_self_service %}
Whether the organization permits users to be self service
{% enddocs %}

{% docs fact_deel_it_organizations__is_self_sign_up %}
Whether the organization was onboarded using the legacy self service experiment
{% enddocs %}

{% docs fact_deel_it_organizations__laptop_config_fee_amount %}
Standard fee for this client when they require a laptop config
{% enddocs %}

{% docs fact_deel_it_organizations__laptop_config_fee_currency %}
Currency for laptop_config_fee_amount
{% enddocs %}

{% docs fact_deel_it_organizations__latest_terms_and_conditions_name %}
The name of the orgs current terms and conditions
{% enddocs %}

{% docs fact_deel_it_organizations__manager_only_organization %}
Whether this organization only allows managers to place equipment orders
{% enddocs %}

{% docs fact_deel_it_organizations__mdm_count %}
Count of laptops with the MDM software installed
{% enddocs %}

{% docs fact_deel_it_organizations__mdm_enabled %}
Whether or not this organiztion uses MDM
{% enddocs %}

{% docs fact_deel_it_organizations__mdm_fee_amount %}
Fee charged to this organization per MDM install
{% enddocs %}

{% docs fact_deel_it_organizations__mdm_fee_currency %}
Currency for the mdm_fee_amount
{% enddocs %}

{% docs fact_deel_it_organizations__number_of_assets %}
Number of physical assets, including but not limited to devices and laptops, currently on the system for this organization
{% enddocs %}

{% docs fact_deel_it_organizations__number_of_assets_uploaded %}
Number of physical assets uploaded to the system by this organization
{% enddocs %}

{% docs fact_deel_it_organizations__number_of_devices %}
Number of devices (including laptops) this organization has on the system
{% enddocs %}

{% docs fact_deel_it_organizations__number_of_devices_added_last_6m %}
Number of devices this org has added in the last 6 calendar months
{% enddocs %}

{% docs fact_deel_it_organizations__number_of_devices_uploaded %}
Number of devices this org has uploaded in the last 6 calendar months
{% enddocs %}

{% docs fact_deel_it_organizations__onboarding_specialist_owner %}
Legacy Hofy salesforce onboarding specialist
{% enddocs %}

{% docs fact_deel_it_organizations__org__laptop_config__tcv_first_90days_gbp %}
Laptop config TCV booked in the first 90 days on the platform
{% enddocs %}

{% docs fact_deel_it_organizations__org__mdm__tcv_first_90days_gbp %}
MDM TCV booked in the first 90 days on the platform
{% enddocs %}

{% docs fact_deel_it_organizations__org__store_and_reuse__tcv_first_90days_gbp %}
Store and reuse TCV booked in the first 90 days on the platform
{% enddocs %}

{% docs fact_deel_it_organizations__org_has_duplicate_salesforce_accounts %}
Whether the org has suspected duplicate accounts in legacy hofy salesforce
{% enddocs %}

{% docs fact_deel_it_organizations__org_tcv_all_time_gbp %}
All time TCV booked by the org in GBP
{% enddocs %}

{% docs fact_deel_it_organizations__org_tcv_all_time_usd %}
All time TCV booked by the org in USD
{% enddocs %}

{% docs fact_deel_it_organizations__org_tcv_first_30days_gbp %}
Total TCV booked in first 30 days on the platform in GBP
{% enddocs %}

{% docs fact_deel_it_organizations__org_tcv_first_56days_gbp %}
Total TCV booked in first 56 days on the platform in GBP
{% enddocs %}

{% docs fact_deel_it_organizations__org_tcv_first_56days_usd %}
Total TCV booked in first 56 days on the platform in USD
{% enddocs %}

{% docs fact_deel_it_organizations__org_tcv_first_7days_gbp %}
Total TCV booked in first 7 days on the platform in GBP
{% enddocs %}

{% docs fact_deel_it_organizations__org_tcv_first_90days_gbp %}
Total TCV booked in first 90 days on the platform in GBP
{% enddocs %}

{% docs fact_deel_it_organizations__organization_name %}
Display name of the overarching customer organization.
{% enddocs %}

{% docs fact_deel_it_organizations__organization_type %}
Organization category - can be customer or partner
{% enddocs %}

{% docs fact_deel_it_organizations__partner_organization_name %}
If the customer was brought to us by a partner, what was that partners name
{% enddocs %}

{% docs fact_deel_it_organizations__pct_employees_on_hofy %}
Given an estimate for how many employees this company has what percentage of them have user accounts on the platform
{% enddocs %}

{% docs fact_deel_it_organizations__platform_tier %}
The SaaS subscription level (Lite, Premium etc)
{% enddocs %}

{% docs fact_deel_it_organizations__pursuit_started_quarter %}
The calendar quarter in which we first made contact with this organization
{% enddocs %}

{% docs fact_deel_it_organizations__referral_partner_organization_name %}
If the customer was brought to us by a referral, what was that referrers name
{% enddocs %}

{% docs fact_deel_it_organizations__rental_cancellation_discount %}
Pre agreed discount for this customer when they want to cancel a rental
{% enddocs %}

{% docs fact_deel_it_organizations__saas_fee_amount %}
Monthly SaaS fee per user
{% enddocs %}

{% docs fact_deel_it_organizations__saas_fee_currency %}
Currency for saas_fee_amount
{% enddocs %}

{% docs fact_deel_it_organizations__salesforce_account_classification %}
Legacy hofy salesforce field for whether the account is dormant or never activated
{% enddocs %}

{% docs fact_deel_it_organizations__service_desk_enabled %}
Whether this organization has enabled the service desk feature
{% enddocs %}

{% docs fact_deel_it_organizations__status %}
Current status of the organization such as active
{% enddocs %}

{% docs fact_deel_it_organizations__tcv_gbp_per_user_equipped %}
Average TCV booked per equipped user in GBP
{% enddocs %}

{% docs fact_deel_it_organizations__user_email_domain %}
Most commonly used email domail for users of this organization
{% enddocs %}

{% docs fact_deel_it_organizations__welcome_packs_enabled %}
Whether this org sends out welcome packs to new users
{% enddocs %}

{% docs fact_deel_it_organizations__cohort_start_date %}
For this organizations birth cohort which month were they born in (placed first order)
{% enddocs %}

{% docs fact_deel_it_organizations__contract_signed_date %}
The date the customer organization signed the contract. Not the same as the first  date they incurred revenue. In Hofy data model this means the same as the day the deal was Won. Useful for cohort bucketing.
{% enddocs %}

{% docs fact_deel_it_organizations__created_at %}
Timestamp for when this organization was created in the system
{% enddocs %}

{% docs fact_deel_it_organizations__created_date %}
Date for when this organization was created in the system
{% enddocs %}

{% docs fact_deel_it_organizations__first_order_date %}
Date this organization placed its first order
{% enddocs %}

{% docs fact_deel_it_organizations__handover_date %}
Date the organization was handed over from the sales team to the customer success team
{% enddocs %}

{% docs fact_deel_it_organizations__opportunity_close_date %}
Date the original opportunity for this organization was closed in the legacy hofy salesforce
{% enddocs %}

{% docs fact_deel_it_organizations__pursuit_started_date %}
Date our sales team first made contact with the organization
{% enddocs %}

{% docs fact_deel_it_organizations__num_users_on_free_policy %}
number of users on the free seat policy
{% enddocs %}

{% docs fact_deel_it_organizations__num_users_on_paid_policy %}
number of users on the paid seat policy
{% enddocs %}