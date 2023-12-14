# base_organization.sql

{% docs base_organization__organization_id %}
"Unique key"
{% enddocs %}

{% docs base_organization__account_id %}
"Vitally's unique ID for the account"
{% enddocs %}

{% docs base_organization__creator_profile_id %}
Profile ID of the creator
{% enddocs %}

{% docs base_organization__csm_id %}
"Vitally ID for the team member that is the account's CSM"
{% enddocs %}

{% docs base_organization__gs_company_id %}
"Unique GSID of the Company, this Relationship is associated with"
{% enddocs %}

{% docs base_organization__organization_payment_terms_id %}
Id of prganization payment terms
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

{% docs base_organization__credit_control_email %}
""
{% enddocs %}

{% docs base_organization__cs_customer_tier %}
"Tier value captured in the sfdc.CS_Customer_Tier__c field"
{% enddocs %}

{% docs base_organization__deel_hr_enabled %}
"Is organization allowed to access HRIS features"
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

{% docs base_organization__first_payment_date_including_deposits %}
Date of the first payment per organization (including deposits and type PAYMENT)
{% enddocs %}

{% docs base_organization__has_api_enabled %}
True if organization has API feature enabled on Platform
{% enddocs %}

{% docs base_organization__is_churn %}
True/False - if the the last payment for this organization was made more than 2 month ago then it is considered churned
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

{% docs base_organization__is_using_api %}
True if organization uses API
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



# base_payment_transactions

{% docs base_payment_transactions__amount %}
Transaction amount, multiplied by -1
{% enddocs %}

{% docs base_payment_transactions__fixerio_rate %}
Conversion rate for transaction currency to USD (divide)
{% enddocs %}

{% docs base_payment_transactions__first_status_change_by_agent_timestamp %}
Timestamp of first status change by agent
{% enddocs %}

{% docs base_payment_transactions__status_changed_by_agent_to_completed_timestamp %}
Timestamp when status changed to completed by agent
{% enddocs %}

{% docs base_payment_transactions__status_changed_by_agent_to_in_progress_timestamp %}
Timestamp when status changed to in progress by agent
{% enddocs %}

{% docs base_payment_transactions__status_changed_by_agent_to_skipped_timestamp %}
Timestamp when status changed to skipped by agent
{% enddocs %}

{% docs base_payment_transactions__status_changed_by_agent_to_pending_timestamp %}
Timestamp when status changed to pending by agent
{% enddocs %}

{% docs base_payment_transactions__hours_to_first_status_change_by_agent %}
Number of hours from created to first status change by agent
{% enddocs %}

{% docs base_payment_transactions__is_first_status_change_duration_sla_breached %}
Whether or not the time to first status change by agent breaches SLA
{% enddocs %}

{% docs base_payment_transactions__hours_to_completed_by_agent %}
Number of hours from created to completed by agent
{% enddocs %}

{% docs base_payment_transactions__is_completed_duration_sla_breached %}
Whether or not the time to compelted by agent breaches SLA
{% enddocs %}
