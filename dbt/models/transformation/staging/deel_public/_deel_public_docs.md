{% docs deel_public__employee_tax_document_approvals__employee_tax_document_approval_id %}
Primary key for each record, custom generated in this model
{% enddocs %}

{% docs deel_public__employee_tax_document_approvals__user_id %}
Related id to user table
{% enddocs %}

{% docs deel_public__employee_tax_document_approvals__employee_tax_document_id %}
Related id to employee_tax_document table
{% enddocs %}

{% docs deel_public__employee_tax_document_approvals__approved_at %}
Created_at field for when approval event was generated
{% enddocs %}




{% docs deel_public__employee_tax_documents__employee_tax_document_id %}
Primary key for each record
{% enddocs %}

{% docs deel_public__employee_tax_documents__eor_contract_id %}
Related id to eor_contract table in public
{% enddocs %}

{% docs deel_public__employee_tax_documents__tax_document_package_id %}
Related id to employee_tax_document_packages table
{% enddocs %}

{% docs deel_public__employee_tax_documents__rejected_by_id %}
Related user id to profile table in public
{% enddocs %}

{% docs deel_public__employee_tax_documents__uploader_id %}
Related user id to profile table in public
{% enddocs %}

{% docs deel_public__employee_tax_documents__gp_contract_id %}
Id of GP contract
{% enddocs %}

{% docs deel_public__employee_tax_documents__published_by %}
Related user id to profile table in public
{% enddocs %}

{% docs deel_public__employee_tax_documents__status %}
Status of document
{% enddocs %}

{% docs deel_public__employee_tax_documents__file %}
Name of file
{% enddocs %}

{% docs deel_public__employee_tax_documents__published_at %}
Date when tax document has been published
{% enddocs %}

{% docs deel_public__employee_tax_documents__rejected_at %}
Date when tax document has been rejected
{% enddocs %}

{% docs deel_public__employee_tax_documents__created_at %}
Timestamp for when record was created
{% enddocs %}

{% docs deel_public__employee_tax_documents__updated_at %}
Timestamp for when record was updated
{% enddocs %}




{% docs deel_public__employee_tax_document_packages__employee_tax_document_package_id %}
Primary key for each record
{% enddocs %}

{% docs deel_public__employee_tax_document_packages__client_legal_entity_id %}
legal entity id
{% enddocs %}

{% docs deel_public__employee_tax_document_packages__uploader_id %}
ID of uploader
{% enddocs %}

{% docs deel_public__employee_tax_document_packages__upload_status %}
Status of upload
{% enddocs %}

{% docs deel_public__employee_tax_document_packages__file %}
Related user id to profile table in public
{% enddocs %}

{% docs deel_public__employee_tax_document_packages__document_type %}
Type of document
{% enddocs %}

{% docs deel_public__employee_tax_document_packages__country %}
Country for package
{% enddocs %}

{% docs deel_public__employee_tax_document_packages__experience_type %}
Indicates if package is EOR or GP related
{% enddocs %}

{% docs deel_public__employee_tax_document_packages__year %}
Year
{% enddocs %}

{% docs deel_public__employee_tax_document_packages__created_at %}
Timestamp for when record was created
{% enddocs %}

{% docs deel_public__employee_tax_document_packages__updated_at %}
Timestamp for when record was updated
{% enddocs %}









{% docs deel_public_profile__profile_id %}
From raw.deel_public.profile
{% enddocs %}

{% docs deel_public_profile__user_id %}

{% enddocs %}

{% docs deel_public_profile__team_id %}

{% enddocs %}

{% docs deel_public_profile__last_team_id %}
last team user for login
{% enddocs %}

{% docs deel_public_profile__last_organization_id %}

{% enddocs %}

{% docs deel_public_profile__company_id %}

{% enddocs %}

{% docs deel_public_profile__address_id %}

{% enddocs %}

{% docs deel_public_profile__stripe_customer_id %}
for each profile we create a matching stripe user. this holds its customer id
{% enddocs %}

{% docs deel_public_profile__stripe_gb_customer_id %}
for each profile we create a matching stripe user. this holds its customer id
{% enddocs %}

{% docs deel_public_profile__pow_requirement_id %}

{% enddocs %}

{% docs deel_public_profile__first_name %}
first name
{% enddocs %}

{% docs deel_public_profile__middle_name %}
middle name
{% enddocs %}

{% docs deel_public_profile__last_name %}
last name/ surname / family name
{% enddocs %}

{% docs deel_public_profile__name_generated %}
This is a customer case statement to generate a name value from first_name, middle_name, and last_name.
{% enddocs %}

{% docs deel_public_profile__name %}
generated full name
{% enddocs %}

{% docs deel_public_profile__email %}
user email address (not being used anymore)
{% enddocs %}

{% docs deel_public_profile__domain %}

{% enddocs %}

{% docs deel_public_profile__domain_type %}

{% enddocs %}

{% docs deel_public_profile__profile_type %}

{% enddocs %}

{% docs deel_public_profile__pic_url %}
avatar url
{% enddocs %}

{% docs deel_public_profile__phone_number %}
phone number
{% enddocs %}

{% docs deel_public_profile__job_title %}

{% enddocs %}

{% docs deel_public_profile__username %}
unique username to be used as slug for this profile
{% enddocs %}

{% docs deel_public_profile__signature %}
default signature to use when signing new contracts
{% enddocs %}

{% docs deel_public_profile__timezone %}
selected timezone of user, will be used for generated invoices
{% enddocs %}

{% docs deel_public_profile__currency %}
default currency to use
{% enddocs %}

{% docs deel_public_profile__citizen_country %}
citizen country
{% enddocs %}

{% docs deel_public_profile__flags %}
misc flags
{% enddocs %}

{% docs deel_public_profile__signature_url %}
image to use as signature
{% enddocs %}

{% docs deel_public_profile__invitation_message %}
save custom invitation message to the user profile
{% enddocs %}

{% docs deel_public_profile__advance_approval_type %}

{% enddocs %}

{% docs deel_public_profile__current_onboarding_step %}
current step of a profile when onboarding
{% enddocs %}

{% docs deel_public_profile__first_time_invoice_review_status %}

{% enddocs %}

{% docs deel_public_profile__country %}
The user's country
{% enddocs %}

{% docs deel_public_profile__kyc %}

{% enddocs %}

{% docs deel_public_profile__age %}

{% enddocs %}

{% docs deel_public_profile__age_bracket %}

{% enddocs %}

{% docs deel_public_profile__age_bracket_year %}

{% enddocs %}

{% docs deel_public_profile__residential_country %}

{% enddocs %}

{% docs deel_public_profile__tax_residence_country %}

{% enddocs %}

{% docs deel_public_profile__residential_province %}

{% enddocs %}

{% docs deel_public_profile__city %}
The user's city
{% enddocs %}

{% docs deel_public_profile__street %}

{% enddocs %}

{% docs deel_public_profile__zip %}

{% enddocs %}

{% docs deel_public_profile__legal_company_name %}

{% enddocs %}

{% docs deel_public_profile__company_country %}

{% enddocs %}

{% docs deel_public_profile__company_province %}

{% enddocs %}

{% docs deel_public_profile__company_city %}

{% enddocs %}

{% docs deel_public_profile__company_zip %}

{% enddocs %}

{% docs deel_public_profile__company_street %}

{% enddocs %}

{% docs deel_public_profile__company_timezone %}

{% enddocs %}

{% docs deel_public_profile__company_type %}

{% enddocs %}

{% docs deel_public_profile__company_tax_id %}

{% enddocs %}

{% docs deel_public_profile__company_personal_citizen %}

{% enddocs %}

{% docs deel_public_profile__company_personal_id_type %}

{% enddocs %}

{% docs deel_public_profile__company_personal_id %}

{% enddocs %}

{% docs deel_public_profile__deel_fee_percent %}
how much fees will this user pay to deel. this can be modified per user
{% enddocs %}

{% docs deel_public_profile__is_eor %}

{% enddocs %}

{% docs deel_public_profile__is_auto_withdraw_enabled %}
when true - we will automatically send money to this user when he is getting paid by a client, so he does not need to explicitly withdraw his funds
{% enddocs %}

{% docs deel_public_profile__is_auto_pay_enabled %}
DEPRECATED, when true - we will automatically pay for client contracts 5 days before due
{% enddocs %}

{% docs deel_public_profile__is_own_shareholder %}

{% enddocs %}

{% docs deel_public_profile__has_auto_approve_withdrawal %}
auto withdrawal approval / payout rules will run for this user''s withdrawals
{% enddocs %}

{% docs deel_public_profile__is_compliance_review_confirmed %}
indicates if the profile has been reviewed by compliance team and approved/rejected
{% enddocs %}

{% docs deel_public_profile__is_employee %}

{% enddocs %}

{% docs deel_public_profile__has_company %}
The user has an associated company; ie the column 'company' in source data is not null
{% enddocs %}

{% docs deel_public_profile__is_hris_beta_flag %}

{% enddocs %}

{% docs deel_public_profile__current_onboarding_step_date %}
date of current step
{% enddocs %}

{% docs deel_public_profile__birth_date %}
date of birth
{% enddocs %}

{% docs deel_public_profile__pow_expiration_date %}

{% enddocs %}

{% docs deel_public_profile__last_login %}
timestamp of last login attempt
{% enddocs %}

{% docs deel_public_profile__created_at %}

{% enddocs %}

{% docs deel_public_profile__updated_at %}

{% enddocs %}

{% docs deel_public_profile__archived_at %}

{% enddocs %}

{% docs deel_public_profile__dashboard %}
contains dashboard settings
{% enddocs %}

{% docs deel_public_profile__company_data %}
json with company info (legal name, address etc)
{% enddocs %}

{% docs deel_public_profile__data %}
extra data not requiring indexing
{% enddocs %}



{% docs deel_public_tax_form_summaries__tax_form_summary_id %}
Primary key - unique id
{% enddocs %}

{% docs deel_public_tax_form_summaries__legal_entity_id %}
ID of the legal entity
{% enddocs %}

{% docs deel_public_tax_form_summaries__contractor_id %}
Id of the contractor
{% enddocs %}

{% docs deel_public_tax_form_summaries__updated_at %}
The timestamp at which the record was updated
{% enddocs %}

{% docs deel_public_tax_form_summaries__year %}
The tax year
{% enddocs %}

{% docs deel_public_tax_form_summaries__is_1099_required %}
Is the 1099 tax form required
{% enddocs %}

{% docs deel_public_tax_form_summaries__created_at %}
Timestamp of the creation of the record
{% enddocs %}

{% docs deel_public_tax_form_summaries__yearly_tax_amount_usd %}
The yearly tax amount in USD - taxable.
{% enddocs %}

{% docs deel_public_tax_form_summaries__extra_amount_usd %}
The extra amount(manually added) - taxable.
{% enddocs %}

{% docs deel_public_tax_form_summaries__required_tax_form %}
What is the type of tax form which is required for this contractor for this legal entity.
{% enddocs %}




{% docs deel_public_tax_forms__tax_form_id %}
Primary key - unique id
{% enddocs %}

{% docs deel_public_tax_forms__legal_entity_id %}
ID of the legal entity
{% enddocs %}

{% docs deel_public_tax_forms__contractor_id %}
Id of the contractor
{% enddocs %}

{% docs deel_public_tax_forms__updated_at %}
The timestamp at which the record was updated
{% enddocs %}

{% docs deel_public_tax_forms__tax_form_type %}
Type of tax document
{% enddocs %}

{% docs deel_public_tax_forms__submitted_at %}
Timestamp for when document was submmitted
{% enddocs %}

{% docs deel_public_tax_forms__created_at %}
Timestamp of the creation of the record
{% enddocs %}

{% docs deel_public_tax_forms__contract_id %}
Id for contract in public.contract
{% enddocs %}

{% docs deel_public_tax_forms__team_id %}
Id to team table in deel public
{% enddocs %}

{% docs deel_public_tax_forms__client_id %}
ID of the client in deel public
{% enddocs %}

{% docs deel_public_tax_forms__tax_form_extra %}
Type of extra tax form
{% enddocs %}




{% docs deel_public_tax_form_1099__tax_form_1099_id %}
Primary key - unique id
{% enddocs %}

{% docs deel_public_tax_form_1099__tax_form_id %}
Related ID for tax_forms table
{% enddocs %}

{% docs deel_public_tax_form_1099__form_id %}
Related ID for type of form
{% enddocs %}

{% docs deel_public_tax_form_1099__tax_year %}
Tax year numeral for that 1099 file
{% enddocs %}

{% docs deel_public_tax_form_1099__tax_form_status %}
Tax form status from public.tax_forms
{% enddocs %}

{% docs deel_public_tax_form_1099__updated_at %}
The timestamp at which the record was updated
{% enddocs %}

{% docs deel_public_tax_form_1099__created_at %}
Timestamp of the creation of the record
{% enddocs %}

{% docs deel_public_tax_form_1099__deleted_at %}
Timestamp of the deletion of the record
{% enddocs %}




{% docs deel_public_shield_msa_data__shield_msa_datum_id %}
Id of the Shield MSA datum
{% enddocs %}

{% docs deel_public_shield_msa_data__contract_id %}
Id of the Shield MSA contract
{% enddocs %}

{% docs deel_public_shield_msa_data__renewal_term %}
Duration of the validity of the contract after renewal (e.g. P12M stands for 'per 12 months', meaning the contract is valid for 12 more months after renewal; P0M stands for 'per 0 months', meaning the renewal is not automatic and the client has to manually re-sign at the end of the initial period)
{% enddocs %}

{% docs deel_public_shield_msa_data__interest_rate_calculation_type %}
Type of the interest rate calculation (e.g. daily, monthly, yearly)
{% enddocs %}

{% docs deel_public_shield_msa_data__initial_term %}
Duration of the validity of the contract at signing (e.g. P12M stands for 'per 12 months')
{% enddocs %}

{% docs deel_public_shield_msa_data__interest_rate %}
Amount of the interest rate
{% enddocs %}

{% docs deel_public_shield_msa_data__next_renewal_at %}
Timestamp of when the next renewal will happen
{% enddocs %}

{% docs deel_public_shield_msa_data__updated_at %}
Timestamp of the latest update of the Shield MSA
{% enddocs %}

{% docs deel_public__spreadsheet_import_jobs__id %}
Id for each record
{% enddocs %}

{% docs deel_public__spreadsheet_import_jobs__contract_id %}
Contract id for contract created by job
{% enddocs %}

{% docs deel_public__spreadsheet_import_jobs__spreadsheet_import_job_id %}
also id for each record
{% enddocs %}

{% docs deel_public__spreadsheet_import_jobs__contract_oid %}
Contract oid for contract created by job
{% enddocs %}

{% docs deel_public__spreadsheet_import_jobs__created_at %}
Timestamp of the creation of the record
{% enddocs %}

{% docs deel_public__spreadsheet_import_jobs__updated_at %}
The timestamp at which the record was updated
{% enddocs %}




{% docs deel_public_shield_sow__shield_sow_id %}
Id of the Shield SOW (i.e. Scope Of Work)
{% enddocs %}

{% docs deel_public_shield_sow__document_file_id %}
Id of the document file
{% enddocs %}

{% docs deel_public_shield_sow__remover_user_id %}
Id of the user who removed the SOW
{% enddocs %}

{% docs deel_public_shield_sow__shield_msa_datum_id %}
Id of the Shield MSA datum
{% enddocs %}

{% docs deel_public_shield_sow__platform_fee_type %}
Platform fee type (i.e. 'fixed' or 'percentage'). Fixed is a fixed amount, while percentage is a percentage of the contractor's salary
{% enddocs %}

{% docs deel_public_shield_sow__deleted_reason %}
Reason of deletion
{% enddocs %}

{% docs deel_public_shield_sow__deposit_fee_type %}
Deposit fee type (i.e. 'fixed' or 'percentage'). Fixed is a fixed amount, while percentage is a percentage of the contractor's salary
{% enddocs %}

{% docs deel_public_shield_sow__consulting_fee %}
Amount of the consulting fee
{% enddocs %}

{% docs deel_public_shield_sow__deposit_fee %}
Amount of the deposit fee
{% enddocs %}

{% docs deel_public_shield_sow__platform_fee %}
Amount of the platform fee
{% enddocs %}

{% docs deel_public_shield_sow__additional_fee %}
Amount of the additional fee
{% enddocs %}

{% docs deel_public_shield_sow__setup_fee %}
Amount of the set up fee
{% enddocs %}

{% docs deel_public_shield_sow__sow_created_at %}
Timestamp of creation of the SOW
{% enddocs %}

{% docs deel_public_shield_sow__sow_effective_at %}
Timestamp of when the SOW became effective
{% enddocs %}

{% docs deel_public_shield_sow__updated_at %}
Timestamp of the last update of the SOW
{% enddocs %}





{% docs deel_public_background_checks__background_check_id %}
Id for each record
{% enddocs %}

{% docs deel_public_background_checks__contract_id %}
Related contract id for each background check
{% enddocs %}

{% docs deel_public_background_checks__contract_oid %}
Related contract oid for each background check
{% enddocs %}

{% docs deel_public_background_checks__applicant_id %}
Related profile id for background check applicant
{% enddocs %}

{% docs deel_public_background_checks__background_check_account_id %}
TBD
{% enddocs %}

{% docs deel_public_background_checks__organization_id %}
Related organization id for background check
{% enddocs %}

{% docs deel_public_background_checks__status %}
Status of background check
{% enddocs %}

{% docs deel_public_background_checks__application_url %}
Url to background check
{% enddocs %}

{% docs deel_public_background_checks__created_at %}
Timestamp of the creation of the record
{% enddocs %}

{% docs deel_public_background_checks__updated_at %}
The timestamp at which the record was updated
{% enddocs %}




{% docs deel_public_shield_agreements__shield_agreement_id %}
Id of the shield agreement
{% enddocs %}

{% docs deel_public_shield_agreements__msa_contract_id %}
Id of the MSA contract
{% enddocs %}

{% docs deel_public_shield_agreements__provider_legal_entity_id %}
Id of the provider legal entity
{% enddocs %}

{% docs deel_public_shield_agreements__provider_organization_id %}
Id of the provider organization
{% enddocs %}

{% docs deel_public_shield_agreements__client_legal_entity_id %}
Legal id of the client entity
{% enddocs %}

{% docs deel_public_shield_agreements__client_organization_id %}
Id of the client organziation
{% enddocs %}

{% docs deel_public_shield_agreements__agreement_id %}
Id of the agreement
{% enddocs %}

{% docs deel_public_shield_agreements__provider_id %}
Id of the provider
{% enddocs %}

{% docs deel_public_shield_agreements__shielded_min_termination_notice_days %}
Minimum possible termination notice days for all the contracts created with this agreement
{% enddocs %}

{% docs deel_public_shield_agreements__is_auto_sign_contracts_by_provider %}
Option to allow auto sign by provider on creation and amendment
{% enddocs %}

{% docs deel_public_shield_agreements__is_signed_off_platform %}
True when MSA was signed off platform
{% enddocs %}

{% docs deel_public_shield_agreements__last_client_invitation_sent_at %}
Last timestamp when client was invited to sign the contract
{% enddocs %}

{% docs deel_public_shield_agreements__created_at %}
Timestamp of the creation of the shield agreement
{% enddocs %}

{% docs deel_public_shield_agreements__updated_at %}
Timestamp of the update to the shield agreement
{% enddocs %}





{% docs deel_public_shield_approvals__shield_agreement_id %}
Id of the shield approval
{% enddocs %}

{% docs deel_public_shield_approvals__contract_id %}
Reference to contract for approve
{% enddocs %}

{% docs deel_public_shield_approvals__type %}
Type of auto approve auto_approved/manually_approved
{% enddocs %}

{% docs deel_public_shield_approvals__contract_name %}
If need replace something in contract name
{% enddocs %}

{% docs deel_public_shield_approvals__job_title %}
If need replace something in job title
{% enddocs %}

{% docs deel_public_shield_approvals__contract_scope %}
If need replace something in contract scope
{% enddocs %}

{% docs deel_public_shield_approvals__notice_period %}
If the notice period needs review
{% enddocs %}

{% docs deel_public_shield_approvals__special_clauses %}
If the special clauses needs review
{% enddocs %}

{% docs deel_public_shield_approvals__additional_documents %}
If the additional documents needs review
{% enddocs %}

{% docs deel_public_shield_approvals__seniority_level %}
If the seniority level needs review
{% enddocs %}

{% docs deel_public_shield_approvals__is_active %}
Represent is active approve or not
{% enddocs %}

{% docs deel_public_shield_approvals__created_at %}
Timestamp of the creation of the shield agreement
{% enddocs %}

{% docs deel_public_shield_approvals__updated_at %}
Timestamp of the update to shield approval
{% enddocs %}




{% docs deel_public__shielded_contract_refund_methods__id %}
ShieldedContractRefundMethod id
{% enddocs %}

{% docs deel_public__shielded_contract_refund_methods__contract_id %}
reference to contracts table
{% enddocs %}

{% docs deel_public__shielded_contract_refund_methods__refund_client_method_id %}
reference to client methods table
{% enddocs %}

{% docs deel_public__shielded_contract_refund_methods__selected_by_profile_id %}
reference to client who selected this refund method
{% enddocs %}

{% docs deel_public__shielded_contract_refund_methods__created_at %}
creation date
{% enddocs %}

{% docs deel_public__shielded_contract_refund_methods__updated_at %}
last update date
{% enddocs %}

{% docs deel_public__shielded_contract_refund_methods__deleted_at %}
{% enddocs %}





{% docs deel_public__shield_deposit_refunds__id %}
primary key of the shield_deposit_refunds table
{% enddocs %}

{% docs deel_public__shield_deposit_refunds__contract_id %}
id of the contract
{% enddocs %}

{% docs deel_public__shield_deposit_refunds__client_method_id %}
reference to client methods table
{% enddocs %}

{% docs deel_public__shield_deposit_refunds__total %}
total amount refunded
{% enddocs %}

{% docs deel_public__shield_deposit_refunds__currency %}
currency used for the refund
{% enddocs %}

{% docs deel_public__shield_deposit_refunds__refunded_off_platform %}
deposit refund happened off platform
{% enddocs %}

{% docs deel_public__shield_deposit_refunds__paid_at %}
date when the refund was created
{% enddocs %}

{% docs deel_public__shield_deposit_refunds__created_at %}
creation date
{% enddocs %}

{% docs deel_public__shield_deposit_refunds__updated_at %}
last update date
{% enddocs %}

{% docs deel_public__shield_deposit_refunds__deleted_at %}
{% enddocs %}

