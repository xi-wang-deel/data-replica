# base_organization

{% docs base_organization__organization_id %}
"Unique key"
{% enddocs %}

{% docs base_organization__account_id %}
"Vitally's unique ID for the account"
{% enddocs %}

{% docs base_organization__creator_profile_id %}
Profile ID of the creator
{% enddocs %}

{% docs base_organization__total_workforce %}
Total number of employees associated with the company
{% enddocs %}

{% docs base_organization__csm_id %}
"Vitally ID for the team member that is the account's CSM"
{% enddocs %}

{% docs base_organization__sdr_owner_id %}
Id of the currently assigned SDR to the Account
{% enddocs %}

{% docs base_organization__gs_company_id %}
"Unique GSID of the Company, this Relationship is associated with"
{% enddocs %}

{% docs base_organization__organization_payment_terms_id %}
Id of organization payment terms
{% enddocs %}

{% docs base_organization__poc_profile_id %}
"Main POC for an account, pulled from the vitally.custom.mainUserPoc field"
{% enddocs %}

{% docs base_organization__alliance_account_name %}
Name of the alliance
{% enddocs %}

{% docs base_organization__alliance_manager %}
Name of the alliance manager
{% enddocs %}

{% docs base_organization__average_ticket_sentiment %}
Average user sentiment of the Zendesk support tickets associated to this organization (client, employees, contractors) 
over the past 3 months.
{% enddocs %}

{% docs base_organization__churn_predicted_probability %}
"Prediction whether an organization is going to churn in an upcoming month, either 1 or 0 (not a probability anymore)."
{% enddocs %}

{% docs base_organization__count_entities %}
Number of entities the organization has
{% enddocs %}

{% docs base_organization__count_equities %}
Equity count
{% enddocs %}

{% docs base_organization__count_profiles_w_equity %}
Profile count with equities
{% enddocs %}

{% docs base_organization__has_equity %}
Indicates whether any worker of the organization has any equity grant
{% enddocs %}

{% docs base_organization__credit_control_email %}
""
{% enddocs %}

{% docs base_organization__cs_customer_tier %}
"Tier value captured in the sfdc.CS_Customer_Tier__c field"
{% enddocs %}

{% docs base_organization__is_deel_hr_enabled %}
"If the organization has Deel HR active or not"
{% enddocs %}

{% docs base_organization__is_global_payroll_enabled %}
"If the organization has Global Payroll active or not"
{% enddocs %}

{% docs base_organization__is_hris_gender_field_enabled %}
Whether the organization has HRIS Gender Demographic Field enabled
{% enddocs %}

{% docs base_organization__is_hris_ethnicity_field_enabled %}
Whether the organization has HRIS Ethnicity Demographic Field enabled
{% enddocs %}

{% docs base_organization__is_hris_neurodiversity_field_enabled %}
Whether the organization has HRIS Neurodiversity Demographic Field enabled
{% enddocs %}

{% docs base_organization__is_hris_pronouns_field_enabled %}
Whether the organization has HRIS Pronouns Demographic Field enabled
{% enddocs %}

{% docs base_organization__is_hris_sexual_orientation_field_enabled %}
Whether the organization has HRIS Sexual Orientation Field enabled
{% enddocs %}

{% docs base_organization__is_hris_religious_beliefs_field_enabled %}
Whether the organization has HRIS Religious Beliefs Field enabled
{% enddocs %}

{% docs base_organization__is_hris_veteran_status_field_enabled %}
Whether the organization has HRIS Veteran Status Field enabled
{% enddocs %}

{% docs base_organization__is_hris_disability_status_field_enabled %}
Whether the organization has HRIS Disability Status Field enabled
{% enddocs %}

{% docs base_organization__domain %}
""
{% enddocs %}

{% docs base_organization__sf_onboarding_manager_id %}
ID of the sf onboarding manager
{% enddocs %}

{% docs base_organization__engage_billing_status %}
"billing status for the deel engage app - new, trial, free, activate or inactive"
{% enddocs %}

{% docs base_organization__engage_apps_active_list %}
List aggregation of all 'Active' engage plugin apps for a given organization
{% enddocs %}

{% docs base_organization__first_payment_date_including_deposits %}
Date of the first payment per organization (including deposits and type PAYMENT)
{% enddocs %}

{% docs base_organization__has_api_enabled %}
True if organization has API feature enabled on Platform
{% enddocs %}

{% docs base_organization__is_churn %}
True/False – An organization is considered churned if its last payment was made more than two months ago, meaning no SaaS revenue has been generated during that period.
If this value is null, it indicates that the organization has not yet started generating SaaS revenue, resulting in an undefined churn status.
{% enddocs %}

{% docs base_organization__is_deel_engage_enabled %}
True if organization has Deel Engage enabled on Platform, as displayed in Product Activation tab in Admin
{% enddocs %}

{% docs base_organization__is_ea_review_allowed %}
"Is organization allowed to request review for employee agreement"
{% enddocs %}

{% docs base_organization__is_eor_amendments_v2_enabled %}
Are EOR amendments v2 allowed for organization or not
{% enddocs %}

{% docs base_organization__is_equity_enabled %}
True if organization has granted equity to at least one employee
{% enddocs %}

{% docs base_organization__is_tfour_release %}
Is the organization part of the tier 4 release from the growth team
{% enddocs %}

{% docs base_organization__is_trading_company %}
Flag responsible to define trading companies using Trading Firm TM tag. Trading companies had contracts canceled in September23.
{% enddocs %}

{% docs base_organization__is_daily_digest_active %}
Is the email daily digest activated for this organization
{% enddocs %}

{% docs base_organization__is_using_api %}
True if organization uses API
{% enddocs %}

{% docs base_organization__is_earned_wage_access_enabled %}
True if Earned Wage Access is enabled
{% enddocs %}

{% docs base_organization__has_product_interest %}
Did the organization admin fill in the products of interest step in the signup flow
{% enddocs %}

{% docs base_organization__has_eor_interest %}
Did the organization admin mark interest in eor during the products of interest step in the signup flow
{% enddocs %}

{% docs base_organization__has_ic_interest %}
Did the organization admin mark interest in ic during the products of interest step in the signup flow
{% enddocs %}

{% docs base_organization__has_deel_hr_interest %}
Did the organization admin mark interest in deel hr during the products of interest step in the signup flow
{% enddocs %}

{% docs base_organization__has_gp_interest %}
Did the organization admin mark interest in global payroll during the products of interest step in the signup flow
{% enddocs %}

{% docs base_organization__has_engage_interest %}
Did the organization admin mark interest in deel hr during the products of interest step in the signup flow
{% enddocs %}

{% docs base_organization__has_peo_interest %}
Did the organization admin mark interest in PEO during the products of interest step in the signup flow
{% enddocs %}

{% docs base_organization__legal_entity_city %}
City of the legal entity of the organization with the most active contracts
{% enddocs %}

{% docs base_organization__legal_entity_country_code %}
Country code of the legal entity of the organization with the most active contracts
{% enddocs %}

{% docs base_organization__legal_entity_province %}
Province of the legal entity of the organization with the most active contracts
{% enddocs %}

{% docs base_organization__main_poc_territory %}
Territory for main point of contact at organization
{% enddocs %}

{% docs base_organization__max_churn_month %}
Month that most recent churn event was recorded. This does not include the current incomplete month.
{% enddocs %}

{% docs base_organization__msa_client_first_signature_timestamp %}
Timestamp when client signed MSA for the first time. Data is taken from table EORAddons.
{% enddocs %}

{% docs base_organization__name %}
The name of the organization when registering on Deel platform"
{% enddocs %}

{% docs base_organization__netx_days_until_payment_due %}
"To indicate total days until a client payment becomes due, example having 15 days as a value, means that a client payment will be processed early and the client has 15 days to send the money to Deel."
{% enddocs %}

{% docs base_organization__netx_description %}
"Description of the payment terms, example Net 30, Net 15."
{% enddocs %}

{% docs base_organization__netx_status %}
"To indicate when a status if the payment term config is current or if it was changed."
{% enddocs %}

{% docs base_organization__netx_type %}
"To indicate the type of payment terms set, where N/A means no payment terms set."
{% enddocs %}

{% docs base_organization__poc_email %}
Email of an organization POC
{% enddocs %}

{% docs base_organization__poc_first_name %}
First name of an organization POC
{% enddocs %}

{% docs base_organization__poc_last_name %}
Last name of an organization POC
{% enddocs %}

{% docs base_organization__poc_phone_number %}
Phone number of an organization POC
{% enddocs %}

{% docs base_organization__poc_emails_list %}
List of emails of the official organization POCs.
{% enddocs %}

{% docs base_organization__poc_full_names_list %}
List of full names of the official organization POCs.
{% enddocs %}

{% docs base_organization__sf_onboarding_manager_name %}
Name of the on-boarding manager of the organization
{% enddocs %}

{% docs base_organization__sf_onboarding_status %}
Status of sf onboarding
{% enddocs %}

{% docs base_organization__sf_stage %}
Stage of sf
{% enddocs %}

{% docs base_organization__source %}
Source
{% enddocs %}

{% docs base_organization__team_manager_emails %}
Email of the team managers
{% enddocs %}

{% docs base_organization__type %}
"Type of the organization. Currently we have individual, company or null"
{% enddocs %}

{% docs base_organization__churn_predicted_at %}
"Timestamp that the predicted churn status was recorded in our database."
{% enddocs %}

{% docs base_organization__created_at %}
Timestamp of creation
{% enddocs %}

{% docs base_organization__deel_platform_plugins_last_enabled_at %}
Timestamp for when Platform Plugins was last enabled in Admin.
{% enddocs %}

{% docs base_organization__deel_engage_last_enabled_at %}
Timestamp for when Deel Engage was enabled for the Organization, as shown in Product Activation tab in Admin
{% enddocs %}

{% docs base_organization__deel_hr_access_status_changed_at %}
"When the organization most recently gained or lost access to HRIS features. Related to hrisEnabled field."
{% enddocs %}

{% docs base_organization__deel_hr_last_enabled_at %}
Timestamp for when Deel HR was enabled for the Organization, as shown in Product Activation tab in Admin
{% enddocs %}

{% docs base_organization__deel_peo_last_enabled_at %}
Timestamp for when PEO was enabled for the Organization, as shown in Product Activation tab in Admin
{% enddocs %}

{% docs base_organization__deel_shield_last_enabled_at %}
Timestamp for when Shield was enabled for the Organization, as shown in Product Activation tab in Admin
{% enddocs %}

{% docs base_organization__ea_redlining_enabled_date %}
Date when organization allowed to request redline changes for EAs
{% enddocs %}

{% docs base_organization__first_deposit_date %}
Date of the first paid deposit per organization
{% enddocs %}

{% docs base_organization__first_due_date %}
""
{% enddocs %}

{% docs base_organization__first_equity_enabled_at %}
First timestamp when the equity was enabled
{% enddocs %}

{% docs base_organization__first_payment_date %}
Date of the first paid invoice per organization (only consider type PAYMENT)
{% enddocs %}

{% docs base_organization__global_payroll_last_enabled_at %}
Timestamp for when Global Payroll was enabled for the Organization, as shown in Product Activation tab in Admin
{% enddocs %}

{% docs base_organization__last_payment_date %}
Date of the last paid invoice per organization (only consider type PAYMENT)
{% enddocs %}

{% docs base_organization__last_saas_revenue_date %}
Most recent timestamp of SaaS revenue recorded in the revenue tables.
* Notes:
  * This only includes values where revenue is attributed to a contract ID.
  * This only includes revenue streams where is_saas = true.
{% enddocs %}

{% docs base_organization__pts_target_first_payment_date %}
"Date input pulled from the vitally.custom.targetFirstPaymentDate field in Vitally"
{% enddocs %}

{% docs base_organization__insights_enabled_at %}
the timestamp at when insights are enabled; null before 2024 Feb
{% enddocs %}

{% docs base_organization__default_insights_enabled_at %}
the estimated insights enabled at when insights_enabled_at is not available before 2024 Feb; for detail logic, please refer to macro get_default_insights_enabled_at
{% enddocs %}

{% docs base_organization__netx_terms_created_at %}
Timestamp of the earliest activity associated with the worker. We check various objects for this value, including profile, contract, and invoice creation.
{% enddocs %}

{% docs base_organization__credit_score_probability %}
Prediction whether an organization will not pay the invoice in the next 3 months. Value between 0 and 1. Is visible only for deel admins.
{% enddocs %}

{% docs base_organization__usp_enabled_at %}
Timestamp for when the USP (embedded payroll) was first activated at entity level in the organization
{% enddocs %}

{% docs base_organization__is_usp_enabled %}
TRUE If the organization has at least one entity with USP (embedded payroll) enabled
{% enddocs %}

{% docs base_organization__is_deel_plugins_enabled %}
A boolean which indicates if the Deel Engage Plugins activation flow has been completed
{% enddocs %}

{% docs base_organization__is_deel_platform_plugins_enabled %}
For plugin_type = 'platform_plugins' it pulls the plugin enabled status from billing
{% enddocs %}

{% docs base_organization__organization_admin_user_ids %}
List of user IDs of all organization admin profiles.
{% enddocs %}

{% docs base_organization__has_org_requested_bgc %}
boolean for has the organization ever requested a BGC
{% enddocs %}

{% docs base_organization__org_has_bgc_account %}
boolean for does the organization have a BGC account
{% enddocs %}

{% docs base_organization__line_item_approval_policy_type %}
Shows the type of approval policy the organization has for the line item approval. Can be custom, default or null.
{% enddocs %}

{% docs base_organization__has_entities_w_gp_early_payouts_allowed %}
Shows if GP early payouts are allowed, logic is: TRUE = Payout always allowed / FALSE = Payout never allowed / NULL = Payout is allowed if no overdue invoices for org
{% enddocs %}

{% docs base_organization__has_entities_w_gp_notifications_enabled %}
Shows if GP notifications are enabled, logic is: TRUE = Payout always allowed / FALSE = Payout never allowed / NULL = Payout is allowed if no overdue invoices for org
{% enddocs %}

{% docs base_organization__has_entities_w_eor_early_payouts_allowed %}
Shows if EOR early payouts are allowed, logic is: TRUE = Payout always allowed / FALSE = Payout never allowed / NULL = Payout is allowed if no overdue invoices for org
{% enddocs %}

{% docs base_organization__has_entities_w_eor_notifications_enabled %}
Shows if EOR notifications are allowed, logic is: TRUE = Payout always allowed / FALSE = Payout never allowed / NULL = Payout is allowed if no overdue invoices for org
{% enddocs %}

{% docs base_organization__first_real_invoice_created_at %}
Creation timestamp of the first invoice which is neither `cancelled` nor `skipped`. Used to determine if the 
organization ever had an economic activity
{% enddocs %}

{% docs base_organization__is_deel_it_enabled %}
TRUE if organization has deel_it enabled or organization is hofy customer 
{% enddocs %}

{% docs base_organization__is_autopay_enabled %}
TRUE if organization has autobilling configuration with pull payment methods
{% enddocs %}

{% docs base_organization__credit_control_tags_list %}
A list of human readable tag labels.
{% enddocs %}

{% docs base_organization__first_credit_score_created_at %}
Creation timestamp of the first credit score for one of the entities of organization.
{% enddocs %}

{% docs base_organization__has_contract_creation_approval_policy %}
True if the organization has created approval policy for contract creation
{% enddocs %}

{% docs base_organization__count_cdd_entities %}
Number of org entities that have gone through the CDD process
{% enddocs %}

{% docs base_organization__count_cdd_approved_entities %}
Number of org entities that have passed the CDD process
{% enddocs %}

{% docs base_organization__has_mandatory_overdue_fee %}
Flags if an organization has a row with key = 'mandatory_overdue_fee' in the organization settings. True if it has the config, false if it doesn't
{% enddocs %}

{% docs base_organization__mandatory_overdue_fee_setting_created_at %}
Creation date of the row with key = 'mandatory_overdue_fee' in the organization settings
{% enddocs %}

{% docs base_organization__first_eor_invoice_due_date %}
Due date of the first EOR invoice for organization
{% enddocs %}

{% docs base_organization__has_ats_enabled %}
Boolean, whether the organization has ATS enabled or not
{% enddocs %}

{% docs base_organization__has_reseller_tag %}
Boolean, whether the organization has reseller tag in the admin platform.
{% enddocs %}

{% docs base_organization__has_paygroup_tag %}
Boolean, whether the organization has pay group customer tag in the admin platform.
{% enddocs %}

{% docs base_organization__enabled_integrations %}
List of enabled integrations linked to an organization.
{% enddocs %}

{% docs base_organization__first_contract_activated_at %}
Timestamp when the first contract of the organization got activated
{% enddocs %}

{% docs base_organization__first_contract_created_at %}
Timestamp when the first contract of the organization got created
{% enddocs %}

{% docs base_organization__is_workforce_planning_enabled %}
Whether the Organization currently has workforce planning enabled
{% enddocs %}

{% docs base_organization__workforce_planning_last_enabled_at %}
Timestamp when workforce planning was last enabled. Only for Orgs with WFP active
{% enddocs %}

{% docs base_organization__median_hours_to_onboard_deel_talent %}
Median time from client first draft job submission to Talent partner match
{% enddocs %}

{% docs base_organization__is_active_deel_talent_partner %}
Boolean showing whether the given or is an active talent partner in deel talent.
{% enddocs %}

{% docs base_organization__days_since_earliest_overdue_plugins_invoice_due_date %}
Number of days since the given org's first plugins pending invoice due date.
{% enddocs %}

{% docs base_organization__tag_name_list %}
List of all admin tag names
{% enddocs %}

{% docs base_organization__has_paid_all_first_invoices_ontime %}
Boolean showing if all first invoices were paid on time. First invoices are those with the earliest due date for an organization.
{% enddocs %}

{% docs base_organization__is_auto_billing_enabled %}
Boolean indicating if auto-billing is currently enabled for the organization.
{% enddocs %}

{% docs base_organization__auto_billing_first_enabled_at %}
Timestamp when auto-billing was first enabled for the organization.
{% enddocs %}

{% docs base_organization__auto_billing_last_enabled_at %}
Timestamp when auto-billing was most recently enabled for the organization.
{% enddocs %}

{% docs base_organization__autopay_first_enabled_at %}
Timestamp when autopay was first enabled for the organization.
{% enddocs %}

{% docs base_organization__autopay_last_enabled_at %}
Timestamp when autopay was most recently enabled for the organization.
{% enddocs %}

{% docs base_organization__ewa_activated_at %}
Timestamp when Earned Wage Access (currently named Anytime Pay) was first activated for the organization.
{% enddocs %}
