# base_invoices

{% docs base_invoices__team_id %}
References public.teams.id.
When the invoice's team id is null, uses the team id from the root invoice.
{% enddocs %}

{% docs base_invoices__contract_team_id %}
References public.teams.id.
The team id attached to the contract that is attached to the invoice
{% enddocs %}

{% docs base_invoices__organization_id %}
References public.organization.id.
When invoice's org is null, uses the root invoice org or the invoice team org or the root invoice team org.
{% enddocs %}

{% docs base_invoices__sender_legal_entity_id %}
Legal entity id of invoice sender, public.legalentities.id.
When the invoice's sender legal entity id is null, uses the legal entity id of the EOR contract attached to the invoice.
{% enddocs %}

{% docs base_invoices__transformed_contract_oid %}
Transformed contract oid from Deel fees
{% enddocs %}

{% docs base_invoices__outstanding_balance_payment_id %}
Outstanding balance payment id from Deel fees
{% enddocs %}

{% docs base_invoices__transformed_contractor_profile_id %}
Contract internal contractor profile id or invoice contractor profile id.
{% enddocs %}

{% docs base_invoices__transformed_client_profile_id %}
Contract internal client profile id or invoice (client) profile id
{% enddocs %}

{% docs base_invoices__saas_fees_contract_id %}
The correct contract ID for SaaS fees, as they still set to be -207 and -208 originally.
{% enddocs %}

{% docs base_invoices__admin_dash_link %}
Admin dashboard url link to invoice
{% enddocs %}

{% docs base_invoices__gp_one_off_invoice_reason %}
The reason for when/if the invoice is a GP one-off invoice
{% enddocs %}

{% docs base_invoices__po_number %}
Invoice Purchase Order (PO) number.
When null we use the PR number attached to the contract custom fields.
{% enddocs %}

{% docs base_invoices__admin_invoice_cycle_type %}
Type of Invoice Cycle as shows up on Contract Details - Payment Cycles modal in admin: one_off, internal_data, cycle
{% enddocs %}

{% docs base_invoices__refunded_invoice_admin_dash_link %}
Admin dashboard url link to the invoice that this invoice is a credit note/refund for
{% enddocs %}

{% docs base_invoices__refunded_invoice_type %}
Type for the invoice that this invoice is a credit note/refund for
{% enddocs %}

{% docs base_invoices__invoice_pdf_document_label %}
The document label id that is displayed on the invoice PDF, in the format "INV-XXXX-XXXXXX"
{% enddocs %}

{% docs base_invoices__invoice_contract_type %}
Contract type attached to invoice, based on contract "contract type" data
{% enddocs %}

{% docs base_invoices__internal_invoice_contract_type %}
Contract type attached to invoice, based on "contract type" of internal data
{% enddocs %}

{% docs base_invoices__final_invoice_contract_type %}
Logic based on criteria for invoice_contract_type and internal_invoice_contract_type
{% enddocs %}

{% docs base_invoices__business_unit %}
Logic based on invoice type and final_invoice_contract_type to derive product business unit
{% enddocs %}

{% docs base_invoices__netx_description %}
Most recent active organization payment terms description, example Net 30, Net 15.
{% enddocs %}

{% docs base_invoices__netx_type %}
Most recent active organization payment terms type
{% enddocs %}

{% docs base_invoices__initial_receivable_status %}
First iteration of a receivable status, used in calculating receivable_status
{% enddocs %}

{% docs base_invoices__receivable_status %}
So-called receivable status, based on contract type attached to invoice and initial_receivable_status

Real invoice status (pending / processing / overdue) that matches what client sees in the platform
{% enddocs %}

{% docs base_invoices__saas_fees_contract_type %}
Contract type associated with SaaS fees, attached to the invoice
{% enddocs %}

{% docs base_invoices__fx_rate %}
FX rate used for invoice amount
{% enddocs %}

{% docs base_invoices__fx_rate_payment %}
FX rate used for invoice payment amount
{% enddocs %}

{% docs base_invoices__amount_usd %}
Invoice amount in USD
{% enddocs %}

{% docs base_invoices__payment_amount_usd %}
Invoice payment amount in USD
{% enddocs %}

{% docs base_invoices__severance_accrual_amount %}
Sum of severance accrual amount for invoice, calculated from invoice line items
{% enddocs %}

{% docs base_invoices__management_fee_amount %}
Sum of management fee amount for invoice, calculated from invoice line items
{% enddocs %}

{% docs base_invoices__pro_rata %}
Sum of pro rata type invoice line items
{% enddocs %}

{% docs base_invoices__pro_rata_percentage %}
Invoice amount divided by the sum of invoice amount plus abs(pro_rata)
{% enddocs %}

{% docs base_invoices__total_saas_fee_local_currency %}
Total SaaS fee in local currency for parent invoice, aggregated over child invoices
{% enddocs %}

{% docs base_invoices__total_custom_domain_fee_local_currency %}
Total custom domain fee in local currency for parent invoice, aggregated over child invoices
{% enddocs %}

{% docs base_invoices__total_equipment_fee_local_currency %}
Total equipment fee in local currency for parent invoice, aggregated over child invoices
{% enddocs %}

{% docs base_invoices__total_dpa_fee_local_currency %}
Total DPA fee in local currency for parent invoice, aggregated over child invoices
{% enddocs %}

{% docs base_invoices__total_outstanding_balance_local_currency %}
Total outstanding balance in local currency for parent invoice, aggregated over child invoices
{% enddocs %}

{% docs base_invoices__total_deel_premium_fee_local_currency %}
Total Deel premium fee in local currency for parent invoice, aggregated over child invoices
{% enddocs %}

{% docs base_invoices__total_contractor_services_local_currency %}
Total contractor services in local currency for parent invoice, aggregated over child invoices
{% enddocs %}

{% docs base_invoices__total_deel_fees_local_currency %}
Total Deel fees in local currency for parent invoice, aggregated over child invoices
{% enddocs %}

{% docs base_invoices__total_saas_fee_usd %}
Total SaaS fee in USD for parent invoice, aggregated over child invoices
{% enddocs %}

{% docs base_invoices__total_custom_domain_fee_usd %}
Total custom domain fee in USD for parent invoice, aggregated over child invoices
{% enddocs %}

{% docs base_invoices__total_equipment_fee_usd %}
Total equipment fee in USD for parent invoice, aggregated over child invoices
{% enddocs %}

{% docs base_invoices__total_dpa_fee_usd %}
Total DPA fee in USD for parent invoice, aggregated over child invoices
{% enddocs %}

{% docs base_invoices__total_outstanding_balance_usd %}
Total outstanding balance in USD for parent invoice, aggregated over child invoices
{% enddocs %}

{% docs base_invoices__total_deel_premium_fee_usd %}
Total Deel premium fee in USD for parent invoice, aggregated over child invoices
{% enddocs %}

{% docs base_invoices__total_deel_fees_usd %}
Total Deel fees in USD for parent invoice, aggregated over child invoices
{% enddocs %}

{% docs base_invoices__total_contractor_services_usd %}
Total contractor services in USD for parent invoice, aggregated over child invoices
{% enddocs %}

{% docs base_invoices__netx_days_until_payment_due %}
Days until next payment according to the most recent active organization payment terms

To indicate total days until a client payment becomes due.
Example: having 15 days as a value, means that a client payment will be processed early and the client has 15 days to send the money to Deel.
{% enddocs %}

{% docs base_invoices__early_payout_fee %}
Early payout fee from transaction associated with invoice
{% enddocs %}

{% docs base_invoices__early_payout_fee_usd %}
early_payout_fee in USD
{% enddocs %}

{% docs base_invoices__fx_exchange_fee_local_currency %}
FX exchange fee associated with the invoice in payment currency
{% enddocs %}

{% docs base_invoices__fx_exchange_fee_usd %}
FX exchange fee associated with the invoice in USD
{% enddocs %}

{% docs base_invoices__is_one_off_invoice %}
Whether or not the invoice is a one-off (off-cycle) invoice
{% enddocs %}

{% docs base_invoices__is_gp_one_off_invoice %}
Whether or not the invoice is a GP one-off invoice
{% enddocs %}

{% docs base_invoices__is_severance_accrual %}
Whether or not the invoice contains a (EOR) severance accrual line item
{% enddocs %}

{% docs base_invoices__is_management_fee %}
Whether or not the invoice contains a (EOR) management fee line item
{% enddocs %}

{% docs base_invoices__is_full_refund %}
Whether or not the (credit note) invoice amount is equal to the amount on the invoice being refunded
{% enddocs %}

{% docs base_invoices__is_first_time_parent_invoice_per_client %}
Whether or not the (parent) invoice is the first parent invoice for a given client
{% enddocs %}

{% docs base_invoices__was_ever_first_time_parent_invoice_per_client %}
Whether or not the (parent) invoice was ever the first time parent invoice for a given client
{% enddocs %}

{% docs base_invoices__is_eor_invoice %}
Whether or not the invoice is an EOR-related invoice
{% enddocs %}

{% docs base_invoices__is_overdue %}
Whether or not the invoice is overdue
{% enddocs %}

{% docs base_invoices__does_credit_note_amount_match_severance_accrual %}
Whether or not the amount on the credit note matches the sum of severance accrual line items.
This indicates that the credit note invoice is only for severance accrual.
{% enddocs %}

{% docs base_invoices__does_credit_note_amount_match_mgmt_fee %}
Whether or not the amount on the credit note matches the sum of management fee line items.
This indicates that the credit note invoice is only for management fees.
{% enddocs %}

{% docs base_invoices__saas_fee_service_report_period %}
Reporting period for SaaS fee service report associated with the invoice
{% enddocs %}

{% docs base_invoices__one_off_tool_invoice_service_period_date %}
Service period for invoices created using the one off invoice tool. `null` otherwise.
{% enddocs %}

{% docs base_invoices__deleted_at %}
If the invoice record has been hard deleted then this is when the record was synced to the data warehouse via Fivetran.
Otherwise, it is the timestamp when the record was (soft) deleted.
{% enddocs %}

{% docs base_invoices__netx_due_date %}
Due date accounting for the NetX terms
{% enddocs %}

{% docs base_invoices__first_due_date %}
First due date of the invoice
{% enddocs %}

{% docs base_invoices__last_due_date %}
Most recent due date of the invoice
{% enddocs %}

{% docs base_invoices__first_processing_at_status %}
Timestamp when the invoice first was in processing status
{% enddocs %}

{% docs base_invoices__first_frontend_pending_at %}
Timestamp when the invoice first was in pending status, according to frontend platform behaviour (attempting to mimic frontend behaviour)
{% enddocs %}

{% docs base_invoices__first_child_due_date %}
Min child invoice due date for the parent invoice
{% enddocs %}

{% docs base_invoices__client_balance_transactions_amount %}
The amount of invoice paid using client balance
{% enddocs %}

{% docs base_invoices__invoice_transactions_amount %}
The sum of pay-in transaction associated with the invoice
{% enddocs %}

{% docs base_invoices__fee_credit_applied %}
The amount of invoice paid using Deel billing credits
{% enddocs %}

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

{% docs base_organization__total_workforce %}
Total number of employees associated with the company
{% enddocs %}

{% docs base_organization__csm_id %}
"Vitally ID for the team member that is the account's CSM"
{% enddocs %}

{% docs base_organization__csm_journey %}
"The account's csm journey which is a filter between Escalations Only / CSM Owned accounts"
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

{% docs base_organization__is_daily_digest_active %}
Is the email daily digest activated for this organization
{% enddocs %}

{% docs base_organization__is_using_api %}
True if organization uses API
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

{% docs base_organization__insights_enabled_at %}
the timestamp at when insights are enabled; null before 2024 Feb
{% enddocs %}

{% docs base_organization__default_insights_enabled_at %}
the estimated insights enabled at when insights_enabled_at is not available before 2024 Feb; for detail logic, please refer to macro get_default_insights_enabled_at
{% enddocs %}
