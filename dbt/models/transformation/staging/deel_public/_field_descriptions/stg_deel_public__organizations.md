## stg_deel_public__organizations

{% docs deel_public_organization__id %}
The id of each organization in the Deel platform
{% enddocs %}

{% docs deel_public_organization__creatorid %}
{% enddocs %}

{% docs deel_public_organization__organization_uuid %}
The UUID of each organization in the Deel platform.
{% enddocs %}

{% docs deel_public_organization__name %}
The name of the organization when registering on Deel platform
{% enddocs %}

{% docs deel_public_organization__extractedlegalcompanyname %}
The legal name of the organization. Most of the time in includes LLC. or Ltd in addition to the Name column.
{% enddocs %}

{% docs deel_public_organization__extracteddomain %}
Organization domain in Deel platform
{% enddocs %}

{% docs deel_public_organization__type %}
Type of the organization. Currently we have individual, company or null
{% enddocs %}

{% docs deel_public_organization__extractedname %}
extracted name
{% enddocs %}

{% docs deel_public_organization__financial_poc_full_name %}
Financial point of contact full name
{% enddocs %}

{% docs deel_public_organization__financial_poc_email %}
Financial point of contact email
{% enddocs %}

{% docs deel_public_organization__eor_deposit_months %}
EOR Deposit set up in months
{% enddocs %}

{% docs deel_public_organization__canskipdeposit %}
{% enddocs %}

{% docs deel_public_organization__earlyinvoiceprocessing %}
True/False flag representing if an organization has early invoice processing feature enabled
{% enddocs %}

{% docs deel_public_organization__ea_review_allowed %}
Is organization allowed to request review for employee agreement
{% enddocs %}

{% docs deel_public_organization__ea_review_default %}
When organization is allowed to request review for employee agreement - default state (can be changed at contract level)
{% enddocs %}

{% docs deel_public_organization__ea_redlining_allowed %}
Is organization allowed to request redline changes for EAs
{% enddocs %}

{% docs deel_public_organization__hris_enabled %}
If the organization has Deel HR active or not.
{% enddocs %}

{% docs deel_public_organization__hris_access_status_changed_at %}
When the organization most recently gained or lost access to HRIS features. Related to hrisEnabled field.
{% enddocs %}

{% docs deel_public_organization__offboarding_fee_waived %}
True/False - organization has offboarding fee waived
{% enddocs %}

{% docs deel_public_organization__has_insights_enabled %}
Determines whether this organization have enabled access to insights (deel IQ)
{% enddocs %}

{% docs deel_public_organization__is_eor_early_invoice_enabled %}
Whether the organization has early invoices enabled for its EOR employees
{% enddocs %}

{% docs deel_public_organization__is_hris_gender_field_enabled %}
Whether the organization has HRIS Gender Demographic Field enabled
{% enddocs %}

{% docs deel_public_organization__is_hris_ethnicity_field_enabled %}
Whether the organization has HRIS Ethnicity Demographic Field enabled
{% enddocs %}

{% docs deel_public_organization__is_hris_neurodiversity_field_enabled %}
Whether the organization has HRIS Neurodiversity Demographic Field enabled
{% enddocs %}

{% docs deel_public_organization__is_hris_pronouns_field_enabled %}
Whether the organization has HRIS Pronouns Demographic Field enabled
{% enddocs %}

{% docs deel_public_organization__is_hris_religious_beliefs_field_enabled %}
Whether the organization has HRIS Religious Beliefs Demographic Field enabled
{% enddocs %}

{% docs deel_public_organization__is_hris_veteran_status_field_enabled %}
Whether the organization has HRIS Veteran Status Demographic Field enabled
{% enddocs %}

{% docs deel_public_organization__is_hris_disability_status_field_enabled %}
Whether the organization has HRIS Disability Status Demographic Field enabled
{% enddocs %}

{% docs deel_public_organization__is_hris_sexual_orientation_field_enabled %}
Whether the organization has HRIS Sexual Orientation Demographic Field enabled
{% enddocs %}

{% docs deel_public_organization__is_hris_direct_employee_payroll_data_collection_enabled %}
Whether the organization has payroll data collection enabled for direct employees
{% enddocs %}

{% docs deel_public_organization__is_early_invoice_in_contract_currency %}
Organization-level flag. If true, early invoices will be created in contract currency
{% enddocs %}

{% docs deel_public_organization__count_eor_overdue_invoices %}
Total number of overdue invoices for EOR contracts
{% enddocs %}

{% docs deel_public_organization__total_eor_overdue_invoices_amount %}
Total overdue amount in USD for EOR contracts
{% enddocs %}

{% docs deel_public_organization__max_eor_overdue_invoice_due_at %}
Most recent due_date across current overdue invoices for EOR contacts
{% enddocs %}

{% docs deel_public_organization__min_eor_overdue_invoice_due_at %}
Earliest due_date across current overdue invoices for EOR contacts
{% enddocs %}

{% docs deel_public_organization__eor_early_invoice_enabled_at %}
Time when EOR Early Invoices were enabled for the organization
{% enddocs %}

{% docs deel_public_organization__insights_enabled_at %}
Time when organization has enabled insights // this is null if insights were enabled before 2024 Feb 28
{% enddocs %}

{% docs deel_public_organization__createdat %}
Timestamp that the organization was created on the Deel product. This field is not transformed and represents the same value stored on the product backend for public.organization.

{% enddocs %}

{% docs deel_public_organization__updatedat %}
{% enddocs %}

{% docs deel_public_organization__is_contractor_payout_blocked %}
Indicates if contractor payouts are blocked
{% enddocs %}

{% docs deel_public_organization__is_deposit_refund_blocked %}
Indicates if deposit refunds are blocked
{% enddocs %}

{% docs deel_public_organization__is_blocked %}
Indicates if the organization is blocked. Mostly done by FinCrime for fraudulent activity​ or ​non-compliance​. Restricts access​ to all services and functionalities.
{% enddocs %}

{% docs deel_public_organization__credit_score_prediction %}
Prediction whether an organization will not pay the invoice in the next 3 months. Is visible only for deel admins
{% enddocs %}

{% docs deel_public_organization__credit_score_probability %}
Prediction whether an organization will not pay the invoice in the next 3 months. Value between 0 and 1. Is visible only for deel admins
{% enddocs %}

{% docs deel_public_organization__credit_score %}
The credit score that deel admins assign for the given organization. Is visible only for deel admins
{% enddocs %}

{% docs deel_public_organization__screening_status %}
Indicates the screening result of the organization
{% enddocs %}

{% docs deel_public_organization__whitelabel_enabled_at %}
Timestamp when the whitelabel feature was enabled.
{% enddocs %}

{% docs deel_public_organization__is_whitelabel_enabled %}
Boolean whether the whitelabel feature is enabled.  
Whitelabel is about offering aspects of the Deel platform whitelabelled, enabling staffing agencies, talent marketplaces, and enterprises to quickly offer global employment capabilities to their clients.
{% enddocs %}

{% docs deel_public_organization__deel_it_agreement_id %}
Id of associated File of the Deel IT agreement
{% enddocs %}

{% docs deel_public_organization__deel_it_activated_by_id %}
User id of the person that activated Deel IT, reference to the user table
{% enddocs %}

{% docs deel_public_organization__deel_it_status %}
Status of the deel it (pending_sync, enabled, disabled)
{% enddocs %}

{% docs deel_public_organization__deel_it_activated_at %}
Timestamp identifying when Deel IT was activated
{% enddocs %}

{% docs deel_public_organization__is_skip_severance_deposit_enabled %}
When true severance deposit accrual is not applied to contracts under the organization no matter the country settings for this EOR
{% enddocs %}

{% docs deel_public_organization__is_skip_sensitive_severance_deposit_enabled %}
This is the same as skip_severance_deposit but applies to some high risk countries (DE, IT, MX, NL)
{% enddocs %}

{% docs deel_public_organization__multiple_signatures %}
Shows the status of the multiple signatories (IC contracts requiring more than 1 client signature) feature from the org settings.
Disabled: toggle is off in the org settings for this feature
Required: toggle is on and multiple signatories are required for all contracts within this org.
Optional: toggle is on but multiple signatories are optional to be added to the contract within this org.
{% enddocs %}

{% docs deel_public_organization__contract_creation_approval_policy_status %}
Shows the status of the approval policies for contract creation. 
Required: if all new created contract will require to be approved with the approval policy created.
{% enddocs %}

{% docs deel_public_organization__headquarters_country %}
headquarters country code given by the client during signup
{% enddocs %}

{% docs deel_public_organization__integration_settings %}
JSON object containing all the integrations linked to an organization. These can be enabled, disabled or requested.
{% enddocs %}

{% docs deel_public_organization__current_onboarding_status %}
Indicates the latest known onboarding status of an organization in the Deel platform.  
Possible values include statuses such as'in_progress', 'completed', and 'null'.  
This field reflects the current state of the onboarding process and helps track an organization's progress through the onboarding pipeline.
{% enddocs %}

{% docs deel_public_organization__current_onboarding_status_updated_at %}
Timestamp indicating the last time the `current_onboarding_status` field was updated.  
Useful for understanding when the onboarding status last changed and for tracking recent activity or delays in the onboarding process.
{% enddocs %}

{% docs deel_public_organization__legal_company_name_clean %}
Clean and standardised company name
{% enddocs %}

{% docs deel_public_organization__compliance_review %}
indicates if the organization has been reviewed by compliance team and approved/rejected
{% enddocs %}