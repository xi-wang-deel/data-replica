# stg_deel_public__auto_billing_configurations

{% docs stg_deel_public__auto_billing_configurations__auto_billing_configuration_id %}
Primary Key
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__public_id %}
System public ID
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__organization_id %}
Reference to `organizations` table
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__payment_method_id %}
Reference to `payment_method` table
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__include_group_id %}
ID of the group to filter by
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__sender_legal_entity_id %}
Custom sender legal entity, used if bill needs to send the statements from a different legal entity, by default `NULL` sender legal entity will pick the Deel US entity
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__notification_type %}
Used to define which way to notify the client or csm with
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__local_collection_country %}
Indicates the country related to the local collection meaning a custom sender legal entity is used and the payment statement needs VAT added
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__include_group_type %}
Allows to select how to filter the invoices to bill
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__emails %}
List of email addresses to send an email if the notification type is `EMAIL`
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__include_contract_types %}
Allows to filter invoices by contract type
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__include_currencies %}
Currencies of the invoices to be filtered
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__billing_schedule_frequency %}
`frequency` from `billing_schedule`
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__billing_schedule_type %}
`type` from `billing_schedule`
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__billing_schedule_day_of_month %}
`dayOfMonth` from `billing_schedule`
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__billing_schedule_day_of_week %}
`dayOfWeek` from `billing_schedule`
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__include_legal_entities %}
List of legal entities to select invoices from
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__created_at %}
Timestamp when the record was created
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__updated_at %}
Timestamp when the record was last updated
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__deleted_at %}
Timestamp when the record was soft-deleted
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations___fivetran_synced %}
Timestamp when the record was synced via Fivetran
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations___fivetran_deleted %}
Whether or not the record is deleted via Fivetran
{% enddocs %}

{% docs stg_deel_public__auto_billing_configurations__billing_schedule %}
Context regarding when to create the statements (e.g. `{type: 'SPECIFIC_DAY', day: 25}` or `{type: 'LAST_DAY_OF_MONTH'}`)
{% enddocs %}


# stg_deel_public__hourly_report

{% docs stg_deel_public__hourly_report__hourly_report_id %}
Primary key
{% enddocs %}

{% docs stg_deel_public__hourly_report__contract_id %}
References public.contract.id
{% enddocs %}

{% docs stg_deel_public__hourly_report__invoice_id %}
References public.invoice.id
{% enddocs %}

{% docs stg_deel_public__hourly_report__shield_source_invoice_id %}
References public.invoice.id
{% enddocs %}

{% docs stg_deel_public__hourly_report__shield_source_contract_id %}
References public.contract.id
{% enddocs %}

{% docs stg_deel_public__hourly_report__reporter_profile_id %}
References public.profile.id
{% enddocs %}

{% docs stg_deel_public__hourly_report__reviewer_profile_id %}
References public.profile.id
{% enddocs %}

{% docs stg_deel_public__hourly_report__remover_profile_id %}
References public.profile.id
{% enddocs %}

{% docs stg_deel_public__hourly_report__deposit_id %}
References public.deposits.id
{% enddocs %}

{% docs stg_deel_public__hourly_report__payment_cycle_id %}
References public.payment_cycle.id
{% enddocs %}

{% docs stg_deel_public__hourly_report__recurring_report_id %}
References public.recurringreports.id
{% enddocs %}

{% docs stg_deel_public__hourly_report__invoice_report_category_id %}
References public.invoice_report_category.id
{% enddocs %}

{% docs stg_deel_public__hourly_report__service_report_id %}
References public.servicereports.id
{% enddocs %}

{% docs stg_deel_public__hourly_report__description %}
Description
{% enddocs %}

{% docs stg_deel_public__hourly_report__status %}
Report status
{% enddocs %}

{% docs stg_deel_public__hourly_report__currency %}
Currency
{% enddocs %}

{% docs stg_deel_public__hourly_report__filename %}
Filename
{% enddocs %}

{% docs stg_deel_public__hourly_report__title %}
Title
{% enddocs %}

{% docs stg_deel_public__hourly_report__review_reason %}
Review reason
{% enddocs %}

{% docs stg_deel_public__hourly_report__type %}
Type
{% enddocs %}

{% docs stg_deel_public__hourly_report__delete_reason %}
Reason for deletion
{% enddocs %}

{% docs stg_deel_public__hourly_report__bonus_amount %}
Bonus amount
{% enddocs %}

{% docs stg_deel_public__hourly_report__amount %}
Amount
{% enddocs %}

{% docs stg_deel_public__hourly_report__total %}
Total amount
{% enddocs %}

{% docs stg_deel_public__hourly_report__revenue %}
column to track revenue on invoices
{% enddocs %}

{% docs stg_deel_public__hourly_report__deel_commission %}
Deel commission
{% enddocs %}

{% docs stg_deel_public__hourly_report__is_confirmed %}
Whether or not the line item is confirmed
{% enddocs %}

{% docs stg_deel_public__hourly_report__was_amount_edited %}
Whether or not the amount was edited
{% enddocs %}

{% docs stg_deel_public__hourly_report__reported_at %}
When line item was reported
{% enddocs %}

{% docs stg_deel_public__hourly_report__reviewed_at %}
Timestamp when hourly report record reviewed
{% enddocs %}

{% docs stg_deel_public__hourly_report__created_at %}
Timestamp when hourly report record was created
{% enddocs %}

{% docs stg_deel_public__hourly_report__deleted_at %}
Timestamp when hourly report record was (soft) deleted
{% enddocs %}

{% docs stg_deel_public__hourly_report___fivetran_deleted %}
Whether or not the hourly report record was deleted via Fivetran
{% enddocs %}

{% docs stg_deel_public__hourly_report___fivetran_synced %}
Timestamp when the hourly report record was synced via Fivetran
{% enddocs %}

{% docs stg_deel_public__hourly_report__accounting_integrations_data %}
Accounting integrations data JSON
{% enddocs %}

{% docs stg_deel_public__hourly_report__deposit_accrual_type %}
Defines accrual type; standard or severance
{% enddocs %}

# stg_deel_public__payment_cycle

{% docs stg_deel_public__payment_cycle__payment_cycle_id %}
Primary key
{% enddocs %}

{% docs stg_deel_public__payment_cycle__contract_id %}
References public.contract.id
{% enddocs %}

{% docs stg_deel_public__payment_cycle__is_reminder_sent %}
true is a reminder was sent to client to pay
{% enddocs %}

{% docs stg_deel_public__payment_cycle__status %}
cycle status: 
active - current cycle (can be only 1), 
completed - finished cycle, 
overdue - past cycle which was not paid yet, 
deleted - cancelled cycle
{% enddocs %}

{% docs stg_deel_public__payment_cycle__disable_withholding_tax %}
Whether or not to disable witholding tax
{% enddocs %}

{% docs stg_deel_public__payment_cycle__completed_by_amendment %}
Whether or not completed by amendment
{% enddocs %}

{% docs stg_deel_public__payment_cycle__start_at %}
Payment cycle start date
{% enddocs %}

{% docs stg_deel_public__payment_cycle__end_at %}
Payment cycle end date
{% enddocs %}

{% docs stg_deel_public__payment_cycle__due_at %}
Payment cycle due date. When contractor should get their money
{% enddocs %}

{% docs stg_deel_public__payment_cycle__issue_at %}
when invocie for this cycle should be issued (usually ~5 days before end date)
{% enddocs %}

{% docs stg_deel_public__payment_cycle__created_at %}
Timestamp when payment cycle record was created
{% enddocs %}

{% docs stg_deel_public__payment_cycle___fivetran_deleted %}
Whether or not the payment cycle record is deleted via Fivetran
{% enddocs %}

{% docs stg_deel_public__payment_cycle___fivetran_synced %}
Timestamp when payment cycle record was synced via Fivetran
{% enddocs %}


# stg_deel_public__payment_methods

{% docs stg_deel_public__payment_methods__method_id %}
Primary key
{% enddocs %}

{% docs stg_deel_public__payment_methods__profile_id %}
References public.profile.id
{% enddocs %}

{% docs stg_deel_public__payment_methods__organization_id %}
References public.organizations.id
{% enddocs %}

{% docs stg_deel_public__payment_methods__verify_attempts %}
verification attempts on ach
{% enddocs %}

{% docs stg_deel_public__payment_methods__payment_method %}
type of payment method
{% enddocs %}

{% docs stg_deel_public__payment_methods__verification_status %}
Verification status
{% enddocs %}

{% docs stg_deel_public__payment_methods__is_active %}
true when this method is enabled
{% enddocs %}

{% docs stg_deel_public__payment_methods__is_default %}
Whether or not method is default
{% enddocs %}

{% docs stg_deel_public__payment_methods__is_cross_border %}
if the payment method is a cross border method
{% enddocs %}

{% docs stg_deel_public__payment_methods__payload %}
`SENSITIVE` extra data for this method, required when using 3rd party service to pay/withdraw
{% enddocs %}

{% docs stg_deel_public__payment_methods__refreshed_at %}
last time the method payload was refreshed
{% enddocs %}

{% docs stg_deel_public__payment_methods__created_at %}
Timestamp when the method record was created
{% enddocs %}

{% docs stg_deel_public__payment_methods__updated_at %}
Timestamp when the method record was last updated
{% enddocs %}

{% docs stg_deel_public__payment_methods__deleted_at %}
Timestamp when the method record was (soft) deleted
{% enddocs %}

{% docs stg_deel_public__payment_methods___fivetran_deleted %}
Whether or not the method record is deleted via Fivetran
{% enddocs %}

{% docs stg_deel_public__payment_methods___fivetran_synced %}
Timestamp when the method record was synced via Fivetran
{% enddocs %}


# stg_deel_public__employee_tax_document_approvals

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


# stg_deel_public__employee_tax_documents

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


# deel_public__employee_tax_document_packages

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

# deel_public__deel_public_users

{% docs deel_public_users__user_id %}
The id associated with a user's account which can contain more than a user profile id 
associated with it. This is only used in the back-end of the app
{% enddocs %}

{% docs deel_public_users__user_uuid %}
Front-end id used in the app for user accounts, that uniquely corresponds to a user_id 
which is used in the back-end
{% enddocs %}

{% docs deel_public_users__backup_email %}
The email address of the backup email for the user.
{% enddocs %}

{% docs deel_public_users__is_backup_email_verified %}
Boolean value to check if the backup email has been verified or not.
{% enddocs %}

{% docs deel_public_users__backup_email_verified_at %}
The exact timestamp at which the backup email has been verified.
{% enddocs %}

# stg_deel_public__profile

{% docs stg_deel_public__profile__profile_id %}
The id associated with one of the users' profiles which can only be associated 
with a single user_id. This id is only used in the back-end of the app
{% enddocs %}

{% docs stg_deel_public__profile__profile_uuid %}
Front-end id used in the app for user profiles, that uniquely corresponds to a profile_id 
which is used in the back-end
{% enddocs %}

{% docs stg_deel_public__profile__employee_external_id %}
reference to EMS employee id
{% enddocs %}

{% docs stg_deel_public__profile__user_id %}

{% enddocs %}

{% docs stg_deel_public__profile__team_id %}

{% enddocs %}

{% docs stg_deel_public__profile__last_team_id %}
last team user for login
{% enddocs %}

{% docs stg_deel_public__profile__last_organization_id %}

{% enddocs %}

{% docs stg_deel_public__profile__company_id %}

{% enddocs %}

{% docs stg_deel_public__profile__address_id %}

{% enddocs %}

{% docs stg_deel_public__profile__stripe_customer_id %}
for each profile we create a matching stripe user. this holds its customer id
{% enddocs %}

{% docs stg_deel_public__profile__stripe_gb_customer_id %}
for each profile we create a matching stripe user. this holds its customer id
{% enddocs %}

{% docs stg_deel_public__profile__pow_requirement_id %}

{% enddocs %}

{% docs stg_deel_public__profile__first_name %}
first name
{% enddocs %}

{% docs stg_deel_public__profile__middle_name %}
middle name
{% enddocs %}

{% docs stg_deel_public__profile__last_name %}
last name/ surname / family name
{% enddocs %}

{% docs stg_deel_public__profile__name_generated %}
This is a customer case statement to generate a name value from first_name, middle_name, and last_name.
{% enddocs %}

{% docs stg_deel_public__profile__name %}
generated full name
{% enddocs %}

{% docs stg_deel_public__profile__email %}
user email address (not being used anymore)
{% enddocs %}

{% docs stg_deel_public__profile__domain %}

{% enddocs %}

{% docs stg_deel_public__profile__domain_type %}

{% enddocs %}

{% docs stg_deel_public__profile__profile_type %}

{% enddocs %}

{% docs stg_deel_public__profile__pic_url %}
avatar url
{% enddocs %}

{% docs stg_deel_public__profile__phone_number %}
phone number
{% enddocs %}

{% docs stg_deel_public__profile__job_title %}

{% enddocs %}

{% docs stg_deel_public__profile__username %}
unique username to be used as slug for this profile
{% enddocs %}

{% docs stg_deel_public__profile__signature %}
default signature to use when signing new contracts
{% enddocs %}

{% docs stg_deel_public__profile__timezone %}
selected timezone of user, will be used for generated invoices
{% enddocs %}

{% docs stg_deel_public__profile__currency %}
default currency to use
{% enddocs %}

{% docs stg_deel_public__profile__citizen_country %}
citizen country
{% enddocs %}

{% docs stg_deel_public__profile__flags %}
misc flags
{% enddocs %}

{% docs stg_deel_public__profile__signature_url %}
image to use as signature
{% enddocs %}

{% docs stg_deel_public__profile__invitation_message %}
save custom invitation message to the user profile
{% enddocs %}

{% docs stg_deel_public__profile__advance_approval_type %}

{% enddocs %}

{% docs stg_deel_public__profile__current_onboarding_step %}
current step of a profile when onboarding
{% enddocs %}

{% docs stg_deel_public__profile__first_time_invoice_review_status %}

{% enddocs %}

{% docs stg_deel_public__profile__country %}
The user's country
{% enddocs %}

{% docs stg_deel_public__profile__kyc %}

{% enddocs %}

{% docs stg_deel_public__profile__age %}

{% enddocs %}

{% docs stg_deel_public__profile__age_bracket %}

{% enddocs %}

{% docs stg_deel_public__profile__age_bracket_year %}

{% enddocs %}

{% docs stg_deel_public__profile__residential_country %}

{% enddocs %}

{% docs stg_deel_public__profile__tax_residence_country %}

{% enddocs %}

{% docs stg_deel_public__profile__residential_province %}

{% enddocs %}

{% docs stg_deel_public__profile__city %}
The user's city
{% enddocs %}

{% docs stg_deel_public__profile__street %}

{% enddocs %}

{% docs stg_deel_public__profile__zip %}

{% enddocs %}

{% docs stg_deel_public__profile__legal_company_name %}

{% enddocs %}

{% docs stg_deel_public__profile__company_country %}

{% enddocs %}

{% docs stg_deel_public__profile__company_province %}

{% enddocs %}

{% docs stg_deel_public__profile__company_city %}

{% enddocs %}

{% docs stg_deel_public__profile__company_zip %}

{% enddocs %}

{% docs stg_deel_public__profile__company_street %}

{% enddocs %}

{% docs stg_deel_public__profile__company_timezone %}

{% enddocs %}

{% docs stg_deel_public__profile__company_type %}

{% enddocs %}

{% docs stg_deel_public__profile__company_tax_id %}

{% enddocs %}

{% docs stg_deel_public__profile__company_personal_citizen %}

{% enddocs %}

{% docs stg_deel_public__profile__company_personal_id_type %}

{% enddocs %}

{% docs stg_deel_public__profile__company_personal_id %}

{% enddocs %}

{% docs stg_deel_public__profile__deel_fee_percent %}
how much fees will this user pay to deel. this can be modified per user
{% enddocs %}

{% docs stg_deel_public__profile__is_eor %}

{% enddocs %}

{% docs stg_deel_public__profile__is_auto_withdraw_enabled %}
when true - we will automatically send money to this user when he is getting paid by a client, so he does not need to explicitly withdraw his funds
{% enddocs %}

{% docs stg_deel_public__profile__is_auto_pay_enabled %}
DEPRECATED, when true - we will automatically pay for client contracts 5 days before due
{% enddocs %}

{% docs stg_deel_public__profile__is_own_shareholder %}

{% enddocs %}

{% docs stg_deel_public__profile__has_auto_approve_withdrawal %}
auto withdrawal approval / payout rules will run for this user''s withdrawals
{% enddocs %}

{% docs stg_deel_public__profile__is_compliance_review_confirmed %}
indicates if the profile has been reviewed by compliance team and approved/rejected
{% enddocs %}

{% docs stg_deel_public__profile__is_employee %}

{% enddocs %}

{% docs stg_deel_public__profile__has_company %}
The user has an associated company; ie the column 'company' in source data is not null
{% enddocs %}

{% docs stg_deel_public__profile__is_hris_beta_flag %}

{% enddocs %}

{% docs stg_deel_public__profile__current_onboarding_step_date %}
date of current step
{% enddocs %}

{% docs stg_deel_public__profile__birth_date %}
date of birth
{% enddocs %}

{% docs stg_deel_public__profile__pow_expiration_date %}

{% enddocs %}

{% docs stg_deel_public__profile__last_login %}
timestamp of last login attempt
{% enddocs %}

{% docs stg_deel_public__profile__created_at %}

{% enddocs %}

{% docs stg_deel_public__profile__updated_at %}

{% enddocs %}

{% docs stg_deel_public__profile__archived_at %}

{% enddocs %}

{% docs stg_deel_public__profile__dashboard %}
contains dashboard settings
{% enddocs %}

{% docs stg_deel_public__profile__company_data %}
json with company info (legal name, address etc)
{% enddocs %}

{% docs stg_deel_public__profile__data %}
extra data not requiring indexing
{% enddocs %}

# stg_deel_public__organization_profiles

{% docs deel_public__organization_profiles__team_role_latest %}
Dimension that identifies the team role assigned to an user profile based on the latest role held
{% enddocs %}

{% docs deel_public__organization_profiles__org_role_latest %}
Dimension that identifies the organization role assigned to an user profile based on the latest role held (both 'Normal' and 'Organization_Admin' items)
{% enddocs %}

# stg_deel_public_tax_form_summaries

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

{% docs deel_public_tax_form_summaries__status %}
Status of tax form, NONEXISTING if was not filled at all, EXPIRED existing form is not updated to current year, SUBMITTED created or updated to current year
{% enddocs %}

{% docs deel_public_tax_form_summaries__is_shielded %}
Flags if if any of contracts under tax form is shielded
{% enddocs %}

# stg_deel_public_tax_forms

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


# stg_deel_public_tax_form_1099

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


# stg_deel_public_shield_msa_data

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


# stg_deel_public__shield_sow

{% docs deel_public_shield_sow__shield_sow_id %}
Id of the Shield SOW (i.e. Statement Of Work)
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


# stg_deel_public__background_checks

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

{% docs deel_public_background_checks__requested_check %}
what type of check will be performed
{% enddocs %}

{% docs deel_public_background_checks__candidate_country %}
the candidates country
{% enddocs %}

{% docs deel_public_background_checks__invoicing_legal_entity_id %}
id for the requesting legal entity
{% enddocs %}


# stg_deel_public__shield_agreements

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


# stg_deel_public__shield_approvals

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

{% docs deel_public_shield_approvals__wav_review %}
If the wav needs review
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


# stg_deel_public__shielded_contract_refund_methods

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


# stg_deel_public__shield_deposit_refunds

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

{% docs deel_public__shield_deposit_refunds__refund_status %}
refund status; pending or paid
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




# stg_deel_public__wework_access

{% docs deel_public_wework_access__wework_id %}
primary key id of the custom field
{% enddocs %}

{% docs deel_public_wework_access__status %}
WeWork access status
{% enddocs %}

{% docs deel_public_wework_access__jira_ticket_key %}
Related Jira ticket key
{% enddocs %}

{% docs deel_public_wework_access__jira_ticket_type %}
WeWork access request Jira ticket type
{% enddocs %}

{% docs deel_public_wework_access__activated_at %}
Date when the wework access was activated
{% enddocs %}

{% docs deel_public_wework_access__created_at %}
Date when the WeWork access was created
{% enddocs %}

{% docs deel_public_wework_access__contract_id %}
ID of the contract connected to the WeWork access
{% enddocs %}

{% docs deel_public_wework_access__updated_at %}
Date when the wework access was activated
{% enddocs %}

{% docs deel_public_wework_access__cancelled_at %}
Date when the wework access was cancelled
{% enddocs %}

{% docs deel_public_wework_access__cancellation_scheduled_at %}
Date of scheduled cancellation of wework access
{% enddocs %}


# stg_deel_public__wait_list_subscriptions

{% docs deel_public__wait_list_subscriptions__wait_list_event_id %}
the id of the wait list event - every row is one answer of the wait list feature in the app
{% enddocs %}

{% docs deel_public__wait_list_subscriptions__feature %}
which feature the event is for - mobility or mobility_waitlisted
{% enddocs %}

{% docs deel_public__wait_list_subscriptions__profile_id %}
the profile_id which filled the form and answered the questions
{% enddocs %}

{% docs deel_public__wait_list_subscriptions__created_at %}
the creation timestamp - when the form was submitted
{% enddocs %}

{% docs deel_public__wait_list_subscriptions__question_1_visa_needed_country %}
the answer of the first question in the form - Which country do you need a visa for?
{% enddocs %}

{% docs deel_public__wait_list_subscriptions__question_2_has_entity_in_country %}
the answer of the first question in the form - Do you already have an entity there?
{% enddocs %}

{% docs deel_public__wait_list_subscriptions__question_3_number_of_people_for_visas %}
the answer of the first question in the form - Approximately how many employees do you need visas for?
{% enddocs %}

{% docs deel_public__wait_list_subscriptions__data %}
semi-structured JSON data with the answers of all the questions
{% enddocs %}

{% docs deel_public__wait_list_subscriptions__updated_at %}
the timestamp of updating the records - currently for this feature there is no updating of records, but the devs created it this way to be futureproof is the need arises.
{% enddocs %}


# stg_deel_public__share_authorizations

{% docs stg_deel_public__share_authorizations__share_authorization_id %}
Primary Key.
{% enddocs %}

{% docs stg_deel_public__share_authorizations__resource_id %}
The ID of the resource to share, the referenced data structure is defined by the resource_type, since it's a polymorphic relation no database foreign keys are enforced.
{% enddocs %}

{% docs stg_deel_public__share_authorizations__created_by_profile_id %}
The profile ID of the user who shared the resource.
{% enddocs %}

{% docs stg_deel_public__share_authorizations__oid %}
Encoded id of the record.
{% enddocs %}

{% docs stg_deel_public__share_authorizations__resource_type %}
The resource type, supports any custom type which makes the authorization reusable for any deel resource that needs to be shared with guests.
{% enddocs %}

{% docs stg_deel_public__share_authorizations__is_revoked %}
Boolean to indicate if this token access was revoked or not by the user who shared the resource.
{% enddocs %}

{% docs stg_deel_public__share_authorizations__created_at %}
Timestamp when the share authorization record was created
{% enddocs %}

{% docs stg_deel_public__share_authorizations__updated_at %}
Timestamp when the share authorization record was last updated
{% enddocs %}

{% docs stg_deel_public__share_authorizations__expired_at %}
The date when the access token expires, usually is never null however the expired at is set after the share access is created because the share authorization ID is needed to generate the authorization token.
{% enddocs %}

{% docs stg_deel_public__share_authorizations__revoked_at %}
The date when the access token was revoked.
{% enddocs %}


# stg_deel_public_shareholders

{% docs deel_public_shareholders__shareholder_id %}
The shareholder unique identifier
{% enddocs %}

{% docs deel_public_shareholders__company_id %}
Id of the shareholders company
{% enddocs %}

{% docs deel_public_shareholders__parent_shareholder_id %}
Id of the shareholders parent
{% enddocs %}

{% docs deel_public_shareholders__identity_profile_id %}
Id of the identity profile
{% enddocs %}

{% docs deel_public_shareholders__name %}
Shareholder Name
{% enddocs %}

{% docs deel_public_shareholders__type %}
Shareholder Name
{% enddocs %}

{% docs deel_public_shareholders__kyc_status %}
Verification status for this shareholder
{% enddocs %}

{% docs deel_public_shareholders__percentage %}
Percentage of shares from the company the shareholder owns
{% enddocs %}

{% docs deel_public_shareholders__is_verified %}
Has the shareholder been verified by the fincrime team
{% enddocs %}

{% docs deel_public_shareholders__is_blocked %}
Has the shareholder been blocked from the platform
{% enddocs %}

{% docs deel_public_shareholders__has_entity %}
Does the shareholder have an entity that owns the shares
{% enddocs %}

# stg_deel_public__service_reports

{% docs stg_deel_public_service_reports__servicereports_id %}
Primary key - unique id of the service report
{% enddocs %}

{% docs stg_deel_public_service_reports__profile_id %}
ID of the profile
{% enddocs %}

{% docs stg_deel_public_service_reports__period_id %}
Represent period of report Jun2020 for example
{% enddocs %}

{% docs stg_deel_public_service_reports__equipment_id %}
ID of the equipment
{% enddocs %}

{% docs stg_deel_public_service_reports__contract_id %}
ID of the contract
{% enddocs %}

{% docs stg_deel_public_service_reports__organization_id %}
ID of the organization
{% enddocs %}

{% docs stg_deel_public_service_reports__invoice_id %}
ID of the invoice
{% enddocs %}

{% docs stg_deel_public_service_reports__team_id %}
ID of the team
{% enddocs %}

{% docs stg_deel_public_service_reports__dpa_agreement_id %}
ID od the dpa agreement
{% enddocs %}

{% docs stg_deel_public_service_reports__created_at %}
Timestamp when the service report record is created
{% enddocs %}

{% docs stg_deel_public_service_reports__deleted_at %}
Timestamp when the service report record is deleted
{% enddocs %}

{% docs stg_deel_public_service_reports__guarantee_id %}
ID of the guarantee
{% enddocs %}


# stg_deel_public__payment_child_invoices

{% docs payment_child_invoices__payment_child_invoice_id %}
Surrogate key created from root_invoice_id and child_invoice_id.
{% enddocs %}

{% docs payment_child_invoices__root_invoice_id %}
The ID of the root invoice.
{% enddocs %}

{% docs payment_child_invoices__child_invoice_id %}
The ID of the child invoice, it's possible the related root invoice of a paid child invoice is pending meaning it was a quote that was never paid, in these cases please use the root_invoice_id relation in the invoice table to know the final relation.
{% enddocs %}

{% docs payment_child_invoices__amount %}
The original amount the child invoice had when the root invoice was created, used to validate the invoices amount don't change in the middle of the mass pay flow.
{% enddocs %}

{% docs payment_child_invoices__currency %}
The original currency the child invoice had when the root invoice was created, used to validate the invoices currency don't change in the middle of the mass pay flow.
{% enddocs %}


# stg_deel_public__organization_events

{% docs stg_deel_public__organization_events__event_id %}
primary key id of the event
{% enddocs %}

{% docs stg_deel_public__organization_events__organization_id %}
the id of the organization - key for joins to other tables
{% enddocs %}

{% docs stg_deel_public__organization_events__onboarding_step %}
the name of the completed onboarding step. This column refers only to events from type ONBOARDING_STEP_COMPLETED
{% enddocs %}

{% docs stg_deel_public__organization_events__onboarding_step_completed_by_profile_id %}
the profile_id which completed the step. This column refers only to events from type ONBOARDING_STEP_COMPLETED
{% enddocs %}

{% docs stg_deel_public__organization_events__event_type %}
the type of the event. This column defines the different events recorded in this table.
{% enddocs %}

{% docs stg_deel_public__organization_events__profile_id %}
the profile_id associated with the event. For some events we have more profile_id's in the PAYLOAD
{% enddocs %}

{% docs stg_deel_public__organization_events__payload %}
all the additonal data coming with the event. Its a semi-structured JSON format.
{% enddocs %}

{% docs stg_deel_public__organization_events__created_at %}
the timestamp on which the event was created.
{% enddocs %}


# stg_deel_public__hris_profile_custom_fields

{% docs deel_public_hris_profile_custom_fields__custom_field_id %}
related key to custom field table
{% enddocs %}

{% docs deel_public_hris_profile_custom_fields__hris_profile_id %}
related key to hris profile table
{% enddocs %}

{% docs deel_public_hris_profile_custom_fields__value %}
Input value
{% enddocs %}

{% docs deel_public_hris_profile_custom_fields__raw_value %}
Raw input value
{% enddocs %}

{% docs deel_public_hris_profile_custom_fields__created_at %}
Timestamp for record creation
{% enddocs %}

{% docs deel_public_hris_profile_custom_fields__updated_at %}
Timestamp for record last update
{% enddocs %}


# stg_deel_public__hofy_equipment

{% docs deel_public_hofy_equipment__hofy_equipment_id %}
ID of the Hofy equipment
{% enddocs %}

{% docs deel_public_hofy_equipment__assignment_id %}
Assignment id for equipment that has already been requested from Hofy.
{% enddocs %}

{% docs deel_public_hofy_equipment__variant_id %}
Hofy equipment id
{% enddocs %}

{% docs deel_public_hofy_equipment__contract_id %}
ID of the contract connected to the Hofy equipment
{% enddocs %}

{% docs deel_public_hofy_equipment__rental_term %}
Equipment rental term
{% enddocs %}

{% docs deel_public_hofy_equipment__brand %}
Brand of the product
{% enddocs %}

{% docs deel_public_hofy_equipment__product_name %}
Name of the product
{% enddocs %}

{% docs deel_public_hofy_equipment__category %}
Product category
{% enddocs %}

{% docs deel_public_hofy_equipment__status %}
Hofy equipment status
{% enddocs %}

{% docs deel_public_hofy_equipment__monthly_invoicing_start_date %}
Date when the monthly invoicing for the Hofy equipment was started
{% enddocs %}

{% docs deel_public_hofy_equipment__created_at %}
Date when the Hofy equipment record was created
{% enddocs %}

{% docs deel_public_hofy_equipment__updated_at %}
Date when the Hofy equipment record was updated
{% enddocs %}

{% docs deel_public_hofy_equipment__collection_requested_at %}
Date when the request to collect the Hofy equipment was requested
{% enddocs %}

{% docs deel_public_hofy_equipment__collection_delivered_at %}
Date when the Hofy equipment was delivered
{% enddocs %}


# stg_deel_public__equipment_contracts

{% docs deel_public_equipment_contracts__equipment_contract_id %}
Id of provided equipment contract
{% enddocs %}

{% docs deel_public_equipment_contracts__client_id %}
Client signature
{% enddocs %}

{% docs deel_public_equipment_contracts__contract_id %}
Id of the contract
{% enddocs %}

{% docs deel_public_equipment_contracts__contractor_id %}
Id of the contractor
{% enddocs %}

{% docs deel_public_equipment_contracts__root_id %}
Id of the root
{% enddocs %}

{% docs deel_public_equipment_contracts__hris_profile_id %}
HRIS profile id of the worker
{% enddocs %}

{% docs deel_public_equipment_contracts__organization_id %}
FK of organization
{% enddocs %}

{% docs deel_public_equipment_contracts__public_id %}
System public id
{% enddocs %}

{% docs deel_public_equipment_contracts__status %}
Status of the contract related to the provided equipment
{% enddocs %}

{% docs deel_public_equipment_contracts__type %}
Type of the equipment agreement
{% enddocs %}

{% docs deel_public_equipment_contracts__client_signature %}
Signature of the client
{% enddocs %}

{% docs deel_public_equipment_contracts__worker_signature %}
Signature of the worker
{% enddocs %}

{% docs deel_public_equipment_contracts__notes %}
Notes related to equipment contracts
{% enddocs %}

{% docs deel_public_equipment_contracts__contract_version %}
Version of the contract
{% enddocs %}

{% docs deel_public_equipment_contracts__is_active %}
Boolean showing whether the equipment agreement is active
{% enddocs %}

{% docs deel_public_equipment_contracts__was_initial_email_sent %}
If the first notification after the real contract being active was sent
{% enddocs %}

{% docs deel_public_equipment_contracts__client_signed_at %}
Timestamp of when the client signs
{% enddocs %}

{% docs deel_public_equipment_contracts__contractor_signed_at %}
Timestamp of when the worker signs
{% enddocs %}

{% docs deel_public_equipment_contracts__effective_date %}
The date when the agreement becomes effective
{% enddocs %}

{% docs deel_public_equipment_contracts__completed_at %}
The completion date of the agreement
{% enddocs %}

{% docs deel_public_equipment_contracts__created_at %}
Timestamp of provided equipment contract creation
{% enddocs %}

{% docs deel_public_equipment_contracts__updated_at %}
Timestamp of provided equipment contract creation
{% enddocs %}

# stg_deel_public__eor_contract_hiring_objectives

{% docs stg_deel_public__eor_contract_hiring_objectives__contract_hiring_objective_id %}
ID of the hiring objective related to the EOR contract
{% enddocs %}

{% docs stg_deel_public__eor_contract_hiring_objectives__eor_contract_id %}
ID related to the EOR contract.
{% enddocs %}

{% docs stg_deel_public__eor_contract_hiring_objectives__hiring_objective %}
Reason for hiring the given EOR contract
{% enddocs %}

{% docs stg_deel_public__eor_contract_hiring_objectives__hiring_objective_details %}
Extended details on the reason for hiring the given EOR contract (nullable field)
{% enddocs %}

# stg_deel_public__ic_contract_hiring_objectives

{% docs stg_deel_public__ic_contract_hiring_objectives__contract_hiring_objective_id %}
ID of the hiring objective related to the IC contract
{% enddocs %}

{% docs stg_deel_public__ic_contract_hiring_objectives__ic_contract_id %}
ID related to the IC contract.
{% enddocs %}

{% docs stg_deel_public__ic_contract_hiring_objectives__hiring_objective %}
Reason for hiring the given IC contract
{% enddocs %}

{% docs stg_deel_public__ic_contract_hiring_objectives__hiring_objective_details %}
Extended details on the reason for hiring the given IC contract (nullable field)
{% enddocs %}


# stg_deel_public__eor_country_data

{% docs stg_deel_public__eor_country_data__country_data_id %}
primary key id of the country
{% enddocs %}

{% docs stg_deel_public__eor_country_data__country_code %}
ISO 2 alpha country code
{% enddocs %}

{% docs stg_deel_public__eor_country_data__is_foreign_currency_allowed %}
Whether clients are able to create contracts using different currency to local currency
{% enddocs %}

{% docs stg_deel_public__eor_country_data__foreign_currency_management_fee_usd %}
Deel Management fee for foreign currency EOR contracts in USD
{% enddocs %}

{% docs stg_deel_public__eor_country_data__is_foreign_currency_management_fee_required %}
Whether foreign currency fee is required
{% enddocs %}

{% docs stg_deel_public__eor_country_data__is_ea_wet_ink_signature_required %}
Whether a wet ink signature is required on contracts in the country
{% enddocs %}

{% docs stg_deel_public__eor_country_data__is_incentive_plan_allowed %}
Flag indicating whether or not incentive plan is allowed
{% enddocs %}

# stg_deel_public__employement_cost_countries

{% docs stg_deel_public__employement_cost_countries__country_id %}
primary key id of the country
{% enddocs %}

{% docs stg_deel_public__employement_cost_countries__country_code %}
alpha 2 country code
{% enddocs %}

{% docs stg_deel_public__employement_cost_countries__supports_automatic_quote_generation %}
whether the country supports automated quote generation
{% enddocs %}

{% docs stg_deel_public__employement_cost_countries__additional_data %}
additional information regarding capabilities in the given country json
{% enddocs %}

{% docs stg_deel_public__employement_cost_countries__is_published %}
whether the country supports employement cost calculator
{% enddocs %}

{% docs stg_deel_public__employement_cost_countries__created_at %}
timestamp of when the row was created
{% enddocs %}

{% docs stg_deel_public__employement_cost_countries__updated_at %}
timestamp of when the row was updated
{% enddocs %}


# stg_deel_public__employee_document_data

{% docs stg_deel_public__employee_document_data__document_id %}
primary key id of the document
{% enddocs %}

{% docs stg_deel_public__employee_document_data__contract_requirement_id %}
Identifier of the contract requirement
{% enddocs %}

{% docs stg_deel_public__employee_document_data__profile_id %}
Identifier of the profile/user
{% enddocs %}

{% docs stg_deel_public__employee_document_data__created_at %}
Timestamp of when the row was created
{% enddocs %}

{% docs stg_deel_public__employee_document_data__updated_at %}
Timestamp of when the row was updated
{% enddocs %}

{% docs stg_deel_public__employee_document_data__metadata %}
Document metadata
{% enddocs %}


# stg_deel_public__dpa_agreements

{% docs deel_public_dpa_agreements__dpa_agreement_id %}
Id of the dpa agreement
{% enddocs %}

{% docs deel_public_dpa_agreements__client_id %}
Id of the client
{% enddocs %}

{% docs deel_public_dpa_agreements__contract_id %}
Id of the contract
{% enddocs %}

{% docs deel_public_dpa_agreements__contractor_id %}
Id of the contractor
{% enddocs %}

{% docs deel_public_dpa_agreements__client_legal_entity_id %}
Reference to the Client Legal Entity
{% enddocs %}

{% docs deel_public_dpa_agreements__status %}
Status of the dpa agreements
{% enddocs %}

{% docs deel_public_dpa_agreements__idemnification_clause %}
Idemnification_clause
{% enddocs %}

{% docs deel_public_dpa_agreements__client_role %}
Role of the client
{% enddocs %}

{% docs deel_public_dpa_agreements__client_signature %}
Signature of the client
{% enddocs %}

{% docs deel_public_dpa_agreements__contractor_signature %}
Signature of the contractor
{% enddocs %}

{% docs deel_public_dpa_agreements__rejection_reason %}
Reason of rejecting the dpa agreement
{% enddocs %}

{% docs deel_public_dpa_agreements__version %}
Determines the version of DPA agreement
{% enddocs %}

{% docs deel_public_dpa_agreements__last_reminded_to_sign_at %}
Last Timestamp to send the reminder to sign
{% enddocs %}

{% docs deel_public_dpa_agreements__client_signed_at %}
Timestamp of when the client signs
{% enddocs %}

{% docs deel_public_dpa_agreements__contractor_signed_at %}
Timestamp of when the contactor signs
{% enddocs %}

{% docs deel_public_dpa_agreements__rejected_at %}
Timestamp of rejecting the dpa agreement
{% enddocs %}

{% docs deel_public_dpa_agreements__created_at %}
Timestamp of dpa agreement creation
{% enddocs %}

{% docs deel_public_dpa_agreements__updated_at %}
Timestamp of dpa agreement update
{% enddocs %}


# stg_deel_public__custom_fields_countries

{% docs deel_public__custom_fields_countries__custom_field_id %}
Related key to custom field table
{% enddocs %}

{% docs deel_public__custom_fields_countries__country_code %}
2 digit VAT country code
{% enddocs %}

{% docs deel_public__custom_fields_countries__created_at %}
Timestamp when record was created
{% enddocs %}

{% docs deel_public__custom_fields_countries__updated_at %}
Timestamp when record was last updated
{% enddocs %}


# stg_deel_public__custom_fields

{% docs deel_public_custom_fields__custom_field_id %}
primary key id of the custom field
{% enddocs %}

{% docs deel_public_custom_fields__team_id %}
Related id to team table
{% enddocs %}

{% docs deel_public_custom_fields__organization_id %}
Related id to organization table
{% enddocs %}

{% docs deel_public_custom_fields__name %}
Name of the custom field
{% enddocs %}

{% docs deel_public_custom_fields__type %}
Type of custom field
{% enddocs %}

{% docs deel_public_custom_fields__filed_values %}
Value in field
{% enddocs %}

{% docs deel_public_custom_fields__created_at %}
Timestamp that record was created
{% enddocs %}

{% docs deel_public_custom_fields__updated_at %}
Timestamp when record was last updated
{% enddocs %}



# stg_deel_public__contractor_files

{% docs deel_public_contractor_files__file_id %}
primary key id of the contractor file
{% enddocs %}

{% docs deel_public_contractor_files__profile_id %}
TO DO
{% enddocs %}

{% docs deel_public_contractor_files__requirement_id %}
TO DO
{% enddocs %}

{% docs deel_public_contractor_files__file_name %}
TO DO
{% enddocs %}

{% docs deel_public_contractor_files__file_names %}
TO DO
{% enddocs %}

{% docs deel_public_contractor_files__status %}
TO DO
{% enddocs %}

{% docs deel_public_contractor_files__rejection_reason %}
TO DO
{% enddocs %}

{% docs deel_public_contractor_files__update_notes %}
TO DO
{% enddocs %}

{% docs deel_public_contractor_files__source %}
TO DO
{% enddocs %}

{% docs deel_public_contractor_files__document_type %}
TO DO
{% enddocs %}

{% docs deel_public_contractor_files__created_at %}
TO DO
{% enddocs %}

{% docs deel_public_contractor_files__updated_at %}
TO DO
{% enddocs %}

# stg_deel_public__contract

{% docs stg_deel_public__contract__client_legal_entity_id %}
Client legal entity ID
{% enddocs %}

{% docs stg_deel_public__contract__client_profile_id %}
Client profile ID
{% enddocs %}

{% docs stg_deel_public__contract__contract_id %}
Numerical contract D from Deel platform
{% enddocs %}

{% docs stg_deel_public__contract__contract_oid %}
Hashed ID for the contract, used on Deel Platform.
{% enddocs %}

{% docs stg_deel_public__contract__contractor_profile_id %}
Contractor profile ID
{% enddocs %}

{% docs stg_deel_public__contract__creator_profile_id %}
Contract creator profile ID
{% enddocs %}

{% docs stg_deel_public__contract__custom_template_id %}
Id of the custom agreement used to create the contract
{% enddocs %}

{% docs stg_deel_public__contract__eor_team_id %}
EOR Team ID
{% enddocs %}

{% docs stg_deel_public__contract__hris_profile_id %}
Reference to profile on hris_profiles table
{% enddocs %}

{% docs stg_deel_public__contract__job_title_id %}
Job title ID
{% enddocs %}

{% docs stg_deel_public__contract__seniority_id %}
Seniority ID
{% enddocs %}

{% docs stg_deel_public__contract__team_id %}
Team ID
{% enddocs %}

{% docs stg_deel_public__contract__template_id %}
Contract template ID
{% enddocs %}

{% docs stg_deel_public__contract__admin_dash_link %}
Contract admin dashboard link
{% enddocs %}

{% docs stg_deel_public__contract__approves %}
Number of approves required
{% enddocs %}

{% docs stg_deel_public__contract__attachment %}
Contract attachments
{% enddocs %}

{% docs stg_deel_public__contract__client_signature %}
Client signature
{% enddocs %}

{% docs stg_deel_public__contract__contract_type %}
Type of contract (payg tasks, time based, etc.)
{% enddocs %}

{% docs stg_deel_public__contract__contract_type_group %}
Shows the type of contract. There are 3 main contract types deel has;
1. IC
    a. Pay as you go: pay_as_you_go_time_based, payg_tasks
    b. Fixed-term contract: ongoing_time_based
    c. Milestone: payg_milestones
2. EOR: eor
3. Direct Employee
    a. GP: global_payroll
    b. HRIS: hris_direct_employee
    C. CMOD: contractor_outside_deel
4. PEO: peo 
{% enddocs %}

{% docs stg_deel_public__contract__contract_type_main %}
Main contract type:
1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
2. EOR
3. GP
4. HRIS
5. PEO
6. CMOD
{% enddocs %}

{% docs stg_deel_public__contract__contractor_signature %}
Contractor signature
{% enddocs %}

{% docs stg_deel_public__contract__country %}
Contract country
{% enddocs %}

{% docs stg_deel_public__contract__country_specific_check_items_done %}
Boolean flag to identify if contract has completed country specific items
{% enddocs %}

{% docs stg_deel_public__contract__currency %}
Payment currency of the contract
{% enddocs %}

{% docs stg_deel_public__contract__data %}
extra data not requiring indexing
{% enddocs %}

{% docs stg_deel_public__contract__days_to_start %}
Days until contract start date
{% enddocs %}

{% docs stg_deel_public__contract__days_to_start_bucket %}
Distribution bucket for days until contract start date
{% enddocs %}

{% docs stg_deel_public__contract__description %}
Contract description
{% enddocs %}

{% docs stg_deel_public__contract__first_sign %}
First party to sign contract (client/contractor)
{% enddocs %}

{% docs stg_deel_public__contract__gender %}
{% enddocs %}

{% docs stg_deel_public__contract__has_required_docs %}
{% enddocs %}

{% docs stg_deel_public__contract__invited_client_email %}
Client email when sending invitation
{% enddocs %}

{% docs stg_deel_public__contract__invited_contractor_email %}
Contractor email when sending invitation
{% enddocs %}

{% docs stg_deel_public__contract__is_active_now %}
Boolean flag to identify if contract is currently active
{% enddocs %}

{% docs stg_deel_public__contract__is_contractor_invited %}
Boolean flag to identify if contractor invitation has been sent
{% enddocs %}

{% docs stg_deel_public__contract__is_main_income %}
Boolean flag to identify if contract is main income of contractor.
{% enddocs %}

{% docs stg_deel_public__contract__job_title_name %}
Name of the contract's job title
{% enddocs %}

{% docs stg_deel_public__contract__may_have_equity %}
Boolean flag to identify if contract could have equity
{% enddocs %}

{% docs stg_deel_public__contract__name %}
Contract(or) Name
{% enddocs %}

{% docs stg_deel_public__contract__national_register_number %}
{% enddocs %}

{% docs stg_deel_public__contract__note %}
Note attached to contract
{% enddocs %}

{% docs stg_deel_public__contract__pdf %}
Contract PDF
{% enddocs %}

{% docs stg_deel_public__contract__special_clause %}
Special Clauses description
{% enddocs %}

{% docs stg_deel_public__contract__state %}
Country state (location) of the contract
{% enddocs %}

{% docs stg_deel_public__contract__status %}

Current contract status. One of the following values: 

| status                        | description                                |
|-------------------------------|--------------------------------------------|
| new                           | Contract is new                            |
| onboarding                    | Contract is onboarding                     |
| under_review                  | Contract is under review                   |
| processing_payment            | Contract is processing payment             |
| in_progress                   | Contract is in progress                    |
| awaiting_deposit_payment      | Contract is awaiting deposit payment       |
| waiting_for_employee_contract | Contract is waiting for employee contract  |
| waiting_for_client_payment    | Contract is waiting for client payment     |
| waiting_for_eor_sign          | Contract is waiting for EOR signature      |
| waiting_for_contractor_sign   | Contract is waiting for contractor sign    |
| waiting_for_employee_sign     | Contract is waiting for employee signature |
| waiting_for_client_sign       | Contract is waiting for client signature   |
| completed                     | Contract is completed                      |
| user_cancelled                | Contract has been cancelled by the user    |
| rejected                      | Contract has been rejected                 |

{% enddocs %}

{% docs stg_deel_public__contract__termination_notice_days %}
Amount of days for notice before termination
{% enddocs %}

{% docs stg_deel_public__contract__termination_notice_days_group %}
Bucket for which the contract's termination notice days fits into
{% enddocs %}

{% docs stg_deel_public__contract__time_to_countersign %}
Time elapsed to countersign contract
{% enddocs %}

{% docs stg_deel_public__contract__timezone %}
Contract timezone
{% enddocs %}

{% docs stg_deel_public__contract__who_reports %}
Flag to identify who is allowed to submit work
{% enddocs %}

{% docs stg_deel_public__contract__withholding_tax_percentage %}
Withholding tax rate for the contract
{% enddocs %}

{% docs stg_deel_public__contract__additional_information_reviewed_at %}
Date when additional information was reviewed
{% enddocs %}

{% docs stg_deel_public__contract__client_signed_at %}
Client signature date
{% enddocs %}

{% docs stg_deel_public__contract__completed_at %}
Date of (actual) contract completion
{% enddocs %}

{% docs stg_deel_public__contract__completion_date %}
Date of (estimated) contract completion
{% enddocs %}

{% docs stg_deel_public__contract__contractor_signed_at %}
Contractor signature date
{% enddocs %}

{% docs stg_deel_public__contract__created_at %}
Contract creation timestamp
{% enddocs %}

{% docs stg_deel_public__contract__effective_date %}
Date when contract becomes effective (start date)
{% enddocs %}

{% docs stg_deel_public__contract__initial_effective_date %}
The start date when the contract was first signed
{% enddocs %}

{% docs stg_deel_public__contract__signed_completion_date %}
Contract completion date, signed
{% enddocs %}

{% docs stg_deel_public__contract__updated_at %}
Contract update date
{% enddocs %}

{% docs stg_deel_public__contract__is_paid_outside_of_deel %}
Boolean flag to indicate that contractor is paid through external payment provider
{% enddocs %}

# stg_deel_public__contract_custom_fields

{% docs deel_public_contract_custom_fields__contract_id %}
Related id to contract id
{% enddocs %}

{% docs deel_public_contract_custom_fields__custom_field_id %}
Related id to custom field table
{% enddocs %}

{% docs deel_public_contract_custom_fields__old_custom_field_id %}
Old custom field id
{% enddocs %}

{% docs deel_public_contract_custom_fields__value %}
Field value
{% enddocs %}

{% docs deel_public_contract_custom_fields__created_at %}
Timestamp when record was created
{% enddocs %}

{% docs deel_public_contract_custom_fields__updated_at %}
Timestamp when record was last updated
{% enddocs %}

{% docs deel_public_contract_custom_fields__deleted_at %}
Timestamp when record was deleted
{% enddocs %}


# stg_deel_public__hris_profiles

{% docs deel_public_hris_profiles__hris_profile_id %}
Primary key for each record
{% enddocs %}

{% docs deel_public_hris_profiles__oid %}
Oid for each profile
{% enddocs %}

{% docs deel_public_hris_profiles__organization_id %}
Related id to organization table
{% enddocs %}

{% docs deel_public_hris_profiles__user_id %}
User id to profile table
{% enddocs %}

{% docs deel_public_hris_profiles__first_name %}
First name of user
{% enddocs %}

{% docs deel_public_hris_profiles__middle_name %}
Middle name of user
{% enddocs %}

{% docs deel_public_hris_profiles__last_name %}
Last name of user
{% enddocs %}

{% docs deel_public_hris_profiles__country %}
Country of user
{% enddocs %}

{% docs deel_public_hris_profiles__state %}
User state
{% enddocs %}

{% docs deel_public_hris_profiles__email %}
User email
{% enddocs %}

{% docs deel_public_hris_profiles__work_email %}
User work email
{% enddocs %}

{% docs deel_public_hris_profiles__nationality %}
User nationality
{% enddocs %}

{% docs deel_public_hris_profiles__slack_user_id %}
User slack id
{% enddocs %}

{% docs deel_public_hris_profiles__created_at %}
Timestamp when record was created
{% enddocs %}

{% docs deel_public_hris_profiles__updated_at %}
Timestamp when record was last updated
{% enddocs %}

{% docs deel_public_hris_profiles__start_date %}
Date of employee start
{% enddocs %}


# stg_deel_public__eor_contracts

{% docs deel_public_eor_contracts__eor_contract_id %}
Primary key for eor contract
{% enddocs %}

{% docs deel_public_eor_contracts__employee_contract_id %}
Link to contracts table for contract between EOR entity (usually Deel) and employee.
Can be joined to contract_id where contract_type = 'employee'.
{% enddocs %}

{% docs deel_public_eor_contracts__employee_profile_id %}
Link to profile table
{% enddocs %}

{% docs deel_public_eor_contracts__health_plan_id %}
Link to healthplan table
{% enddocs %}

{% docs deel_public_eor_contracts__contract_id %}
Link to contracts table for contract between EOR entity (usually Deel) and client. 
Can be joined to contract_id where contract_type = 'eor'.
{% enddocs %}

{% docs deel_public_eor_contracts__eor_id %}
Link to eors table
{% enddocs %}

{% docs deel_public_eor_contracts__refund_method_id %}
Link to refund method table
{% enddocs %}

{% docs deel_public_eor_contracts__resignation_letter_template_id %}
Link to profile table
{% enddocs %}

{% docs deel_public_eor_contracts__quote_requested_at %}
Date quote was requested
{% enddocs %}

{% docs deel_public_eor_contracts__quote_responded_at %}
Date quote was responded to
{% enddocs %}

{% docs deel_public_eor_contracts__start_date %}
Start date of the eor contracts
{% enddocs %}

{% docs deel_public_eor_contracts__exclusivity_end %}
End date of exclusivity with deel (1 free employee for a year), if applicable
{% enddocs %}

{% docs deel_public_eor_contracts__eor_employment_country %}
Country of employment
{% enddocs %}

{% docs deel_public_eor_contracts__employment_state %}
State of employment
{% enddocs %}

{% docs deel_public_eor_contracts__first_month_employer_cost %}
Initial cost to client
{% enddocs %}

{% docs deel_public_eor_contracts__first_month_salary %}
Initial salary amount for the first month
{% enddocs %}

{% docs deel_public_eor_contracts__signing_bonus %}
Signing bonus
{% enddocs %}

{% docs deel_public_eor_contracts__deposit_months %}
Months of salary held as deposit
{% enddocs %}

{% docs deel_public_eor_contracts__has_work_visa %}
Does the employee have a work visa
{% enddocs %}

{% docs deel_public_eor_contracts__was_migrated_to_gp %}
Flag indicating if EOR contracts was migrated to Global Payroll
{% enddocs %}

{% docs deel_public_eor_contracts__quote %}
Name of quote pdf provided
{% enddocs %}

{% docs deel_public_eor_contracts__eor_contract_created_at %}
Date of transaction
{% enddocs %}

{% docs deel_public_eor_contracts__eor_contract_updated_at %}
Date transaction row was last updated
{% enddocs %}

{% docs deel_public_eor_contracts__quote_start_date %}
Start date for quote
{% enddocs %}

{% docs deel_public_eor_contracts__sign_fees %}
{% enddocs %}

{% docs deel_public_eor_contracts__data %}
{% enddocs %}

{% docs deel_public_eor_contracts__ending_type %}
Old termination field
{% enddocs %}

{% docs deel_public_eor_contracts__ending_additional_info %}
Old termination field
{% enddocs %}

{% docs deel_public_eor_contracts__ending_approval_status %}
Old termination field
{% enddocs %}

{% docs deel_public_eor_contracts__ending_approved_at %}
Old termination field
{% enddocs %}

{% docs deel_public_eor_contracts__end_date_confirmed_at %}
Old termination field
{% enddocs %}

{% docs deel_public_eor_contracts__ending_documents_confirmed_at %}
Old termination field
{% enddocs %}

{% docs deel_public_eor_contracts__ending_final_payment_confirmed_at %}
Old termination field
{% enddocs %}

{% docs deel_public_eor_contracts__completed_onboarding %}
{% enddocs %}

{% docs deel_public_eor_contracts__payroll_eligible %}
{% enddocs %}

{% docs deel_public_eor_contracts__resignation_letteratt_achment %}
{% enddocs %}

{% docs deel_public_eor_contracts__resignation_letter_signature %}
{% enddocs %}

{% docs deel_public_eor_contracts__resignation_letter_signed_at %}
{% enddocs %}

{% docs deel_public_eor_contracts__refunded_off_platform_at %}
Timestamp when deposit was refunded off platform
{% enddocs %}

{% docs deel_public_eor_contracts__resubmitted_at %}
Timestamp when contract was resubmitted
{% enddocs %}

# stg_deel_public__abandoned_contracts

{% docs deel_public_abandoned_contracts__contract_id %}
Id of the contract that was abandoned
{% enddocs %}

{% docs deel_public_abandoned_contracts__did_client_opt_out %}
When true abandoned contract will not be terminated
{% enddocs %}

{% docs deel_public_abandoned_contracts__is_postgres_deleted %}
Whether the contract is deleted from the postrgres database
{% enddocs %}

{% docs deel_public_abandoned_contracts__email_sent_at %}
Time when client is notified that abandoned contract will be terminated
{% enddocs %}

{% docs deel_public_abandoned_contracts__terminated_at %}
Time when abandoned contract is terminated
{% enddocs %}

{% docs deel_public_abandoned_contracts__created_at %}
Timstamp when a record in this table is created
{% enddocs %}

{% docs deel_public_abandoned_contracts__updated_at %}
Timstamp when a record in this table is updated
{% enddocs %}


# stg_deel_public__wav_review_requests

{% docs deel_public_wav_review_requests__wav_review_request_id %}
Wav review request primary key
{% enddocs %}

{% docs deel_public_wav_review_requests__contract_id %}
Contract associated
{% enddocs %}

{% docs deel_public_wav_review_requests__uploader_id %}
The user id of who uploaded the file
{% enddocs %}

{% docs deel_public_wav_review_requests__reviewer_id %}
The user id of who reviewed the file
{% enddocs %}

{% docs deel_public_wav_review_requests__key %}
The key of the file in S3 bucket or Minio
{% enddocs %}

{% docs deel_public_wav_review_requests__content_type %}
The content type of the file
{% enddocs %}

{% docs deel_public_wav_review_requests__original_filename %}
The original filename of the file
{% enddocs %}

{% docs deel_public_wav_review_requests__comment %}
Any comment of the resolutions for the wav review request
{% enddocs %}

{% docs deel_public_wav_review_requests__uploader_type %}
The profile type of the uploader
{% enddocs %}

{% docs deel_public_wav_review_requests__review_result %}
The result of the review
{% enddocs %}

{% docs deel_public_wav_review_requests__reviewed_at %}
Timestamp when the file is reviewed
{% enddocs %}

{% docs deel_public_wav_review_requests__created_at %}
Timestamp when the request is created
{% enddocs %}

{% docs deel_public_wav_review_requests__updated_at %}
Timestamp when the request is updated
{% enddocs %}


# stg_deel_public__contract_variable_compensations

{% docs deel_public_contract_variable_compensations__variable_compensation_id %}
Timestamp when the request is updated
{% enddocs %}

{% docs deel_public_contract_variable_compensations__original_variable_compensation_id %}
Original vc id if this vc is an amendment of another vc
{% enddocs %}

{% docs deel_public_contract_variable_compensations__title %}
Title for variable compensation
{% enddocs %}

{% docs deel_public_contract_variable_compensations__currency %}
Currency to use for this variable compensation
{% enddocs %}

{% docs deel_public_contract_variable_compensations__conditions %}
Special conditions for variable compensation
{% enddocs %}

{% docs deel_public_contract_variable_compensations__status %}
status based on flow
{% enddocs %}

{% docs deel_public_contract_variable_compensations__type %}
Type of the variable compensation, fixed or by percentage
{% enddocs %}

{% docs deel_public_contract_variable_compensations__attachment_key %}
S3 key for variable compensation attachment file
{% enddocs %}

{% docs deel_public_contract_variable_compensations__attachment_file_name %}
File name for variable compensation attachment file
{% enddocs %}

{% docs deel_public_contract_variable_compensations__frequency %}
Frenquency of the variable compensation
{% enddocs %}

{% docs deel_public_contract_variable_compensations__compensation_amount %}
Amount for a variable compensation
{% enddocs %}

{% docs deel_public_contract_variable_compensations__effective_date %}
Date when the variable compensation starts
{% enddocs %}

{% docs deel_public_contract_variable_compensations__created_at %}
Timestamp of variable compensation creation
{% enddocs %}

{% docs deel_public_contract_variable_compensations__updated_at %}
Timestamp of variable compensation update
{% enddocs %}


# stg_deel_public__variable_compensations_work_statements

{% docs deel_public_variable_compensations_work_statements__variable_compensation_work_statement_id %}
PK showing the unique id of the variable compensation work statements
{% enddocs %}

{% docs deel_public_variable_compensations_work_statements__work_statement_id%}
Foreign key to work_statements table
{% enddocs %}

{% docs deel_public_variable_compensations_work_statements__variable_compensation_id %}
Foreign key to variable_compensations table
{% enddocs %}

# stg_deel_public__custom_termination_reasons

{% docs deel_public_custom_termination_reasons__custom_termination_reason_id %}
unique id of the custom termination reason
{% enddocs %}

{% docs deel_public_custom_termination_reasons__organization_id %}
id of the organization that created the custom reason
{% enddocs %}

{% docs deel_public_custom_termination_reasons__name %}
name given by the org to the termination reason
{% enddocs %}

{% docs deel_public_custom_termination_reasons__description %}
description given by the org to the termination reason
{% enddocs %}

{% docs deel_public_custom_termination_reasons__suggested_termination_reason %}
suggested termination reason used to create the termination reason
{% enddocs %}

{% docs deel_public_custom_termination_reasons__created_at%}
Timestamp of record creation
{% enddocs %}

{% docs deel_public_custom_termination_reasons__updated_at %}
Timestamp of record last update
{% enddocs %}

{% docs deel_public_custom_termination_reasons__cancelled_at %}
Timestamp of record cancellation
{% enddocs %}

{% docs deel_public_custom_termination_reasons__hiring_types %}
array with all the selected hiring types to which this termination will apply
{% enddocs %}

# stg_deel_public__deposits

{% docs deel_public__deposits_deposit_id %}
PK showing the unique id of the deposits
{% enddocs %}

{% docs deel_public__deposits_eor_contract_id%}
Foreign key to eorcontract table
{% enddocs %}

{% docs deel_public__deposits_invoice_id %}
Foreign key to invoice table
{% enddocs %}

{% docs deel_public__deposits_due_date %}
Due date of deposit
{% enddocs %}

{% docs deel_public__deposits_created_at%}
Timestamp of record creation
{% enddocs %}

{% docs deel_public__deposits_updated_at %}
Timestamp of record last update
{% enddocs %}

{% docs deel_public__deposits_deleted_at %}
Timestamp of record deletion
{% enddocs %}



# stg_deel_public__payment_cycle

{% docs deel_public__payment_cycle_payment_cycle_id %}
PK showing the unique id of the payment cycle
{% enddocs %}

{% docs deel_public__payment_cycle_contract_id%}
Foreign key to contract table
{% enddocs %}

{% docs deel_public__payment_cycle_is_reminder_sent %}
Boolean for reminder sending
{% enddocs %}

{% docs deel_public__payment_cycle_status %}
Status of cycle
{% enddocs %}

{% docs deel_public__payment_cycle_disable_withholding_tax%}
Boolean to disable tax withholding
{% enddocs %}

{% docs deel_public__payment_cycle_start_at %}
Timestamp of when payment cycle starts
{% enddocs %}

{% docs deel_public__payment_cycle_end_at %}
Timestamp of when payment cycle ends
{% enddocs %}

{% docs deel_public__payment_cycle_due_at%}
Timestamp of when payment cycle is due
{% enddocs %}

{% docs deel_public__payment_cycle_issue_at %}
Timestamp of issued time
{% enddocs %}

{% docs deel_public__payment_cycle_created_at %}
Timestamp of record creation
{% enddocs %}


# stg_deel_public__employee_bank_info

{% docs deel_public__employee_bank_info_employee_bank_info_id %}
PK showing the unique id of the payment cycle
{% enddocs %}

{% docs deel_public__employee_bank_info_employee_profile_id %}
Foreign key to profile table
{% enddocs %}

{% docs deel_public__employee_bank_info_status %}
Status of bank info
{% enddocs %}

{% docs deel_public__employee_bank_info_created_at %}
Timestamp for record creation
{% enddocs %}

{% docs deel_public__employee_bank_info_updated_at%}
Timestamp for record update
{% enddocs %}

{% docs deel_public__employee_bank_info_deleted_at %}
Timestamp for record deletion
{% enddocs %}

{% docs deel_public__employee_bank_info_payload%}
Json payload for each record
{% enddocs %}



# stg_deel_public__employee_onboarding_steps

{% docs deel_public__employee_onboarding_steps_employee_onboarding_step_id %}
PK showing the unique id of each onboarding step for each employee
{% enddocs %}

{% docs deel_public__employee_onboarding_steps_eor_contract_id %}
Foreign key to eor contract table
{% enddocs %}

{% docs deel_public__employee_onboarding_steps_name %}
Name of step
{% enddocs %}

{% docs deel_public__employee_onboarding_steps_status %}
Status of step
{% enddocs %}

{% docs deel_public__employee_onboarding_steps_context%}
Additional data
{% enddocs %}

{% docs deel_public__employee_onboarding_steps_is_required_for_payroll %}
Boolean for if step is required for payroll
{% enddocs %}

{% docs deel_public__employee_onboarding_steps_is_display_for_employee%}
Boolean
{% enddocs %}

{% docs deel_public__employee_onboarding_steps_is_display_for_client %}
Boolean
{% enddocs %}

{% docs deel_public__employee_onboarding_steps_created_at %}
Timestamp for record creation
{% enddocs %}

{% docs deel_public__employee_onboarding_steps_updated_at %}
Timestamp for record update
{% enddocs %}

{% docs deel_public__employee_onboarding_steps_deleted_at%}
Timestamp for record deletion
{% enddocs %}



# stg_deel_public__payrolls

{% docs deel_public__payrolls_payroll_id %}
PK showing the unique id of each row
{% enddocs %}

{% docs deel_public__payrolls_eor_contract_id %}
Foreign key to eor contract table
{% enddocs %}

{% docs deel_public__payrolls_payment_cycle_id %}
FK to payment cycle table
{% enddocs %}

{% docs deel_public__payrolls_amendment_user_id %}
PK to user table
{% enddocs %}

{% docs deel_public__payrolls_status %}
Status of payroll
{% enddocs %}

{% docs deel_public__payrolls_start_at %}
Payroll start
{% enddocs %}

{% docs deel_public__payrolls_lock %}
Indicator for whether payroll is locked
{% enddocs %}

{% docs deel_public__payrolls_ends_at %}
End date for payroll
{% enddocs %}

{% docs deel_public__payrolls_net_payment %}
Net payment for row
{% enddocs %}

{% docs deel_public__payrolls_is_amended %}
Boolean
{% enddocs %}

{% docs deel_public__payrolls_created_at %}
Timestamp for record creation
{% enddocs %}


# stg_deel_public__payslips

{% docs deel_public__payslips_payslip_id %}
PK showing the unique id of each row
{% enddocs %}

{% docs deel_public__payslips_payroll_package_id %}
FK to payroll package table 
{% enddocs %}

{% docs deel_public__payslips_eor_contract_id %}
Foreign key to eor contract table
{% enddocs %}

{% docs deel_public__payslips_employee_profile_id %}
FK to profile table for employee
{% enddocs %}

{% docs deel_public__payslips_global_payroll_details_id %}
{% enddocs %}

{% docs deel_public__payslips_global_payroll_contract_id %}
Reference to contract id for global_payroll type contracts
{% enddocs %}

{% docs deel_public__payslips_rejected_by_user_id %}
ID of the user who rejected payslips
{% enddocs %}

{% docs deel_public__payslips_uploader_user_id %}
ID of the user who uploaded payslips
{% enddocs %}

{% docs deel_public__payslips_published_by %}
ID of the user who published payslips
{% enddocs %}

{% docs deel_public__payslips_from_date %}
Payslip payroll cycle start date
{% enddocs %}

{% docs deel_public__payslips_to_date %}
Payslip payroll cycle end date
{% enddocs %}

{% docs deel_public__payslips_filename %}
{% enddocs %}

{% docs deel_public__payslips_status %}
Payslip status
{% enddocs %}

{% docs deel_public__payslips_rejected_reason %}
The reason for rejecting payslip
{% enddocs %}

{% docs deel_public__payslips_rejected_at %}
Payslip rejection date
{% enddocs %}

{% docs deel_public__payslips_uploaded_at %}
Payslip uploaded date. It is usually the same value as the created_at field 
{% enddocs %}

{% docs deel_public__payslips_published_at %}
Date of publication of payslip. When null comes directly from the database, the updated date is taken into account when the status is published
{% enddocs %}

{% docs deel_public__payslips_created_at %}
Payslip created date. It is usually the same value as the uploaded_at field
{% enddocs %}

{% docs deel_public__payslips_payroll_event_external_id %}
Reference to EMS payroll event id. It is a FK for payroll tables
{% enddocs %}

{% docs deel_public__payslips_peo_contract_id %}
Reference to contract id for peo_contract type contracts
{% enddocs %}

{% docs deel_public__payslips_hris_contract_id %}
Reference to contract id for hris type contracts
{% enddocs %}

{% docs deel_public__payslips_payroll_event_external_type %}
The type of the event referenced by payroll_event_external_id
{% enddocs %}

{% docs deel_public__payslips_schedule_publishing_date %}
Date to schedule the publishing of the payslip
{% enddocs %}

# stg_deel_public__prepaid_billing_client_contracts

{% docs stg_deel_public__prepaid_billing_client_contracts__prepaid_billing_client_contract_id %}
Primary Key for the table
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_client_contracts__organization_id %}
Reference to the organization that owns the contract
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_client_contracts__invoice_id %}
Reference to the invoice created to charge the client
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_client_contracts__contract_pdf_url %}
URL to the place where pdf contract signed by client is saved
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_client_contracts__currency %}
Currency on which the client have to paid the prepaid amount
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_client_contracts__status %}
At the creation of the contract it will be active, when the end date is reached it will be completed, if the contract is cancelled at any moment before completion it will be cancelled
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_client_contracts__prepaid_amount_total %}
How much the client agreed to pay for the whole contract, it will be forecasted by sales depending on products usage
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_client_contracts__amount_granted %}
The total amount granted to the client, the client will receive this amount plus the prepaid as credit for fees
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_client_contracts__start_date %}
The contract is going to have this date as start date. At this date the invoice must be created. It could be the same or after the creation date
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_client_contracts__end_date %}
Contracts have a duration length, the end date is calculated from the start date
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_client_contracts__created_at %}
Timestamp when the agreement record was created
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_client_contracts__canceled_at %}
Timestamp when the agreement was canceled
{% enddocs %}

{% docs stg_deel_public__prepaid_billing_client_contracts__updated_at %}
Timestamp when the agreement record was last updated
{% enddocs %}

{% docs stg_deel_public__client_billing_entity_id %}
Client legal entity id used for billing
{% enddocs %}

{% docs stg_deel_public__billing_frequency %}
The frequency with which the prepaid billing statement is issued
{% enddocs %}

{% docs stg_deel_public__sync_reference %}
The Salesforce synchronization reference key to match each contract with its opportunity
{% enddocs %}

{% docs stg_deel_public__creation_method %}
Can get two values AUTOMATICALLY and MANUALLY
{% enddocs %}


# stg_deel_public__hris_termination_requests_prms

{% docs deel_public__hris_termination_requests_prms_termination_details_id %}
FK to termination details table
{% enddocs %}

{% docs deel_public__hris_termination_requests_prms_icp_profile_id%}
FK to profile table for PRM
{% enddocs %}



# stg_deel_public__hris_termination_steps

{% docs deel_public__hris_termination_steps_termination_step_id %}
Unique key for each row
{% enddocs %}

{% docs deel_public__hris_termination_steps_profile_id%}
FK to profile table for termination requestor
{% enddocs %}

{% docs deel_public__hris_termination_steps_termination_details_id %}
FK to termination details table
{% enddocs %}

{% docs deel_public__hris_termination_steps_action%}
Name of termination step / action for termination step
{% enddocs %}



# stg_deel_public__hris_termination_checks

{% docs deel_public__hris_termination_checks_termination_details_id %}
Unique key for each row
{% enddocs %}

{% docs deel_public__hris_termination_checks_is_termination_marked_open%}
Boolean 
{% enddocs %}

{% docs deel_public__hris_termination_checks_is_vacation_days_confirmed_with_client %}
Boolean 
{% enddocs %}

{% docs deel_public__hris_termination_checks_is_severance_confirmed_with_icp%}
Boolean 
{% enddocs %}

{% docs deel_public__hris_termination_checks_is_end_date_confirmed_with_client%}
Boolean 
{% enddocs %}


# stg_deel_public__hris_termination_severance_requests

{% docs deel_public__hris_termination_severance_requests_hris_termination_severance_request_id %}
Unique key for each row
{% enddocs %}

{% docs deel_public__hris_termination_severance_requests_termination_details_id %}
Related fk to termination details table
{% enddocs %}

{% docs deel_public__hris_termination_severance_requests_currency %}
Currency
{% enddocs %}

{% docs deel_public__hris_termination_severance_requests_time_unit %}
Unit of time for amount field
{% enddocs %}

{% docs deel_public__hris_termination_severance_requests_state %}
State of request
{% enddocs %}

{% docs deel_public__hris_termination_severance_requests_type %}
Type of severance
{% enddocs %}

{% docs  deel_public__hris_termination_severance_requests_amount %}
Amount of severance
{% enddocs %}


# stg_deel_public__hris_termination_reasons

{% docs deel_public__hris_termination_reasons_termination_reason_id %}
Unique key for each row
{% enddocs %}

{% docs deel_public__hris_termination_reasons_organization_id %}
Related fk to organization
{% enddocs %}

{% docs deel_public__hris_termination_reasons_termination_reason %}
Termination reason
{% enddocs %}

{% docs deel_public__hris_termination_reasons_is_common %}
Boolean for if reason is shared across orgs
{% enddocs %}

{% docs deel_public__hris_termination_reasons_is_global_payroll %}
Boolean for if reason is for GP
{% enddocs %}

# stg_deel_public__worker_document_requirements

{% docs  deel_public_worker_document_requirements__worker_document_requirement_id %}
PK of the table
{% enddocs %}

{% docs  deel_public_worker_document_requirements__organization_id %}
The organization that owns this document
{% enddocs %}

{% docs  deel_public_worker_document_requirements__file_id %}
Contains the template of the document. Indicates the reference of File entity
{% enddocs %}

{% docs  deel_public_worker_document_requirements__template_id %}
Contains the template of the document. Indicates the reference of Template entity
{% enddocs %}

{% docs  deel_public_worker_document_requirements__creator_id %}
Creator, reference to Profile table
{% enddocs %}

{% docs  deel_public_worker_document_requirements__name %}
The displayable name of document
{% enddocs %}

{% docs  deel_public_worker_document_requirements__description %}
The displayable but optional description
{% enddocs %}

{% docs  deel_public_worker_document_requirements__hiring_types %}
The hiring types applicable to this document
{% enddocs %}

{% docs  deel_public_worker_document_requirements__action_required %}
Action required to fulfill this document requirements
{% enddocs %}

{% docs  deel_public_worker_document_requirements__document_type %}
Define the type of source document used by client
{% enddocs %}

{% docs  deel_public_worker_document_requirements__ip %}
IP address during document creation
{% enddocs %}

{% docs  deel_public_worker_document_requirements__expected_quantity_of_files %}
The quantity of required files
{% enddocs %}

{% docs  deel_public_worker_document_requirements__is_required %}
Indicates if the submission of document is required
{% enddocs %}

{% docs  deel_public_worker_document_requirements__required_since %}
Indicates since when the document is required
{% enddocs %}

{% docs  deel_public_worker_document_requirements__disabled_at %}
Timestamp when the document disabled
{% enddocs %}

{% docs  deel_public_worker_document_requirements__created_at %}
Timestamp when the document was created and sent
{% enddocs %}

{% docs  deel_public_worker_document_requirements__updated_at %}
Timestamp when the document was updated
{% enddocs %}


# stg_deel_public__templates

{% docs  deel_public_templates__template_id %}
PK of the table
{% enddocs %}

{% docs  deel_public_templates__team_id %}
Id of the team that template belongs to
{% enddocs %}

{% docs  deel_public_templates__profile_id %}
Id of the profile
{% enddocs %}

{% docs  deel_public_templates__master_template_id %}
Base template which is used to create this contract
{% enddocs %}

{% docs  deel_public_templates__google_drive_id %}
Google Drive ID of the document if editorType is GOOGLE_DOCS
{% enddocs %}

{% docs  deel_public_templates__organization_id %}
The organization that owns this template
{% enddocs %}

{% docs  deel_public_templates__title %}
Tile of the template
{% enddocs %}

{% docs  deel_public_templates__country %}
Country code
{% enddocs %}

{% docs  deel_public_templates__type %}
Type of employment
{% enddocs %}

{% docs  deel_public_templates__editor_type %}
Type of the editor
{% enddocs %}

{% docs  deel_public_templates__status %}
Status of template visibility for client
{% enddocs %}

{% docs  deel_public_templates__is_default %}

{% enddocs %}

{% docs  deel_public_templates__is_hidden %}
Determines if master template is visible for selection on ea creation
{% enddocs %}

{% docs  deel_public_templates__created_at %}
Timestamp when the template was created
{% enddocs %}

{% docs  deel_public_templates__updated_at %}
Timestamp when the template was updated
{% enddocs %}


# stg_deel_public__worker_document_acknowledgements

{% docs  deel_public_worker_document_acknowledgements__worker_document_acknowledgement_id %}
PK of the table
{% enddocs %}

{% docs  deel_public_worker_document_acknowledgements__worker_document_requirement_id %}
Reference to the Worker Document Requirement entity
{% enddocs %}

{% docs  deel_public_worker_document_acknowledgements__hris_profile_id %}
Reference to the HRIS Profile that acknowledges the document
{% enddocs %}

{% docs  deel_public_worker_document_acknowledgements__profile_id %}
Reference to the Profile that acknowledges the document. This is added just to keep track of the hiring type, it will be deprecated. Use the HRIS Profile instead.
{% enddocs %}

{% docs  deel_public_worker_document_acknowledgements__contract_id %}
Reference to the contract for which the document was acknowledged.
{% enddocs %}

{% docs  deel_public_worker_document_acknowledgements__ip %}
<code><b>SENSITIVE</b></code> IP address during document acknowledgement
{% enddocs %}

{% docs  deel_public_worker_document_acknowledgements__acknowledgement_date_time %}
Date when the document was acknowledged by the worker
{% enddocs %}


# stg_deel_public__worker_document_views

{% docs  deel_public_worker_document_views__worker_document_views_id %}
PK of the table
{% enddocs %}

{% docs  deel_public_worker_document_views___worker_document_requirement_id %}
Reference to the Worker Document Requirement entity.
{% enddocs %}

{% docs  deel_public_worker_document_views__hris_profile_id %}
Reference to the HRIS Profile that views the document.
{% enddocs %}

{% docs  deel_public_worker_document_views__contract_id %}
Reference to the contract for which the document was viewed.
{% enddocs %}

{% docs  deel_public_worker_document_views__ip %}
<code><b>SENSITIVE</b></code> IP address during document view
{% enddocs %}

{% docs  deel_public_worker_document_views__view_date_time %}
Date when the document was viewed by the worker
{% enddocs %}


# stg_deel_public__files

{% docs  deel_public_files__file_id %}
PK of the table
{% enddocs %}

{% docs  deel_public_files__uploader_id %}
Id of the uploader
{% enddocs %}

{% docs  deel_public_files__key %}
key
{% enddocs %}

{% docs  deel_public_files__content_type %}
Type of the file content (eg. pdf, jpeg etc.)
{% enddocs %}

{% docs  deel_public_files__original_file_name %}
Name of the uploaded file
{% enddocs %}

{% docs  deel_public_files__comment %}
Comments on the file
{% enddocs %}

{% docs  deel_public_files__uploader_type %}
Type of the uploader
{% enddocs %}

{% docs  deel_public_files__created_at %}
Timsetamp when the file was uploaded
{% enddocs %}

{% docs  deel_public_files__updated_at %}
Timestamp when the there is an update about this record
{% enddocs %}


# stg_deel_public__worker_document_files

{% docs  deel_public_worker_document_files__worker_document_file_id %}
PK of the table
{% enddocs %}

{% docs  deel_public_worker_document_files__worker_document_requirement_id %}
Reference to the Worker Document Requirement entity
{% enddocs %}

{% docs  deel_public_worker_document_files__file_id %}
Reference to the uploaded file
{% enddocs %}

{% docs  deel_public_worker_document_files__profile_id %}
Reference to the Profile whom the document belongs to
{% enddocs %}

{% docs  deel_public_worker_document_files__hris_profile_id %}
Reference to the HRIS Profile whom the document belongs to
{% enddocs %}

{% docs  deel_public_worker_document_files__created_at %}
Timestamp when the file was uploaded
{% enddocs %}

{% docs  deel_public_worker_document_files__archived_at %}
Indicates if and when worker archived the document
{% enddocs %}
# stg_deel_public__ba_contract_benefits

{% docs  stg_deel_public__ba_contract_benefits__ba_contract_benefit_id %}
Id of the ContractBenefit.
{% enddocs %}

{% docs  stg_deel_public__ba_contract_benefits__selected_benefit_provider_id %}
The benefit provider selected by the client.
{% enddocs %}

{% docs  stg_deel_public__ba_contract_benefits__selected_benefit_provider_plan_id %}
The BenefitProviderPlan selected by the Employee.
{% enddocs %}

{% docs  stg_deel_public__ba_contract_benefits__offered_through_qle_id %}
The qualifying life event through which the benefit was offered.
{% enddocs %}

{% docs  stg_deel_public__ba_contract_benefits__offered_through_oe_id %}
The open enrollment through which the benefit was offered.
{% enddocs %}

{% docs  stg_deel_public__ba_contract_benefits__rejection_reason %}
The reason why the benefit was rejected.
{% enddocs %}

{% docs  stg_deel_public__ba_contract_benefits__status %}
ContractBenefit status.
{% enddocs %}

{% docs  stg_deel_public__ba_contract_benefits__client_contribution_type %}
Stores the client contribution type at the moment of enrollment.
{% enddocs %}

{% docs  stg_deel_public__ba_contract_benefits__client_total_contribution %}
This is the total value the client committed to pay for the employee benefit. This total is the result of adding all client periodical contributions over the contract_benefit duration.
{% enddocs %}

{% docs  stg_deel_public__ba_contract_benefits__employee_total_contribution %}
This is the anual value the employee committed to pay for the benefit. This total is the result of adding all employee periodical contributions over a full year duration.
{% enddocs %}

{% docs  stg_deel_public__ba_contract_benefits__ended_at %}
The time since the benefit completed its cycle and is no longer available for the user.
{% enddocs %}

{% docs  stg_deel_public__ba_contract_benefits__enrolled_at %}
The time from the moment the Employee enrolls into an offered benefit.
{% enddocs %}

{% docs  stg_deel_public__ba_contract_benefits__benefit_enrollment_window_starts_at %}
The time the benefit becomes available to enroll in.
{% enddocs %}

{% docs  stg_deel_public__ba_contract_benefits__benefit_enrollment_window_ends_at %}
The time the benefit is no longer available to enroll or make changes in.
{% enddocs %}

{% docs  stg_deel_public__ba_contract_benefits__first_billing_at %}
The time when the employee benefit billing will first commence.
{% enddocs %}

{% docs  stg_deel_public__ba_contract_benefits__cover_all %}
Flag indicating if benefit will fully cover the employee
{% enddocs %}

{% docs  stg_deel_public__ba_contract_benefits__cover_dependents %}
Flag indicating if benefit will cover dependents
{% enddocs %}

{% docs  stg_deel_public__ba_contract_benefits__contract_type %}
Type of contract e.g. gp/eor etc.
{% enddocs %}

{% docs  stg_deel_public__ba_contract_benefits__coverage_start_at %}
The time when the employee benefit coverage started.
{% enddocs %}

{% docs  stg_deel_public__ba_contract_benefits__billing_ended_at %}
The time when the employee benefit billing ended.
{% enddocs %}

# stg_deel_public__ba_contract_benefit_dependents

{% docs  stg_deel_public__ba_contract_benefit_dependents__ba_contract_benefit_dependent_id %}
Id of the ContractBenefitDependent.
{% enddocs %}

{% docs  stg_deel_public__ba_contract_benefit_dependents__dependent_id %}
Id of the dependent
{% enddocs %}

{% docs  stg_deel_public__ba_contract_benefit_dependents__dependent_benefit_amount %}
Dependent Benefit Amount
{% enddocs %}

# stg_deel_public__ba_benefit_dependents

{% docs  stg_deel_public__ba_benefit_dependents__beneficiary_type %}
Whether the person is a Primary or Contingent beneficiary. This affects the priority order when receiving insurance.
{% enddocs %}

{% docs  stg_deel_public__ba_benefit_dependents__dependent_type %}
Whether the person is an “insurance beneficiary” or a “benefit dependent”.
{% enddocs %}

{% docs  stg_deel_public__ba_benefit_dependents__relation_type %}
The type of relation between Employee and Dependent, whether this person is their Spouse or Child.
{% enddocs %}

{% docs  stg_deel_public__ba_benefit_dependents__benefit_precedence %}
The order of precedence of the dependent when receiving the benefit.
{% enddocs %}

{% docs  stg_deel_public__ba_benefit_dependents__benefit_percent %}
The percentage of the benefit that the dependent will receive.
{% enddocs %}
# stg_deel_public__document_templates

{% docs  deel_public_document_templates__document_template_id %}
PK of the table. Id of the document template which clients can create to use later in other workflows.
{% enddocs %}

{% docs  deel_public_document_templates__organization_id %}
The organization that owns this document
{% enddocs %}

{% docs  deel_public_document_templates__creator_id %}
Indicates the reference of Profile entity
{% enddocs %}

{% docs  deel_public_document_templates__template_id %}
Contains the template of the document. Indicates the reference of Template entity
{% enddocs %}

{% docs  deel_public_document_templates__worker_document_requirement_id %}
Reference to the Worker Document Requirement entity
{% enddocs %}

{% docs  deel_public_document_templates__name %}
The displayable name of document
{% enddocs %}

{% docs  deel_public_document_templates__description %}
The displayable but optional description
{% enddocs %}

{% docs  deel_public_document_templates__type %}
The type of the document
{% enddocs %}

{% docs  deel_public_document_templates__created_at %}
Timestamp when the template was created
{% enddocs %}

{% docs  deel_public_document_templates__updated_at %}
Timestamp when the template was updated
{% enddocs %}

{% docs  deel_public_document_templates__disabled_at %}
Timestamp when the template was disabled
{% enddocs %}

# stg_deel_public__ba_benefit_providers

{% docs  stg_deel_public__ba_benefit_providers__ba_benefit_provider_id %}
PK of the table. Id of the benefit provider
{% enddocs %}

{% docs  stg_deel_public__ba_benefit_providers__legal_entity_id %}
The legal entity that uploaded this benefit provider
{% enddocs %}

{% docs  stg_deel_public__ba_benefit_providers__payroll_report_column_id %}
The employment.payroll_report_column this provider is associated with
{% enddocs %}

{% docs  stg_deel_public__ba_benefit_providers__benefit_type %}
The type of benefit the provider offers
{% enddocs %}

{% docs  stg_deel_public__ba_benefit_providers__country %}
Benefit Provider country
{% enddocs %}

{% docs  stg_deel_public__ba_benefit_providers__billing_period_rule %}
The billing period rule for the provider, determining when an employee is first billed for benefits
{% enddocs %}

{% docs  stg_deel_public__ba_benefit_providers__eligibility_rule %}
The eligibility rule for the benefit plan, determining when an employee becomes eligible for benefits
{% enddocs %}

{% docs  stg_deel_public__ba_benefit_providers__eligibility_value %}
The value of the eligibility rule. For example, if the eligibility rule is NUMBER_OF_DAYS, the value is the number of days an employee must be employed to be eligible for benefits
{% enddocs %}

{% docs  stg_deel_public__ba_benefit_providers__is_administered_by_deel %}
Flag indicates if provider is administered by Deel in BanAdmin.
{% enddocs %}

{% docs  stg_deel_public__ba_benefit_providers__is_active %}
Flag indicating if the benefit provider is active
{% enddocs %}

{% docs  stg_deel_public__ba_benefit_providers__is_visible_to_admin_only %}
Flag indicating if the benefit provider is visible only on Deel Admin
{% enddocs %}

{% docs  stg_deel_public__ba_benefit_providers__deleted_at %}
When the benefit provider was deleted.
{% enddocs %}

{% docs  stg_deel_public__ba_benefit_providers__currency %}
Plan cost currency configured for a provider.
{% enddocs %}


# stg_deel_public__ba_benefit_provider_plans

{% docs  stg_deel_public__ba_benefit_provider_plans__ba_benefit_provider_plan_id %}
PK of the table. Id of the benefit provider plan
{% enddocs %}

{% docs  stg_deel_public__ba_benefit_provider_plans__name %}
Name of the provider plan
{% enddocs %}

{% docs  stg_deel_public__ba_benefit_provider_plans__policy_number %}
This is the value that the benefit provider company uses to identify the plan. Although this is called a number, it can be alphanumeric. This is unique per benefit provider company
{% enddocs %}

{% docs  stg_deel_public__ba_benefit_provider_plans__description %}
The description of the plan
{% enddocs %}

{% docs  stg_deel_public__ba_benefit_provider_plans__employee_contribution_value %}
This is a mandatory contribution value the employee must pay
{% enddocs %}

{% docs  stg_deel_public__ba_benefit_provider_plans__employee_max_contribution %}
Maximum amount the employee is allowed to contribute to their benefit
{% enddocs %}

{% docs  stg_deel_public__ba_benefit_providers__employee_min_contribution %}
Minimum amount the employee is requested to contribute to their benefit
{% enddocs %}

{% docs  stg_deel_public__ba_benefit_providers__client_contribution_value %}
This is the value the client is expected to contribute to the Employee Benefit
{% enddocs %}

{% docs  stg_deel_public__ba_benefit_provider_plans__client_min_contribution %}
Minimum amount the client is willing to contribute to the employee’s benefit
{% enddocs %}

{% docs  stg_deel_public__ba_benefit_provider_plans__client_max_contribution %}
Maximum amount the client is willing to contribute to the employee’s benefit
{% enddocs %}

{% docs  stg_deel_public__ba_benefit_provider_plans__price_period %}
The period in which the benefit price is charged to the Employee
{% enddocs %}

{% docs  stg_deel_public__ba_benefit_providers__employee_contribution_type %}
This is the type the employee contribution limits are based on
{% enddocs %}

{% docs  stg_deel_public__ba_benefit_providers__client_contribution_type %}
This is the type the client contribution limits are based on
{% enddocs %}

{% docs  stg_deel_public__ba_benefit_provider_plans__does_allow_dependents %}
True if plan allows to add dependents
{% enddocs %}

{% docs  stg_deel_public__ba_benefit_provider_plans__is_hsa_compatible %}
Whether the plan is HSA compatible or not. This means that an employee enrolled into this plan is eligible to open an Health Savings Account (if their employer offers one)
{% enddocs %}

{% docs  stg_deel_public__ba_benefit_providers__provider_information %}
This column provides coverage limit details for insurance plans, helping users compare and select the best plan based on their needs
{% enddocs %}

# stg_deel_public__teams

{% docs  stg_deel_public_teams__is_hris_approve_enabled %}
when true - requires edits on HRIS to be approved by HRIS approver
{% enddocs %}

# stg_deel_public__ba_contract_benefit_offerings

{% docs  stg_deel_public__ba_contract_benefit_offerings__ba_contract_benefit_offering_id %}
The contract benefit this offering is for on the client selection side
{% enddocs %}

# stg_deel_public__hris_change_request_fields

{% docs deel_public_hris_change_request_fields__hris_change_request_id %}
Id of the change request
{% enddocs %}

{% docs deel_public_hris_change_request_fields__email_sent_to_approvers_at %}
Date when daily digest email was sent to app team members with role hrisApprover
{% enddocs %}

{% docs deel_public_hris_change_request_fields__transaction_id %}
Postgres transaction Id, will be used to match the change request with hris_profile_events
{% enddocs %}

{% docs deel_public_hris_change_request_fields__previous_value %}
Previous value (appears only after approve)
{% enddocs %}

{% docs deel_public_hris_change_request_fields__on_deny_comment %}
Comment added when denied
{% enddocs %}

{% docs deel_public_hris_change_request_fields__processed_by_id %}
Who processed operation (e.g. approve, denied, removed)
{% enddocs %}

{% docs deel_public_hris_change_request_fields__created_at %}
Created at
{% enddocs %}

{% docs deel_public_hris_change_request_fields__hris_profile_id %}
The hris profile that the field belongs to
{% enddocs %}

{% docs deel_public_hris_change_request_fields__type %}
Type of the field
{% enddocs %}

{% docs deel_public_hris_change_request_fields__email_sent_to_creator_at %}
Date when daily digest email was sent to the creator notifying about approved/denied field
{% enddocs %}

{% docs deel_public_hris_change_request_fields__email_sent_to_employee_at %}
Date when email with updates about this change was sent to direct employee
{% enddocs %}

{% docs deel_public_hris_change_request_fields__updated_at %}
Updated at
{% enddocs %}

{% docs deel_public_hris_change_request_fields__name %}
Name of the field
{% enddocs %}

{% docs deel_public_hris_change_request_fields__processed_at %}
Date when the operation was performed (e.g. approve, denied, removed)
{% enddocs %}

{% docs deel_public_hris_change_request_fields__created_by_id %}
Who created this field''s change request
{% enddocs %}

{% docs deel_public_hris_change_request_fields__value %}
Value of the field
{% enddocs %}

{% docs deel_public_hris_change_request_fields__status %}
Status of change request field
{% enddocs %}

# stg_deel_public__advance_eligibility_intervals

{% docs stg_deel_public__advance_eligibility_intervals__eligibility_check_id %}
Id of eligibility check.
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__contractor_id %}
Link to profile table where profile_type = 'contractor'.
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__contract_id %}
Link to contracts table.
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__client_name %}
Name of client.
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__contract_type %}
Type of contract.
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__current_payment_cycle_length %}
Contract payment cycle at the moment of eligibility check.
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__max_payment_cycle_length_threshold %}
Payment cycle threshold defined by eligibility rules.
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__payments_count %}
The number of payments contractor received.
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__min_payments_threshold %}
The number of payments threshold defined by eligibility rules.
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__has_eligible_cycle_length %}
True if payment cycle ≤ 1 month.
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__has_payment_continuity %}
True if contractor is in continuous engagement with their organization for at least 2 months. The 2 months period starts from the first payment start date, not contract creation. 
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__is_eligible_contract_type %}
True if contractor is on a fixed or PAYG contract (if PAYG, must be time-based).
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__is_not_pending_termination %}
True if contract was not terminated or pending termination. If pending termination, the termination date should be at least 1 cycle out.
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__is_eligible_organization %}
True if organization is not on the blacklist for Deel Advance.
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__is_contract_eligible_for_advance %}
Sums up (logical AND) all contract related criteria — the ones that are grouped under contract property. If all criteria are true, then it is true. If at least one is false, then it is false.
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__is_kyc_verified %}
True if contractor is KYC verified.
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__contract_end_at %}
Timestamp when contract ends.
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__created_at %}
Timestamp when eligibility check was initiated.
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__validity_start_at %}
Timestamp when contractor became eligible for advance.
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__validity_end_at %}
Timestamp when eligibility for advance ended. Open rows (validity_end = NULL) would describe currently eligible contractors, closed rows intervals of eligibility that happened in the past.
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__last_checked_at %}
Check can be initiated several times for contractor. Timestamp when last check was initiated.
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__updated_at %}
Timestamp the record was last updated
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals___fivetran_synced %}
Timestamp when the record was synced via Fivetran
{% enddocs %}

{% docs stg_deel_public__advance_eligibility_intervals__last_check_details %}
JSON blob of details of latest eligibility check
{% enddocs %}


# stg_deel_public__advances

{% docs stg_deel_public__advances__advance_id %}
Primary key
{% enddocs %}

{% docs stg_deel_public_advances__root_advance_id %}
id of root advance in the advances chain (e.g. when user has multiple active advances)

The root advance is the first created in a given advance cycle. Subsequent advances created in the same cycle constitute the advance chain for that original "root" advance.

Each of the subsequent advances in a chain behave exactly like any other advance. The main thing about chains is that all the advances in the chain will share the same limit until the next cycle. So the sum of what amount the user can take in advance(s) in a given cycle is always under the calculated limit, be it through a single advance of a chain of X smaller ones.

Repayment-wise though, each advance in a chain is independent at the money flow level - if a client payment comes in we will try to repay all outstanding advances in the chain. Thus, you will then find separate repayment transactions for each advance in `public.transaction`
{% enddocs %}

{% docs stg_deel_public__advances__profile_id %}
References public.profile.id where profile_type = 'contractor'
{% enddocs %}

{% docs stg_deel_public__advances__contract_id %}
References public.contract.id
{% enddocs %}

{% docs stg_deel_public__advances__automation_rule_id %}
References public.automationrules.id
{% enddocs %}

{% docs stg_deel_public__advances__status %}
advance status: new, pending, declined, active, overdue, lost, paid

* new:

Every time an IC opens advance page we create an advance in status "new".
Every time IC changes amount on the screen, we create a new advance with status "new".
The next status could be "active", and it means the IC took the advance.
The old advance gets deleted in postgres. Even when changing to "active" we re-create the advance, so there is always a new ID involved.
Thus, there is always a max of 1 row per IC with status = new.

 * pending: before advance gets approved
 * declined: advance gets rejected for some reason - usually manually in Admin
 * active: current outstanding advance
 * overdue: advance has passed its due date
 * lost: overdue for some time, and for which we want to "give up". This status is never set in the backend code. This status is treated as overdue in all code automations, and updating to lost is left to ops either manually or through ad-hoc cleanup scripting.
 * paid: advance fully paid with fees
{% enddocs %}

{% docs stg_deel_public__advances__approval_required_reason %}
reason that manual approval is required
{% enddocs %}

{% docs stg_deel_public__advances__limit_version %}
version of the limit calculation strategy used
{% enddocs %}

{% docs stg_deel_public__advances__tos_version %}
version of the terms of service the user accepted to request the Advance
{% enddocs %}

{% docs stg_deel_public__advances__exchange_currency %}
Target currency for amount exchange from USD
{% enddocs %}

{% docs stg_deel_public__advances__advance_amount_bucket %}
Advance amount bucket label, e.g. 1001-2000, etc
{% enddocs %}

{% docs stg_deel_public__advances__origin %}
origin identifier of creation, for analytics purposes
{% enddocs %}

{% docs stg_deel_public__advances__limit_amount %}
maximum advance amount that was available at the moment of request
{% enddocs %}

{% docs stg_deel_public__advances__purchased_amount %}
Total amount the user has to repay in contract's currency
{% enddocs %}

{% docs stg_deel_public__advances__advance_amount %}
Total the user would like to borrow in contract's currency
{% enddocs %}

{% docs stg_deel_public__advances__discount_rate %}
Rate of cost of the advance
{% enddocs %}

{% docs stg_deel_public__advances__discount_amount %}
Total cost of the advance for the user in contract's currency
{% enddocs %}

{% docs stg_deel_public__advances__exchange_amount %}
Amount after exchange from USD into target currency
{% enddocs %}

{% docs stg_deel_public__advances__exchange_rate %}
Exchange rate from USD to target currency
{% enddocs %}

{% docs stg_deel_public__advances__agreed_at %}
timestamp when contractor agreed advance contract
{% enddocs %}

{% docs stg_deel_public__advances__pending_at %}
timestamp when advance sent to review
{% enddocs %}

{% docs stg_deel_public__advances__approved_at %}
timestamp when advance approved
{% enddocs %}

{% docs stg_deel_public__advances__settled_at %}
timestamp when advance is settled
{% enddocs %}

{% docs stg_deel_public__advances__declined_at %}
timestamp when advance is declined
{% enddocs %}

{% docs stg_deel_public__advances__due_date %}
timestamp when advance should be repaid
{% enddocs %}

{% docs stg_deel_public__advances__created_at %}
Timestamp when the advance record was created
{% enddocs %}

{% docs stg_deel_public__advances__updated_at %}
Timestamp when the advance record was last updated
{% enddocs %}

{% docs stg_deel_public__advances___fivetran_deleted %}
Whether or not the record has been deleted via Fivetran
{% enddocs %}

{% docs stg_deel_public__advances___fivetran_synced %}
Timestamp when the record was synced via Fivetran
{% enddocs %}


# stg_deel_public__gp_one_off_invoices

{% docs stg_deel_public_gp_one_off_invoices__gp_one_off_invoice_id %}
Primary key
{% enddocs %}

{% docs stg_deel_public_gp_one_off_invoices__invoice_id %}
Invoice id related to the event, references public.invoice.id
{% enddocs %}

{% docs stg_deel_public_gp_one_off_invoices__reason %}
Reason for creating a GP one-off invoice
{% enddocs %}


# stg_deel_public__travel_insurances

{% docs deel_public_travel_insurances__travel_insurance_id %}
PK of the table
{% enddocs %}

{% docs deel_public_travel_insurances__public_id %}
System public unique identifier
{% enddocs %}

{% docs deel_public_travel_insurances__hris_profile_id %}
Reference to hris_profiles table
{% enddocs %}

{% docs deel_public_travel_insurances__contract_id %}
Reference to the contract for which the insurance was added.
{% enddocs %}

{% docs deel_public_travel_insurances__pricing_plan %}
Insurance pricing plan
{% enddocs %}

{% docs deel_public_travel_insurances__status %}
Insurance status
{% enddocs %}

{% docs deel_public_travel_insurances__next_invoicing_date %}
Date when the next invoicing should happen
{% enddocs %}

{% docs deel_public_travel_insurances__activated_at %}
Date when the insurance was activated
{% enddocs %}

{% docs deel_public_travel_insurances__created_at %}
Date when the insurance record was created
{% enddocs %}

{% docs deel_public_travel_insurances__cancelled_at %}
Date of cancellation of the insurance
{% enddocs %}


# stg_deel_public__ba_qualifying_life_events

{% docs stg_deel_public__ba_qualifying_life_events__ba_qualifying_life_event_id %}
PK of the table
{% enddocs %}

{% docs stg_deel_public__ba_qualifying_life_events__reviewed_by %}
The admin who reviewed the Qualifying Life Event - joining key for profile table
{% enddocs %}

{% docs stg_deel_public__ba_qualifying_life_events__uploaded_by %}
The employee who uploaded the Qualifying Life Event - joining key for profile table
{% enddocs %}

{% docs stg_deel_public__ba_qualifying_life_events__event_type %}
The type of the Qualifying Life Event
{% enddocs %}

{% docs stg_deel_public__ba_qualifying_life_events__status %}
The status of the Qualifying Life Event
{% enddocs %}

{% docs stg_deel_public__ba_qualifying_life_events__rejection_reason %}
The reason for rejecting the Qualifying Life Event
{% enddocs %}

{% docs stg_deel_public__ba_qualifying_life_events__event_date %}
The date of the Qualifying Life Event
{% enddocs %}

{% docs stg_deel_public__ba_qualifying_life_events__reviewed_date %}
The date when the Qualifying Life Event was reviewed by an admin
{% enddocs %}

{% docs stg_deel_public__ba_qualifying_life_events__created_at %}
The time when the Qualifying Life Event was created
{% enddocs %}

# stg_deel_public__contract_addresses

{% docs stg_deel_public__contract_addresses__contract_address_id %}
Id for contract address PK
{% enddocs %}

{% docs stg_deel_public__contract_addresses__address_id %}
Id for address FK
{% enddocs %}

{% docs stg_deel_public__contract_addresses__contract_id %}
Id for contract FK
{% enddocs %}

# stg_deel_public__addresses

{% docs stg_deel_public__addresses__address_id %}
Id for address PK
{% enddocs %}

{% docs stg_deel_public__addresses__street %}
Street address
{% enddocs %}

{% docs stg_deel_public__addresses__city %}
Address city
{% enddocs %}

{% docs stg_deel_public__addresses__state %}
Address state/province
{% enddocs %}

{% docs stg_deel_public__addresses__zip %}
Address postal code
{% enddocs %}
# stg_deel_public__ba_open_enrollments

{% docs stg_deel_public__ba_open_enrollments__open_enrollment_id %}
Id for the open enrollment PK
{% enddocs %}

{% docs stg_deel_public__ba_open_enrollments__benefit_provider_id %}
Id for the benefit provider FK
{% enddocs %}

{% docs stg_deel_public__ba_open_enrollments__email_reminder_custom_message %}
Custom email reminder message
{% enddocs %}

{% docs stg_deel_public__ba_open_enrollments__should_send_email_reminders %}
Whether an e-mail reminder should be sent
{% enddocs %}

{% docs stg_deel_public__ba_open_enrollments__is_processed %}
Whether an e-mail reminder should be sent
{% enddocs %}

{% docs stg_deel_public__ba_open_enrollments__starts_at %}
The time when the open enrollment starts. This is used to determine the open enrollment period.
{% enddocs %}

{% docs stg_deel_public__ba_open_enrollments__ends_at %}
The date when the open enrollment ends. This is used to determine the open enrollment period.
{% enddocs %}

# stg_deel_public__sequencing_books

{% docs stg_deel_public__sequencing_books__sequencing_book_id %}
Primary key
{% enddocs %}

{% docs stg_deel_public__sequencing_books__invoice_id %}
Id of invoice associated with sequencing book
{% enddocs %}

{% docs stg_deel_public__sequencing_books__deel_invoice_id %}
Id of deel invoice associated with sequencing book
{% enddocs %}

{% docs stg_deel_public__sequencing_books__profile_id %}
ID of the profile
{% enddocs %}

{% docs stg_deel_public__sequencing_books__prefix %}
Invoice prefix
{% enddocs %}

{% docs stg_deel_public__sequencing_books__output_prefix %}
Invoice output prefix
{% enddocs %}

{% docs stg_deel_public__sequencing_books__sequencing_book_index %}
Index of sequencing book over profile_id
{% enddocs %}

{% docs stg_deel_public__sequencing_books__year %}
Year of sequencing book
{% enddocs %}

{% docs stg_deel_public__sequencing_books__created_at %}
Timestamp when the sequencing book record was created
{% enddocs %}

{% docs stg_deel_public__sequencing_books__updated_at %}
Timestamp when the sequencing book record was last updated
{% enddocs %}


# stg_deel_public__custom_termination_reasons

{% docs deel_public_organization_secure_vault_files__secure_vault_file_id %}
unique id of the secure vault file
{% enddocs %}

{% docs deel_public_organization_secure_vault_files__organization_id %}
id of the organization that created the file in the vault
{% enddocs %}

{% docs deel_public_organization_secure_vault_files__file_id %}
id of the uploaded file
{% enddocs %}

{% docs deel_public_organization_secure_vault_files__deleted_by_id %}
profile id of the user that deleted the file from the vault
{% enddocs %}

{% docs deel_public_organization_secure_vault_files__created_at %}
Timestamp of record creation
{% enddocs %}

{% docs deel_public_organization_secure_vault_files__last_donwloaded_at%}
Timestamp of record last download
{% enddocs %}

{% docs deel_public_organization_secure_vault_files__deleted_at %}
Timestamp of record deletion
{% enddocs %}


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

{% docs deel_public_organization__eor_early_invoice_currency %}
Currency of EOR early invoices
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
{% enddocs %}

{% docs deel_public_organization__updatedat %}
{% enddocs %}

{% docs deel_public_organization__is_contractor_payout_blocked %}
Indicates if contractor payouts are blocked
{% enddocs %}

{% docs deel_public_organization__is_deposit_refund_blocked %}
Indicates if deposit refunds are blocked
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

# stg_deel_public__ba_benefit_provider_plan_contribution_rules

{% docs stg_deel_public__ba_benefit_provider_plan_contribution_rules__ba_benefit_provider_plan_contribution_rule_id %}
The ID of the benefit provider plan contribution rule.
{% enddocs %}

{% docs stg_deel_public__ba_benefit_provider_plan_contribution_rules__coverage_group %}
The coverage group of the benefit provider plan contribution rule. This is the group of people that are covered by the benefit, and the group that the contribution rule applies to.
{% enddocs %}

{% docs stg_deel_public__ba_benefit_provider_plan_contribution_rules__employee_contribution_type %}
The value type of the contribution the client pays for the employee benefit cost. Can be fixed or percentage.
{% enddocs %}

{% docs stg_deel_public__ba_benefit_provider_plan_contribution_rules__dependent_contribution_type %}
The value type of the contribution the client pays for the dependents cost. Can be fixed or percentage.
{% enddocs %}

{% docs stg_deel_public__ba_benefit_provider_plan_contribution_rules__employee_contribution_value %}
The value of the contribution the client pays for the employee.
{% enddocs %}

{% docs stg_deel_public__ba_benefit_provider_plan_contribution_rules__dependent_contribution_value %}
The value of the contribution the client pays for the dependents.
{% enddocs %}

# stg_deel_public__equipments

{% docs deel_public_equipments__equipment_id %}
PK of the table
{% enddocs %}

{% docs deel_public_equipments__public_id %}
System public id
{% enddocs %}

{% docs deel_public_equipments__organization_id %}
{% enddocs %}

{% docs deel_public_equipments__client_id %}
Client FK
{% enddocs %}

{% docs deel_public_equipments__device_id %}
device short unique id for client ui
{% enddocs %}

{% docs deel_public_equipments__type_other %}
Type of the equipment if it is not part of the predefined types (user input)
{% enddocs %}

{% docs deel_public_equipments__type %}
Type of the equipment
{% enddocs %}

{% docs deel_public_equipments__model %}
Model of the equipment
{% enddocs %}

{% docs deel_public_equipments__serial_number %}
Serial number of the equipment
{% enddocs %}

{% docs deel_public_equipments__note %}
Note about the equipment
{% enddocs %}

{% docs deel_public_equipments__kept_notes %}
Notes for kept equipment
{% enddocs %}

{% docs deel_public_equipments__status %}
Current status of the equipment (shipment, supplied etc.)
{% enddocs %}

{% docs deel_public_equipments__lost_notes %}
Notes about the lost equipment
{% enddocs %}

{% docs deel_public_equipments__is_serial_generated %}
Boolean showing whether the serial number is generated or modified by the system
{% enddocs %}

{% docs deel_public_equipments__created_at %}
Timestamp when the equipment record is created
{% enddocs %}

{% docs deel_public_equipments__updated_at %}
Timestamp when the equipment record is updated
{% enddocs %}

{% docs deel_public_equipments__kept_at %}
Timestamp when the equipment was kept by the worker
{% enddocs %}

{% docs deel_public_equipments__lost_at %}
The date at which the equipment was lost
{% enddocs %}

# stg_deel_public__equipment_to_contracts

{% docs deel_public_equipment_to_contracts__equipment_to_contract_id %}
PK of the table
{% enddocs %}

{% docs deel_public_equipment_to_contracts__equipment_id %}
Key to the equipment table
{% enddocs %}

{% docs deel_public_equipment_to_contracts__equipment_contract_id %}
Key to the equipmentcontracts table
{% enddocs %}

# stg_deel_public__contract_action_events

{% docs deel_public_contract_action_events__contract_action_event_id %}
The primary key of the table
{% enddocs %}

{% docs deel_public_contract_action_events__created_at %}
The date when the event was created
{% enddocs %}

{% docs deel_public_contract_action_events__event_type %}
The type of the event (i.e. 'CREATE', 'UPDATE', 'DELETE')
{% enddocs %}

{% docs deel_public_contract_action_events__event_action %}
The action performed in the event
{% enddocs %}

{% docs deel_public_contract_action_events__ip %}
The IP of the user at the time of the event
{% enddocs %}

{% docs deel_public_contract_action_events__profile_name %}
The profile name of the user at the time of the event
{% enddocs %}

{% docs deel_public_contract_action_events__invited_contractor_email %}
The contractor's email to which the invitation to sign the contract was sent
{% enddocs %}

{% docs deel_public_contract_action_events__invited_client_email %}
The client's email to which the invitation to sign the contract was sent
{% enddocs %}

{% docs deel_public_contract_action_events__initiated_by_profile_id %}
The profile id of the user at the time of the event
{% enddocs %}

{% docs deel_public_contract_action_events__contract_id %}
The id of the contract created
{% enddocs %}

{% docs deel_public_contract_action_events__team_id %}
The id of the team of the organization
{% enddocs %}

# stg_deel_public__contract_files

{% docs deel_public_contract_files__contract_file_id %}
PK of the table
{% enddocs %}

{% docs deel_public_contract_files__contract_id %}
The id of contract
{% enddocs %}

{% docs deel_public_contract_files__owner_profile_id %}
The id of owner profile
{% enddocs %}

{% docs deel_public_contract_files__contract_requirement_id %}
The id of the contract requirement
{% enddocs %}

{% docs deel_public_contract_files__file_name %}
Name of the file
{% enddocs %}

{% docs deel_public_contract_files__created_at %}
Timestamp of creation
{% enddocs %}

{% docs deel_public_contract_files__updated_at %}
Timestamp of update
{% enddocs %}

# stg_deel_public__contract_requirements

{% docs deel_public_contract_requirements__contract_requirement_id %}
PK of the table
{% enddocs %}

{% docs deel_public_contract_requirements__deel_fillable_template_id %}
Used to link it with a compliance deel fillable template
{% enddocs %}

{% docs deel_public_contract_requirements__title %}
title to display
{% enddocs %}

{% docs deel_public_contract_requirements__country %}
country to use
{% enddocs %}

{% docs deel_public_contract_requirements__legal_status %}
Legal status of individual
{% enddocs %}

{% docs deel_public_contract_requirements__description %}
optional description
{% enddocs %}

{% docs deel_public_contract_requirements__type %}
individual or company
{% enddocs %}

{% docs deel_public_contract_requirements__template %}
Template string
{% enddocs %}

{% docs deel_public_contract_requirements__state %}
State
{% enddocs %}

{% docs deel_public_contract_requirements__pages %}
Pages
{% enddocs %}

{% docs deel_public_contract_requirements__category %}
Category
{% enddocs %}

{% docs deel_public_contract_requirements__is_optional %}
Indicates if submission is optional
{% enddocs %}

{% docs deel_public_contract_requirements__deel_fillable_test_mode_enabled %}
Flag to whether we are testing the ability of document to be filled on platform
{% enddocs %}

{% docs deel_public_contract_requirements__deel_fillable %}
Whether a contract requirement is fillable through Deel’s platform or not.
{% enddocs %}

{% docs deel_public_contract_requirements__is_required_for_payroll %}
Boolean showing whether it is required for payroll
{% enddocs %}

{% docs deel_public_contract_requirements__is_required_in_30_days %}
Boolean showing whether it is required in 30 days
{% enddocs %}

{% docs deel_public_contract_requirements__is_obsolete %}
Whether is obsolete
{% enddocs %}

{% docs deel_public_contract_requirements__exclude_for_global_payroll %}
Whether to exclude for global payroll
{% enddocs %}

{% docs deel_public_contract_requirements__long_description %}
Long description of contract requirement
{% enddocs %}

{% docs deel_public_contract_requirements__created_at %}
When the contract requirement was created
{% enddocs %}

{% docs deel_public_contract_requirements__updated_at %}
When the contract requirement was last updated
{% enddocs %}

# stg_deel_public__draft_contracts

{% docs deel_public_draft_contracts__draft_contract_id %}
PK of the table
{% enddocs %}

{% docs deel_public_draft_contracts__contract_id %}
If defined, this draft contract is now a real contract
{% enddocs %}

{% docs deel_public_draft_contracts__organization_id %}
Organization who owns this draft contract
{% enddocs %}

{% docs deel_public_draft_contracts__integration_type %}
Type of the integration
{% enddocs %}

{% docs deel_public_draft_contracts__draft_name %}
Name of the draft contract
{% enddocs %}

{% docs deel_public_draft_contracts__contract_type %}
Contract type
{% enddocs %}

{% docs deel_public_draft_contracts__data %}
SENSITIVE Data to be used when creating the contract
{% enddocs %}

{% docs deel_public_draft_contracts__created_at %}
Timestamp of creation
{% enddocs %}

{% docs deel_public_draft_contracts__updated_at %}
Timestamp of update
{% enddocs %}

# stg_deel_public__invites

{% docs deel_public_invites__invite_id %}
PK of the table
{% enddocs %}

{% docs deel_public_invites__inviter_id %}
The id of the client sending the invitation
{% enddocs %}

{% docs deel_public_invites__invitee_id %}
The id of the client receiving the invitation
{% enddocs %}

{% docs deel_public_invites__work_statement_id %}
The id of the work statement for which the signing invitation was sent
{% enddocs %}

{% docs deel_public_invites__message %}
The message included in the invite
{% enddocs %}

{% docs deel_public_invites__created_at %}
The timestamp when the invite was created
{% enddocs %}

{% docs deel_public_invites__updated_at %}
The timestamp when the invite was updated
{% enddocs %}

# stg_deel_public__timeoffs

{% docs deel_public_timeoffs__id %}
PK of the table
{% enddocs %}

{% docs deel_public_timeoffs__contract_id %}
The id of contract
{% enddocs %}

{% docs deel_public_timeoffs__status %}
Status of time off
{% enddocs %}

{% docs deel_public_timeoffs__reason %}
Reason of timeoff
{% enddocs %}

{% docs deel_public_timeoffs__is_paid %}
Will contractor receive money during his time off?
{% enddocs %}

{% docs deel_public_timeoffs__start_at %}
Start date of time off
{% enddocs %}

{% docs deel_public_timeoffs__end_at %}	
End date of time off
{% enddocs %}

{% docs deel_public_timeoffs__created_at %}
The timestamp when the timeoff was created
{% enddocs %}

{% docs deel_public_timeoffs__updated_at %}
The timestamp when the timeoff was updated
{% enddocs %}

# stg_deel_public__admin_role_requests

{% docs stg_deel_public__admin_role_requests__admin_role_request_id %}
Id of the Admin role access request for the admin tool
{% enddocs %}

{% docs stg_deel_public__admin_role_requests__user_id %}
The user id of the user who is supposed to get the approval
{% enddocs %}

{% docs stg_deel_public__admin_role_requests__status %}
Status of the request - was it approved, rejected, pending,etc
{% enddocs %}

{% docs stg_deel_public__admin_role_requests__expiration_date %}
When this request will expire
{% enddocs %}

{% docs stg_deel_public__admin_role_requests__created_at %}
When the record was created
{% enddocs %}

{% docs stg_deel_public__admin_role_requests__updated_at %}
When the record was updated
{% enddocs %}

# stg_deel_public__admin_role_approvals

{% docs stg_deel_public__admin_role_approvals__admin_role_approval_id %}
Id of the approval for Admin access.
{% enddocs %}

{% docs stg_deel_public__admin_role_approvals__approver_id %}
The user id of the person who has to approve the request. There might be multiple approvers for the same request
{% enddocs %}

{% docs stg_deel_public__admin_role_approvals__admin_role_request_id %}
The id of the request_id. This field is used to join to admin_role_requests
{% enddocs %}

{% docs stg_deel_public__admin_role_approvals__approved_at %}
The date at which the request for this specific approver was approved
{% enddocs %}

{% docs stg_deel_public__admin_role_approvals__rejected_at %}
The date at which the request for this specific approver was rejected
{% enddocs %}

# stg_deel_public__database_model_details

{% docs stg_deel_public_database_model_details__id %}
Id for the table in the database
{% enddocs %}

{% docs stg_deel_public_database_model_details__table_db %}
Custom categorization by source table, helps for viewing results as a union
{% enddocs %}

{% docs stg_deel_public_database_model_details__table_schema %}
Schema of the source table in RAW
{% enddocs %}

{% docs stg_deel_public_database_model_details__table_name %}
Table name
{% enddocs %}

{% docs stg_deel_public_database_model_details__column_name %}
Column name
{% enddocs %}

{% docs stg_deel_public_database_model_details__data_type %}
Data type of given column
{% enddocs %}

{% docs stg_deel_public_database_model_details__comment %}
Description provided for the column
{% enddocs %}


# stg_deel_public__worker_document_submissions

{% docs deel_public_worker_document_submissions__worker_document_submission_id %}
PK of the table
{% enddocs %}

{% docs deel_public_worker_document_submissions__worker_document_requirement_id %}
Reference to the Worker Document Requirement entity
{% enddocs %}

{% docs deel_public_worker_document_submissions__profile_id %}
Reference to the Profile whom the document belongs to
{% enddocs %}

{% docs deel_public_worker_document_submissions__hris_profile_id %}
Reference to the HRIS Profile whom the document belongs to
{% enddocs %}

{% docs deel_public_worker_document_submissions__status %}
Indicates the state of the submission
{% enddocs %}

{% docs deel_public_worker_document_submissions__created_at %}
Timestamp when the submission is created
{% enddocs %}

{% docs deel_public_worker_document_submissions__updated_at %}
Timestamp when the submission is updated
{% enddocs %}

# stg_deel_public__worker_document_signatures

{% docs deel_public_worker_document_signatures__worker_document_submission_id %}
PK of the table
{% enddocs %}

{% docs deel_public_worker_document_signatures__worker_document_requirement_id %}
Reference to the Worker Document Requirement entity
{% enddocs %}

{% docs deel_public_worker_document_signatures__profile_id %}
Reference to the Profile that signs the document. This is added just to keep track of the hiring type, it will be deprecated. Use the HRIS Profile instead
{% enddocs %}

{% docs deel_public_worker_document_signatures__hris_profile_id %}
Reference to the HRIS Profile whom the document belongs to
{% enddocs %}

{% docs deel_public_worker_document_signatures__employee_signature %}
Signature of the employee, sensitive.
{% enddocs %}

{% docs deel_public_worker_document_signatures__ip %}
IP address during document signing, sensitive.
{% enddocs %}

{% docs deel_public_worker_document_signatures__sign_date_time %}
Date when the document was signed by the employee.
{% enddocs %}


# stg_deel_public__legal_entity_document_submission_checks
{% docs stg_deel_public__legal_entity_document_submission_checks__legal_entity_document_submission_checks_id %}
unique key
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_submission_checks__legal_entity_document_submission_id %}
reference to the legal entity document submission entity
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_submission_checks__check_type %}
indicates the type of check	
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_submission_checks__is_checked %}
indicates if the check is compliant
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_submission_checks__description %}
the displayable description of custom check
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_submission_checks__created_at %}
when entry was created
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_submission_checks___fivetran_synced %}
when fivetran synced
{% enddocs %}

# stg_deel_public__legal_entity_document_requirement_locations

{% docs stg_deel_public__legal_entity_document_requirement_locations__legal_entity_document_requirement_id %}
unique key
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_requirement_locations__legal_entity_document_requirement_locations_id %}
reference to the legal entity document requirement entity
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_requirement_locations__country %}
the country that the legal entity document requirement is applicable
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_requirement_locations__province %}
the provinces that the legal entity document requirement is applicable
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_requirement_locations__created_at %}
when entry was created
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_requirement_locations___fivetran_synced %}
when fivetran synced
{% enddocs %}

# stg_deel_public__legal_entity_document_requirements
{% docs stg_deel_public__legal_entity_document_requirements__legal_entity_document_requirements_id %}
x
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_requirements__legal_entity_document_requirements_oid %}
system public id
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_requirements__template_file_id %}
contains the template of the document. indicates the reference of file entity
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_requirements__description %}
the displayable but optional description
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_requirements__enabled_submitters %}
whom is allowed to submit the documents
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_requirements__hidden_for_onboarded_legal_entities %}
indicates if requirement must be hidden for onboarded legal entities
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_requirements__name %}
the displayable name of document
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_requirements__ownership_email %}
email of requirement’s owner
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_requirements__ownership_name %}
name of requirement’s owner
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_requirements__payroll_provider_settings %}
indicates if it is applicable for existing or non-existing payroll provider
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_requirements__product_type %}
the applicable product type of requirement
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_requirements__reference_url %}
the reference link to guide user
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_requirements__is_approval_required %}
indicates if the submitted documents of requirement requires approvement
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_requirements__is_submission_required %}
indicates if the submission of documents is required
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_requirements__target_entities %}
what legal entities will receive the requiremen
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_requirements__applicable_at %}
the moment that the requirement is applicable
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_requirements__created_at %}
when entry was created
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_requirements__disabled_at %}
when the requirement was disabled
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_requirements__published_at %}
when the requirement was published
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_requirements__updated_at %}
when was the last update of the entry
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_requirements__fivetran_synced %}
when fivetran synced
{% enddocs %}

# stg_deel_public__legal_entity_document_submission_files
{% docs stg_deel_public__legal_entity_document_submission_files__legal_entity_document_submission_files_id %}
unique key
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_submission_files__file_id %}
reference to the uploaded file
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_submission_files__legal_entity_document_submission_id %}
reference to the legal entity document submission entity
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_submission_files__fivetran_synced %}
when fivetran synced
{% enddocs %}

# stg_deel_public__legal_entity_document_submissions
{% docs stg_deel_public__legal_entity_document_submissions__legal_entity_document_submissions_id %}
unique key
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_submissions__legal_entity_id %}
reference to the legalentity model
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_submissions__legal_entity_document_submissions_oid %}
system public id
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_submissions__legal_entity_document_requirement_id %}
reference to the legal entity document requirement entity
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_submissions__parent_legal_entity_document_submission_id %}
indicates the relation of a previous submission. reference to the itself.
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_submissions__reviewed_by_user_id %}
who last reviewed the document. reference to the user model.
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_submissions__submitted_by_profile_id %}
who submitted the document. reference to the profile model.
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_submissions__rejection_reason %}
reason of rejected status
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_submissions__status %}
indicates the status of the submission
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_submissions__submission_reason %}
reason why documents were (re)submitted
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_submissions__archived_at %}
when the document was archived
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_submissions__created_at %}
when entry was created
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_submissions__reviewed_at %}
when the document was reviewed
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_submissions__updated_at %}
when was the last update of the entry
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_submissions__fivetran_synced %}
x
{% enddocs %}

# stg_deel_public__legal_entity_document_requirement_checks

{% docs stg_deel_public__legal_entity_document_requirement_checks__legal_entity_document_requirement_checks_id %}
unique key
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_requirement_checks__legal_entity_document_requirement_id %}
reference to the legal entity document requirement entity
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_requirement_checks__description %}
the displayable description of custom check
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_requirement_checks__created_at %}
when entry was created
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_requirement_checks__updated_at %}
when was the last update of the entry
{% enddocs %}

{% docs stg_deel_public__legal_entity_document_requirement_checks__fivetran_synced %}
when fivetran synced
{% enddocs %}

# stg_deel_public__payroll_packages

{% docs stg_deel_public__payroll_packages__icp_id %}
ICP ID of payroll package
{% enddocs %}

{% docs stg_deel_public__payroll_packages__legal_entity_id %}
Payroll package entity ID
{% enddocs %}

{% docs stg_deel_public__payroll_packages__payroll_event_external_id %}
Payroll package event ID
{% enddocs %}

{% docs stg_deel_public__payroll_packages__payroll_event_id %}
Payroll package event ID
{% enddocs %}

{% docs stg_deel_public__payroll_packages__payroll_package_id %}
Primary key
{% enddocs %}

{% docs stg_deel_public__payroll_packages__rejecter_id %}
Payroll package rejecter ID
{% enddocs %}

{% docs stg_deel_public__payroll_packages__uploader_id %}
Payroll package uploaded ID
{% enddocs %}

{% docs stg_deel_public__payroll_packages__ai_extraction_summary %}
""
{% enddocs %}

{% docs stg_deel_public__payroll_packages__correction_reason %}
""
{% enddocs %}

{% docs stg_deel_public__payroll_packages__country %}
""
{% enddocs %}

{% docs stg_deel_public__payroll_packages__description %}
""
{% enddocs %}

{% docs stg_deel_public__payroll_packages__discrepancy_reason %}
""
{% enddocs %}

{% docs stg_deel_public__payroll_packages__file %}
""
{% enddocs %}

{% docs stg_deel_public__payroll_packages__is_correction %}
""
{% enddocs %}

{% docs stg_deel_public__payroll_packages__number_of_employees %}
Number of employees in the payroll package type payslips and global payslips packages
{% enddocs %}

{% docs stg_deel_public__payroll_packages__number_of_payslips %}
Number of payslips in the payroll package type payslips and global payslips packages
{% enddocs %}

{% docs stg_deel_public__payroll_packages__package_type %}
Payroll package type
{% enddocs %}

{% docs stg_deel_public__payroll_packages__payroll_event_external_reference %}
Payroll cycle reference from the payroll package in the form of payroll type (weekly, monthly, offycle, etc) and payroll cycle date
{% enddocs %}

{% docs stg_deel_public__payroll_packages__payroll_event_external_type %}
Payroll type (weekly, monthly, offycle, etc)
{% enddocs %}

{% docs stg_deel_public__payroll_packages__publish_comment %}
""
{% enddocs %}

{% docs stg_deel_public__payroll_packages__synced_payslips_with_sftp %}
""
{% enddocs %}

{% docs stg_deel_public__payroll_packages__upload_status %}
Payroll package upload status
{% enddocs %}

{% docs stg_deel_public__payroll_packages__created_at %}
Payroll package creation timestamp
{% enddocs %}

{% docs stg_deel_public__payroll_packages__deleted_at %}
Timestamp of when the payroll package was deleted
{% enddocs %}

{% docs stg_deel_public__payroll_packages__published_at %}
Timestamp of when the payroll package was published
{% enddocs %}

{% docs stg_deel_public__payroll_packages__updated_at %}
Timestamp of when the payroll package was updated
{% enddocs %}

{% docs stg_deel_public__payroll_packages__uploaded_at %}
Timestamp of when the payroll package was uploaded
{% enddocs %}

{% docs stg_deel_public__payroll_packages__work_cycle_end_date %}
Work cycle end date
{% enddocs %}

{% docs stg_deel_public__payroll_packages__work_cycle_start_date %}
Work cycle end date
{% enddocs %}

{% docs stg_deel_public__payroll_packages__customer_deliverable_id %}
FK for customer deliverable table
{% enddocs %}

# stg_deel_public__withdrawal

{% docs stg_deel_public__withdrawal__withdrawal_id %}
Primary key
{% enddocs %}

{% docs stg_deel_public__withdrawal__automation_rule_id %}
Link to automation rule table
{% enddocs %}

{% docs stg_deel_public__withdrawal__transaction_id %}
Link to transaction table
{% enddocs %}

{% docs stg_deel_public__withdrawal__external_transaction_id %}
Link to transaction table or external transaction id ref
{% enddocs %}

{% docs stg_deel_public__withdrawal__withdrawal_method %}
Link to withdrawal method table
{% enddocs %}

{% docs stg_deel_public__withdrawal__client_method %}
Link to client method table
{% enddocs %}

{% docs stg_deel_public__withdrawal__account_number %}
Withdrawal account number
{% enddocs %}

{% docs stg_deel_public__withdrawal__payments_method_uuid %}
References method in payments service payment.method.uuid
{% enddocs %}

{% docs stg_deel_public__withdrawal__status %}
Withdrawal status: 'cancelled', 'failed', 'paid', 'pending', 'processing'
{% enddocs %}

{% docs stg_deel_public__withdrawal__reference %}
Text withdrawal reference
{% enddocs %}

{% docs stg_deel_public__withdrawal__payment_method %}
PAyment method: 'bank_transfer', 'coinbase', 'deel_card', 'eth', 'pay_pal', 'payoneer', 'revolut', 'transferwise'
{% enddocs %}

{% docs stg_deel_public__withdrawal__used_psp %}
Used payment service provider - Transaction PSP if used
{% enddocs %}

{% docs stg_deel_public__withdrawal__purpose %}
Withdrawal purpose: 'client_refund' or 'contractor_payment'
{% enddocs %}

{% docs stg_deel_public__withdrawal__approval_required_reason %}
If approval is required, why
{% enddocs %}

{% docs stg_deel_public__withdrawal__type %}
Type of payment
{% enddocs %}

{% docs stg_deel_public__withdrawal__city %}
Withdrawal address city
{% enddocs %}

{% docs stg_deel_public__withdrawal__state %}
Withdrawal address state
{% enddocs %}

{% docs stg_deel_public__withdrawal__post_code %}
Withdrawal address postal code
{% enddocs %}

{% docs stg_deel_public__withdrawal__country %}
Withdrawal address country
{% enddocs %}

{% docs stg_deel_public__withdrawal__currency %}
Withdrawal currency
{% enddocs %}

{% docs stg_deel_public__withdrawal__settlement_currency %}
Currency used to pay for withdrawal - Currency Deel actually used for this transaction from Deel account
{% enddocs %}

{% docs stg_deel_public__withdrawal__beneficiary_name %}
Name of the beneficiary of the withdrawal
{% enddocs %}

{% docs stg_deel_public__withdrawal__ict_card_brand %}
Brand of card used for instant_card_transfer (ict) payment method

VISA, MC (i.e. Mastercard), masked_card_number, null
masked_card_number is labelled when the card number that is ingested is masked/redacted, e.g. "**** **** **** 1234", and so we are unable to label otherwise.
{% enddocs %}

{% docs stg_deel_public__withdrawal__settlement_amount %}
Amount of sent money - Amount Deel actually used for this transaction from Deel account
{% enddocs %}

{% docs stg_deel_public__withdrawal__revenue %}
Amount of revenue - revenue generated (manual field)
{% enddocs %}

{% docs stg_deel_public__withdrawal__skip_fees %}
If the fees should be skipped in payment service
{% enddocs %}

{% docs stg_deel_public__withdrawal__paid_at %}
Timestamp when the withdrawal was paid out
{% enddocs %}

{% docs stg_deel_public__withdrawal__created_at %}
Timestamp when the withdrawal record was created
{% enddocs %}

{% docs stg_deel_public__withdrawal__updated_at %}
Timestamp when the withdrawal record was last updated
{% enddocs %}

{% docs stg_deel_public__withdrawal__payload %}
JSON of withdrawal info
{% enddocs %}

{% docs stg_deel_public__withdrawal__rates %}
JSON of conversion rates
{% enddocs %}


# stg_deel_public__client_payroll_input_file

{% docs stg_deel_public__client_payroll_input_file__client_payroll_input_file_id %}
Primary key for the table
{% enddocs %}

{% docs stg_deel_public__client_payroll_input_file__legal_entity_id %}
The legal entity this file is attached to
{% enddocs %}

{% docs stg_deel_public__client_payroll_input_file__payroll_automation_external_id %}
ID of the related payroll file automation on EMS
{% enddocs %}

{% docs stg_deel_public__client_payroll_input_file__payroll_event_external_id %}
ID of the related event on EMS
{% enddocs %}

{% docs stg_deel_public__client_payroll_input_file__public_id %}
Unique public uuid identifier
{% enddocs %}

{% docs stg_deel_public__client_payroll_input_file__uploader_id %}
ID of the uploader, references uploader_id in payroll_packages table
{% enddocs %}

{% docs stg_deel_public__client_payroll_input_file__automation_result %}
Log of automation result
{% enddocs %}

{% docs stg_deel_public__client_payroll_input_file__file_description %}
Description of the file
{% enddocs %}

{% docs stg_deel_public__client_payroll_input_file__file_key %}
Key of the file as stored on S3
{% enddocs %}

{% docs stg_deel_public__client_payroll_input_file__file_name %}
Name of the file as stored on S3
{% enddocs %}

{% docs stg_deel_public__client_payroll_input_file__file_status %}
Status of the file
{% enddocs %}

{% docs stg_deel_public__client_payroll_input_file__file_type %}
Type of the payroll input file based on predefined ENUM values
{% enddocs %}

{% docs stg_deel_public__client_payroll_input_file__created_at %}
Timestamp of when the record was created
{% enddocs %}

{% docs stg_deel_public__client_payroll_input_file__deleted_at %}
Timestamp of when the record was soft deleted
{% enddocs %}

{% docs stg_deel_public__client_payroll_input_file__updated_at %}
Timestamp of when the record was last updated
{% enddocs %}


# stg_deel_public__fee_balance_transactions

{% docs stg_deel_public__fee_balance_transactions__fee_balance_transaction_id %}
Primary key
{% enddocs %}

{% docs stg_deel_public__fee_balance_transactions__invoice_id %}
Reference to the invoice id that generated this transaction.
It could be the invoice of the prepaid billing contract or the invoice of the fee.
References `public.invoice`
{% enddocs %}

{% docs stg_deel_public__fee_balance_transactions__organization_id %}
Organization id of the organization that generated this transaction.
References `public.organizations`
{% enddocs %}

{% docs stg_deel_public__fee_balance_transactions__type %}
type of the transaction.

 * prepaid_billing_funding is the transaction corresponding to accreditation of what client paid for fees upfront plus a benefit agreed with a sales person, 
 * fee_credit is credit granted by deel to incentivize the client to try deel products, 
 * prepaid_billing_expired_credit correspond to a transaction related with remove remaining credit when contract due,
 * fee_debit is the transaction corresponding to the debit of the fee
{% enddocs %}

{% docs stg_deel_public__fee_balance_transactions__amount %}
amount of the transaction, can be positive or negative depending on the type of the transaction
{% enddocs %}

{% docs stg_deel_public__fee_balance_transactions__created_at %}
Timestamp when the fee balance transaction record was created
{% enddocs %}

{% docs stg_deel_public__fee_balance_transactions__updated_at %}
Timestamp when the fee balance transaction record was last updated
{% enddocs %}

{% docs stg_deel_public__fee_balance_transactions__canceled_at %}
Timestamp when the fee balance transaction record was canceled
{% enddocs %}


# stg_deel_public__organization_settings

{% docs stg_deel_public__organization_settings__organization_id %}
"Reference to organization table"
{% enddocs %}

{% docs stg_deel_public__organization_settings__organization_settings_id %}
"primary key"
{% enddocs %}

{% docs stg_deel_public__organization_settings__key %}
"key to identify the setting"
{% enddocs %}

{% docs stg_deel_public__organization_settings__value %}
"setting value"
{% enddocs %}

{% docs stg_deel_public__organization_settings__created_at %}
""
{% enddocs %}

{% docs stg_deel_public__organization_settings__updated_at %}
""
{% enddocs %}

{% docs stg_deel_public__organization_settings___fivetran_synced %}
""
{% enddocs %}

# stg_deel_public__organization_products_of_interests

{% docs stg_deel_public__organization_products_of_interests__created_by_id %}
"reference to the Profile entity who created the entry"
{% enddocs %}

{% docs stg_deel_public__organization_products_of_interests__organization_id %}
""
{% enddocs %}

{% docs stg_deel_public__organization_products_of_interests__product_of_interest_id %}
""
{% enddocs %}

{% docs stg_deel_public__organization_products_of_interests__product_name %}
"the selected product that user are interested during the signup"
{% enddocs %}

{% docs stg_deel_public__organization_products_of_interests__created_at %}
""
{% enddocs %}

{% docs stg_deel_public__organization_products_of_interests___fivetran_synced %}
""
{% enddocs %}

# stg_deel_public__equity_types

{% docs deel_public_equity_types__equity_type_id %}
PK of the table
{% enddocs %}

{% docs deel_public_equity_types__public_id %}
System public id
{% enddocs %}

{% docs deel_public_equity_types__organization_id %}
Reference to the Organization entity
{% enddocs %}

{% docs deel_public_equity_types__name %}
The displayable name of Equity type
{% enddocs %}

{% docs deel_public_equity_types__order_number %}
Order of the Equity type
{% enddocs %}

{% docs deel_public_equity_types__created_at %}
Timestamp when this record created
{% enddocs %}

{% docs deel_public_equity_types__updated_at %}
Timestamp when this record updated
{% enddocs %}

# stg_deel_public__equity_grant_types

{% docs deel_public_equity_grant_types__equity_grant_type_id %}
PK of the table
{% enddocs %}

{% docs deel_public_equity_grant_types__public_id %}
System public id
{% enddocs %}

{% docs deel_public_equity_grant_types__organization_id %}
Reference to the Organization entity
{% enddocs %}

{% docs deel_public_equity_grant_types__name %}
The displayable name of Grant type
{% enddocs %}

{% docs deel_public_equity_grant_types__order_number %}
Order of the Equity grant type
{% enddocs %}

{% docs deel_public_equity_grant_types__created_at %}
Timestamp when this record created
{% enddocs %}

{% docs deel_public_equity_grant_types__updated_at %}
Timestamp when this record updated
{% enddocs %}


# stg_deel_public__equity_files

{% docs deel_public_equity_files__file_id %}
PK of the table
{% enddocs %}

{% docs deel_public_equity_files__equity_id %}
Id of the equity. Link to the equity table
{% enddocs %}

{% docs deel_public_equity_files__created_at %}
Timestamp when this record created
{% enddocs %}

{% docs deel_public_equity_files__updated_at %}
Timestamp when this record updated
{% enddocs %}

{% docs deel_public_equity_files__deleted_at %}
Timestamp when this record deleted
{% enddocs %}


# stg_deel_public__equities

{% docs stg_deel_public__equities__equity_id %}
PK of the table
{% enddocs %}

{% docs stg_deel_public__equities__equity_grant_type_id %}
Reference to the Equity Grant Type entity
{% enddocs %}

{% docs stg_deel_public__equities__equity_type_id %}
Reference to the Equity Type entity
{% enddocs %}

{% docs stg_deel_public__equities__hris_profile_id %}
Reference to the Hris Profile entity
{% enddocs %}

{% docs stg_deel_public__equities__organization_id %}
Reference to the Organization entity
{% enddocs %}

{% docs stg_deel_public__equities__public_id %}
Sytem public ID
{% enddocs %}

{% docs stg_deel_public__equities__additional_grant_requirements_and_restrictions %}
Additional requirements and restrictions for the Equity grant
{% enddocs %}

{% docs stg_deel_public__equities__cliff_period %}
The period in month that the employee has to wait before the first tranche is vested
{% enddocs %}

{% docs stg_deel_public__equities__exercise_price %}
Price for exercising the vested Equity
{% enddocs %}

{% docs stg_deel_public__equities__exercise_price_currency %}
The unique 3-letter currency code for exercise price, foreign key to the currency table
{% enddocs %}

{% docs stg_deel_public__equities__grant_name %}
The displayable name of Equity Grant
{% enddocs %}

{% docs stg_deel_public__equities__grant_status %}
Status of the Equity grant
{% enddocs %}

{% docs stg_deel_public__equities__option_expiration %}
Date when the Equity grant expires
{% enddocs %}

{% docs stg_deel_public__equities__other_information %}
Other information
{% enddocs %}

{% docs stg_deel_public__equities__quantity %}
Quantity of the granted Equity
{% enddocs %}

{% docs stg_deel_public__equities__tranches %}
The number of month tranches the Equity grant is divided in
{% enddocs %}

{% docs stg_deel_public__equities__source %}
Source of the equity grant. Third party or Deel.
{% enddocs %}

{% docs stg_deel_public__equities__value %}
Total value of the granted Equity
{% enddocs %}

{% docs stg_deel_public__equities__value_currency %}
The unique 3-letter currency code for value, foreign key to the currency table
{% enddocs %}

{% docs stg_deel_public__equities__vesting_length %}
The number of month of the Equity grant vesting period
{% enddocs %}

{% docs stg_deel_public__equities__vesting_start_date %}
The date when the Equity grant starts to being vested
{% enddocs %}

{% docs stg_deel_public__equities__created_at %}
Date when the Equity type was created
{% enddocs %}

{% docs stg_deel_public__equities__deleted_at %}
Date when the Equity type was updated
{% enddocs %}

{% docs stg_deel_public__equities__grant_date %}
Date of the Equity grant
{% enddocs %}

{% docs stg_deel_public__equities__updated_at %}
Date when the Equity type was deleted
{% enddocs %}

# stg_deel_public__admin_product_reviews

{% docs stg_deel_public__admin_product_reviews__admin_product_review_id %}
"unique key"
{% enddocs %}

{% docs stg_deel_public__admin_product_reviews__user_id %}
"foreign key which connects to the users table"
{% enddocs %}

{% docs stg_deel_public__admin_product_reviews__action %}
"action after which review was submitted"
{% enddocs %}

{% docs stg_deel_public__admin_product_reviews__category %}
"category of the product"
{% enddocs %}

{% docs stg_deel_public__admin_product_reviews__data %}
"different json data valuable for the review"
{% enddocs %}

{% docs stg_deel_public__admin_product_reviews__message %}
"message which was submitted with the review"
{% enddocs %}

{% docs stg_deel_public__admin_product_reviews__message_category %}
"category of the product"
{% enddocs %}

{% docs stg_deel_public__admin_product_reviews__product %}
"product name"
{% enddocs %}

{% docs stg_deel_public__admin_product_reviews__rating %}
"rating of the review"
{% enddocs %}

{% docs stg_deel_public__admin_product_reviews__team_name %}
"team that owns the review"
{% enddocs %}

{% docs stg_deel_public__admin_product_reviews__created_at %}
"Date when the record was created"
{% enddocs %}

{% docs stg_deel_public__admin_product_reviews__updated_at %}
"Date when the record was updated"
{% enddocs %}

{% docs stg_deel_public__admin_product_reviews___fivetran_deleted %}
""
{% enddocs %}

{% docs stg_deel_public__admin_product_reviews___fivetran_synced %}
""
{% enddocs %}


# stg_deel_public__invoice_data_dumps

{% docs stg_deel_public__invoice_data_dumps__data_dump_id %}
Primary key
{% enddocs %}

{% docs stg_deel_public__invoice_data_dumps__invoice_id %}
Foreign key to public.invoice
{% enddocs %}

{% docs stg_deel_public__invoice_data_dumps__po_number %}
Purchase ORder (PO) number attached to invoice
{% enddocs %}

{% docs stg_deel_public__invoice_data_dumps__created_at %}
Timestamp of when the record was created
{% enddocs %}

{% docs stg_deel_public__invoice_data_dumps__updated_at %}
Timestamp of when the record was last updated
{% enddocs %}


# stg_deel_public__transactions

{% docs stg_deel_public__transactions__transaction_id %}
PRimary key
{% enddocs %}

{% docs stg_deel_public__transactions__profile_id %}
References public.profile.id
{% enddocs %}

{% docs stg_deel_public__transactions__contract_id %}
References public.contract.id
{% enddocs %}

{% docs stg_deel_public__transactions__advance_id %}
References public.advances.id
{% enddocs %}

{% docs stg_deel_public__transactions__item_id %}
optional id of any entity related to transaction Invoice->id | Profile->id | uuid
{% enddocs %}

{% docs stg_deel_public__transactions__deel_card_tx_id %}
transaction id from deel cards DB
{% enddocs %}

{% docs stg_deel_public__transactions__repayment_id %}
References public.repayments.id
{% enddocs %}

{% docs stg_deel_public__transactions__transaction_type %}
pay in or pay out type of transaction
{% enddocs %}

{% docs stg_deel_public__transactions__currency %}
currency of transaction
{% enddocs %}

{% docs stg_deel_public__transactions__pending %}
true if this transaction is still pending and was not completed yet
{% enddocs %}

{% docs stg_deel_public__transactions__amount %}
amount in USD
{% enddocs %}

{% docs stg_deel_public__transactions__completed_at %}
Timestamp when transaction is completed
{% enddocs %}

{% docs stg_deel_public__transactions__created_at %}
Timestamp when the transaction record was created
{% enddocs %}

{% docs stg_deel_public__transactions__updated_at %}
Timestamp when the transaction record was last updated 
{% enddocs %}

{% docs stg_deel_public__transactions__deleted_at %}
Timestamp when the transaction record was soft-deleted
{% enddocs %}

{% docs stg_deel_public__transactions___fivetran_synced %}
Timestamp when the record was synced via Fivetran
{% enddocs %}


# stg_deel_public__invoice

{% docs stg_deel_public__invoice__invoice_id %}
Primary key
{% enddocs %}

{% docs stg_deel_public__invoice__contract_id %}
References public.contract.id
{% enddocs %}

{% docs stg_deel_public__invoice__contractor_profile_id %}
References public.profile.id for contractor profile type
{% enddocs %}

{% docs stg_deel_public__invoice__profile_id %}
References public.profile.id
{% enddocs %}

{% docs stg_deel_public__invoice__root_invoice_id %}
When not null, this is the root invoice when part of a mass-payment invoice.

Typically (most of the time), the root invoice corresponds to what Engineering defines as a parent invoice (i.e. a wrapper invoice for mass payments).
However, the root invoice for child credit note invoices is a refund statement invoice. For analytics purposes, we also consider refund statements to be parent invoices.
Also note, refund statements are only issued for child credit notes when the original invoice was paid by the client (and wasn't credited while in pending status)

See the definition for is_parent_invoice for more information.
{% enddocs %}

{% docs stg_deel_public__invoice__transaction_id %}
Reference to transaction table (incoming transaction for client balance), public.transaction.id
{% enddocs %}

{% docs stg_deel_public__invoice__contractor_tx_id %}
Reference to transaction table (outgoing transaction to contractor balance), public.transaction.id
{% enddocs %}

{% docs stg_deel_public__invoice__organization_id %}
References public.organization.id
{% enddocs %}

{% docs stg_deel_public__invoice__team_id %}
References public.teams.id
{% enddocs %}

{% docs stg_deel_public__invoice__eor_team_id %}
References public.teams.id
{% enddocs %}

{% docs stg_deel_public__invoice__payment_method_id %}
References public.paymentmethods.id
{% enddocs %}

{% docs stg_deel_public__invoice__organization_payment_terms_id %}
referencing the organization payment terms used to calculate the statement due date, public.organization_payment_terms.id
{% enddocs %}

{% docs stg_deel_public__invoice__reactivated_invoice_id %}
id of new invoice created on reactivation
{% enddocs %}

{% docs stg_deel_public__invoice__automation_rule_id %}
References public.automationrules.id
{% enddocs %}

{% docs stg_deel_public__invoice__autopay_rule_id %}
References public.automationrules.id
{% enddocs %}

{% docs stg_deel_public__invoice__invoice_oid %}
alphanumeric id (also used as slug name for invoice)
{% enddocs %}

{% docs stg_deel_public__invoice__autopilot_root_invoice_id %}

{% enddocs %}

{% docs stg_deel_public__invoice__recipient_legal_entity_id %}
Legal entity id of invoice recipient, public.legalentities.id
{% enddocs %}

{% docs stg_deel_public__invoice__moved_to_processing_by_user_id %}
References public.users.id
{% enddocs %}

{% docs stg_deel_public__invoice__sender_legal_entity_id %}
Legal entity id of invoice sender, public.legalentities.id
{% enddocs %}

{% docs stg_deel_public__invoice__proof_of_payment_file_id %}
References public.files.id
{% enddocs %}

{% docs stg_deel_public__invoice__shield_msa_invoice_id %}
Shield msa invoice id. References public.invoice.id.
{% enddocs %}

{% docs stg_deel_public__invoice__external_transaction_id %}
External payment system transaction id from stripe | paypal | wire transfer ref
{% enddocs %}

{% docs stg_deel_public__invoice__refund_for %}
this invoice refunds the invoice with the mentioned id
{% enddocs %}

{% docs stg_deel_public__invoice__source_of_revenue %}
If revenue is from invoice total or only certain items on it
{% enddocs %}

{% docs stg_deel_public__invoice__skipped_reason %}
The reason why an invoice was skipped
{% enddocs %}

{% docs stg_deel_public__invoice__credit_reason %}
Reason for a credit note to be created
{% enddocs %}

{% docs stg_deel_public__invoice__type %}
Invoice type
{% enddocs %}

{% docs stg_deel_public__invoice__status %}
Original status of the invoice in deel admin, won't match the client platform, so use receivable status for any reporting

invoice status: 
 * cancelled - cancelled invoice
 * credited
 * failed
 * open
 * paid - payment received
 * pending - waiting for payment
 * processed
 * processing
 * preprocessing - in process of payment processing - paid but not yet confirmed, 
 * refunded
 * skipped - we should no longer be seeing skipped statuses. It was a historical workaround that removed the need for clients to pay for invoices, however nowadays for issued invoices, we should always be negating them via issuing credit note instead (moving them to credited status if the invoice has not been paid yet)
{% enddocs %}

{% docs stg_deel_public__invoice__shield_shielded_status %}

{% enddocs %}

{% docs stg_deel_public__invoice__currency %}
currency to use for invoice (contract currency)
{% enddocs %}

{% docs stg_deel_public__invoice__payment_currency %}
currency to use for receipts (client paid)
{% enddocs %}

{% docs stg_deel_public__invoice__payment_method %}
method used to pay for this invoice
{% enddocs %}

{% docs stg_deel_public__invoice__approval_required_reason %}
Reason for approval being required
{% enddocs %}

{% docs stg_deel_public__invoice__filename %}
custom filename to use
{% enddocs %}

{% docs stg_deel_public__invoice__ref %}
external invoice reference
{% enddocs %}

{% docs stg_deel_public__invoice__description %}
Extra text description to show in list
{% enddocs %}

{% docs stg_deel_public__invoice__payment_method_type %}
Type of payment method.

* pull: Deel initiates payment, e.g. automatic debit, etc.
* push: client initiates payment, e.g. Deel gives client payment information and client transfers money from their bank using that information
{% enddocs %}

{% docs stg_deel_public__invoice__cancellation_reason %}
Reason for invoice cancellation
{% enddocs %}

{% docs stg_deel_public__invoice__shield_exchange_fee %}
shield exchange fee determined by payment method currency
{% enddocs %}

{% docs stg_deel_public__invoice__sub_total %}
sum of the amounts of hourly and service reports
{% enddocs %}

{% docs stg_deel_public__invoice__total_tax %}
sum of line level taxes associated with hourly and service reports (in line_item_taxes table)
{% enddocs %}

{% docs stg_deel_public__invoice__amount %}
subTotal + totalTax: sum of the hourly and service report amounts and corresponding line level taxes
{% enddocs %}

{% docs stg_deel_public__invoice__payment_amount %}
payment amount in the payment currency
{% enddocs %}

{% docs stg_deel_public__invoice__actual_amount_paid %}
amount received in the payment currency
{% enddocs %}

{% docs stg_deel_public__invoice__exchange_fee %}
exchange fee determined by invoice and payment currencies
{% enddocs %}

{% docs stg_deel_public__invoice__fee %}
fee related to Invoice->payment_method, setting on pay for invoice (one of Invoice->paymentFees value)
{% enddocs %}

{% docs stg_deel_public__invoice__deel_fee %}
fees to pay to deel (in USD)
{% enddocs %}

{% docs stg_deel_public__invoice__adjustment %}
extra amount adjustment
{% enddocs %}

{% docs stg_deel_public__invoice__fee_credit_applied %}
Invoice credit applied to the amount (lc)
{% enddocs %}

{% docs stg_deel_public__invoice__is_parent_invoice %}
Whether or not the invoice is considered a parent invoice. 
A parent invoice is an invoice whose contract ID is -223 or -200 (Engineering's definition) or -218 (refund statement, we add this contract id for analytics purposes).
{% enddocs %}

{% docs stg_deel_public__invoice__preserve %}
when true this invoice won’t be invalidated
{% enddocs %}

{% docs stg_deel_public__invoice__is_auto %}

{% enddocs %}

{% docs stg_deel_public__invoice__skip_releasing_balance %}
Whether or not to skip releasing balance
{% enddocs %}

{% docs stg_deel_public__invoice__is_sealed %}
Whether or not the invoice is sealed
{% enddocs %}

{% docs stg_deel_public__invoice__shield_is_prepared %}
Whether or not shield is prepared
{% enddocs %}

{% docs stg_deel_public__invoice__sharing_enabled %}
boolean to specify whether the payment sharing feature is enabled
{% enddocs %}

{% docs stg_deel_public__invoice__can_release_funds %}
boolean to specify whether the invoice funds can be released to the invoice beneficiary
{% enddocs %}

{% docs stg_deel_public__invoice__is_organization_payment %}
to easily filter root invoices containing only global organization invoices and are not related to any specific team
{% enddocs %}

{% docs stg_deel_public__invoice__is_paid %}
Whether or not the invoice is paid
{% enddocs %}

{% docs stg_deel_public__invoice__is_early_paid %}
is invoice was early paid to contractor
{% enddocs %}

{% docs stg_deel_public__invoice__is_paid_to_contractor %}
true when money from invoice payment paid to contractor
{% enddocs %}

{% docs stg_deel_public_invoice__is_written_off %}
Flag to indicate if an invoice has been written off
{% enddocs %}

{% docs stg_deel_public__invoice__terminate_contract_after_payment %}
indicates whether to terminate contarct after payment or not
{% enddocs %}

{% docs stg_deel_public__invoice__is_payable_off_platform %}
Flag to indicate if invoice is paid outside the platform
{% enddocs %}

{% docs stg_deel_public__invoice___fivetran_deleted %}
Whether or not the record is deleted via Fivetran
{% enddocs %}

{% docs stg_deel_public__invoice__released_by_date %}
when the contractor money is released
{% enddocs %}

{% docs stg_deel_public__invoice__period_end %}
End of the period
{% enddocs %}

{% docs stg_deel_public__invoice__period_start %}
Start of the period
{% enddocs %}

{% docs stg_deel_public__invoice__due_date %}
timestamp when invoice is due
{% enddocs %}

{% docs stg_deel_public__invoice__issued_at %}
Timestamp when the invoice was issued
{% enddocs %}

{% docs stg_deel_public__invoice__paid_at %}
timestamp when client paid
{% enddocs %}

{% docs stg_deel_public__invoice__money_received_at %}
timestamp when we received actual payment
{% enddocs %}

{% docs stg_deel_public__invoice__payment_processed_at %}
timestamp when we moved the invoice to paid but it is possible that deel has not received the money yet
{% enddocs %}

{% docs stg_deel_public__invoice__processed_at %}
date when the invoice was processed, it can happen when the invoice is paid or before Deel receives the funds if it is trusted to receive the money later on. The invoice processing step means that any business logic to release the invoice goods is triggered, it usually means allowing releasing the invoice funds when the invoice is due regardless of client payment status
{% enddocs %}

{% docs stg_deel_public__invoice__charge_back %}
Timestamp of charge back
{% enddocs %}

{% docs stg_deel_public__invoice__cancelled_at %}
Timestamp when the invoice was cancelled
{% enddocs %}

{% docs stg_deel_public__invoice__created_at %}
Timestamp when the invoice record was created
{% enddocs %}

{% docs stg_deel_public__invoice__updated_at %}
Timestamp when the invoice record was last updated
{% enddocs %}

{% docs stg_deel_public__invoice__deleted_at %}
Timestamp when the invoice record was soft-deleted
{% enddocs %}

{% docs stg_deel_public__invoice___fivetran_synced %}
Timestamp of when the record was synced via Fivetran
{% enddocs %}

{% docs stg_deel_public__invoice__user_rates %}
exchange rates that will cover/hide exchange fees
{% enddocs %}

{% docs stg_deel_public__invoice__payment_method_fees %}
Fees associated with payment method
{% enddocs %}

{% docs stg_deel_public__invoice__beneficiary_details %}
Details of the beneficiary
{% enddocs %}

{% docs stg_deel_public__invoice__currency_rates %}
currency exchange rate when this invoice was created
{% enddocs %}

{% docs stg_deel_public__invoice__payment_fees %}
list of all related fees (deel, wire transfer etc)
{% enddocs %}

{% docs stg_deel_public__invoice__exchange_fees %}
list of all payment exchange fees
{% enddocs %}

{% docs stg_deel_public__invoice__fx_fees_params %}
Exchange fees parameters
{% enddocs %}


# stg_deel_public__client_balance_transactions

{% docs stg_deel_public__client_balance_transactions__client_balance_transaction_id %}
Primary key
{% enddocs %}

{% docs stg_deel_public__client_balance_transactions__organization_id %}
Reference to Organizations table
{% enddocs %}

{% docs stg_deel_public__client_balance_transactions__item_id %}
ID of the item which the transaction belongs to
{% enddocs %}

{% docs stg_deel_public__client_balance_transactions__client_balance_transaction_oid %}
Unique identifier for the balance transactions without a sequential number
{% enddocs %}

{% docs stg_deel_public__client_balance_transactions__idempotency_key %}
The idempotency_key column holds a unique value for each transaction, used to ensure that each transaction is performed only once
{% enddocs %}

{% docs stg_deel_public__client_balance_transactions__currency %}
Currency of a client balance transaction
{% enddocs %}

{% docs stg_deel_public__client_balance_transactions__type %}
Transaction types
{% enddocs %}

{% docs stg_deel_public__client_balance_transactions__amount %}
Amount in currency
{% enddocs %}

{% docs stg_deel_public__client_balance_transactions__created_at %}
The timestamp of when the transaction was created
{% enddocs %}

{% docs stg_deel_public__client_balance_transactions__cancelled_at %}
The timestamp of when a transaction is cancelled
{% enddocs %}


# stg_deel_public__repayments

{% docs stg_deel_public__repayments__repayment_id %}
Primary key
{% enddocs %}

{% docs stg_deel_public__repayments__advance_id %}
References public.advances.id
{% enddocs %}

{% docs stg_deel_public__repayments__advance_external_repayment_id %}
References public.advance_external_repayments.id
{% enddocs %}

{% docs stg_deel_public__repayments__left_to_pay %}
Left to pay
{% enddocs %}

{% docs stg_deel_public__repayments__exchange_fees %}
JSON of exchange fee. Kept as JSON because one repayment_id might have more than one exchange fee.
{% enddocs %}

{% docs stg_deel_public__repayments__currency_rates %}
JSON of currency exchange rates
{% enddocs %}

{% docs stg_deel_public__repayments__created_at %}
Timestamp when the repayments record was created
{% enddocs %}

{% docs stg_deel_public__repayments__updated_at %}
Timestamp when the repayments record was last updated
{% enddocs %}


# stg_deel_public__organization_payment_terms

{% docs stg_deel_public__organization_payment_terms__organization_payment_terms_id %}
Primary key
{% enddocs %}

{% docs stg_deel_public__organization_payment_terms__organization_id %}
References public.organizations
{% enddocs %}

{% docs stg_deel_public__organization_payment_terms__netx_description %}
Description of the payment terms, example Net 30, Net 15
{% enddocs %}

{% docs stg_deel_public__organization_payment_terms__netx_type %}
To indicate the type of payment terms set, where N/A means no payment terms set
{% enddocs %}

{% docs stg_deel_public__organization_payment_terms__netx_status %}
To indicate when a status if the payment term config is current or if it was changed
e.g. ACTIVE, OUTDATED
{% enddocs %}

{% docs stg_deel_public__organization_payment_terms__netx_days_until_payment_due %}
To indicate total days until a client payment becomes due.
example, having 15 days as a value, means that a client payment will be processed early and the client has 15 days to send the money to Deel
{% enddocs %}

{% docs stg_deel_public__organization_payment_terms__created_at %}
Timestamp when the organization payment terms record was created
{% enddocs %}

{% docs stg_deel_public__organization_payment_terms__updated_at %}
Timestamp when the organization payment terms record was last updated
{% enddocs %}


# stg_deel_public__pro_rata_payments

{% docs stg_deel_public__pro_rata_payments__payment_id %}
Primary key
{% enddocs %}

{% docs stg_deel_public__pro_rata_payments__profile_id %}
References public.profile.id
{% enddocs %}

{% docs stg_deel_public__pro_rata_payments__calculation_type %}
calculation type: 
work_days - working days
calendar_days - all days 
custom_amount - custom amount of pro rata
{% enddocs %}

{% docs stg_deel_public__pro_rata_payments__type %}
pro rata payment type: 
first_payment - first payment
final_payment - last payment
{% enddocs %}

{% docs stg_deel_public__pro_rata_payments__filename %}
filename of attachment
{% enddocs %}

{% docs stg_deel_public__pro_rata_payments__custom_amount %}
pro rata custom amount
{% enddocs %}

{% docs stg_deel_public__pro_rata_payments__cycle_work_days %}
days worked in cycle
{% enddocs %}

{% docs stg_deel_public__pro_rata_payments__remaining_days %}
remaining working days in cycle
{% enddocs %}

{% docs stg_deel_public__pro_rata_payments__daily_rate %}
contract work daily rate
{% enddocs %}

{% docs stg_deel_public__pro_rata_payments__total %}
total amount by working days
{% enddocs %}

{% docs stg_deel_public__pro_rata_payments__work_week_start %}
start day of work week
{% enddocs %}

{% docs stg_deel_public__pro_rata_payments__work_week_end %}
end day of work week
{% enddocs %}

{% docs stg_deel_public__pro_rata_payments__original_cycle_start %}
start of original working cycle
{% enddocs %}

{% docs stg_deel_public__pro_rata_payments__cycle_start %}
start of working cycle
{% enddocs %}

{% docs stg_deel_public__pro_rata_payments__cycle_end %}
end of working cycle
{% enddocs %}

{% docs stg_deel_public__pro_rata_payments__created_at %}
Timestamp when the record was created
{% enddocs %}

{% docs stg_deel_public__pro_rata_payments__updated_at %}
Timestamp when the record was last updated
{% enddocs %}


# stg_deel_public__automation_approval_results

{% docs stg_deel_public__automation_approval_results__automation_approval_result_id %}
Primary key
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__rule_id %}
References public.automationrules.id
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__resource_id %}
Reference to the resource where the automation was ran on, it could be an invoice, advance, payment notification and so on
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__previous_payment_id %}
Payment id of the previous payment
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__previous_payment_status %}
Payment status of the previous payment
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__last_payment_attempt_status %}
Status of the last payment attempt
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__limit_in_usd %}
Limit in USD
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__payment_amount_in_usd %}
Payment amount in USD
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__is_success %}
If the automation approval was successful or not
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__rejection_reason %}
Message explaining why the automation was rejected
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__is_previous_invoice_paid_or_first_time %}
Whether or not the previous invoice was paid or was first time
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__has_at_least_one_child_invoice %}
Whether or not there is at least one child invoice
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__has_eor_in_team %}
Whether or not eor is in team
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__has_final_payments %}
Whether or not has final payments
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__has_only_one_team %}
Whether or not has only one team
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__is_first_attempt_or_last_attempt_succeeded %}
Whether or not first attempt or last attempt succeeded
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__is_root_invoice %}
Whether or not is root invoice
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__created_at %}
Timestamp when the record was created
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__updated_at %}
Timestamp when the record was last updated
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__deleted_at %}
Timestamp when the record was soft-deleted
{% enddocs %}

{% docs stg_deel_public__automation_approval_results___fivetran_synced %}
Timestamp when the record was synced via Fivetran
{% enddocs %}

{% docs stg_deel_public__automation_approval_results___fivetran_deleted %}
Whether or not the record was deleted via Fivetran
{% enddocs %}

{% docs stg_deel_public__automation_approval_results__context %}
Additional variables free of form adding context about the rejection reason/approval
{% enddocs %}


# stg_deel_public__equity_enabled_profiles

{% docs stg_deel_public__equity_enabled_profiles__equity_enabled_profile_id %}
PK of the table
{% enddocs %}

{% docs stg_deel_public__equity_enabled_profiles__hris_profile_id %}
Reference to the Hris Profile entity
{% enddocs %}

{% docs stg_deel_public__equity_enabled_profiles__organization_id %}
Reference to the Organization entity
{% enddocs %}

{% docs stg_deel_public__equity_enabled_profiles__public_id %}
Sytem public ID
{% enddocs %}

{% docs stg_deel_public__equity_enabled_profiles__created_at %}
Date when the flag was created
{% enddocs %}

{% docs stg_deel_public__equity_enabled_profiles__updated_at %}
Date when the flag was updated
{% enddocs %}

{% docs stg_deel_public__equity_enabled_profiles__enabled_as_type %}
Type of grant that the profile is enabled to Equity service
{% enddocs %}

{% docs stg_deel_public__equity_enabled_profiles__is_enabled %}
Flag that indicates if the profile is enabled to Equity service
{% enddocs %}

{% docs stg_deel_public__equity_enabled_profiles__enabled_at %}
Date when the profile was enabled to Equity service
{% enddocs %}

{% docs stg_deel_public__equity_enabled_profiles__disabled_at %}
Date when the profile was disabled to Equity service
{% enddocs %}

# stg_deel_public__equity_enabled_organizations

{% docs stg_deel_public__equity_enabled_organizations__equity_enabled_organization_id %}
PK of the table
{% enddocs %}

{% docs stg_deel_public__equity_enabled_organizations__organization_id %}
Reference to the Organization entity
{% enddocs %}

{% docs stg_deel_public__equity_enabled_organizations__public_id %}
Sytem public ID
{% enddocs %}

{% docs stg_deel_public__equity_enabled_organizations__is_enabled %}
Booelan showing whether equity is enabled for that org
{% enddocs %}

{% docs stg_deel_public__equity_enabled_organizations__created_at %}
Date when the flag was created
{% enddocs %}

{% docs stg_deel_public__equity_enabled_organizations__updated_at %}
Date when the flag was updated
{% enddocs %}

{% docs stg_deel_public__equity_enabled_organizations__is_enabled_as_deel_grant %}
Flag that indicate if the organization is enabled to Equity service
{% enddocs %}

{% docs stg_deel_public__equity_enabled_organizations__is_enabled_as_direct_grant %}
Flag that indicate if the organization is enabled to Equity service with Direct Grant
{% enddocs %}

{% docs stg_deel_public__equity_enabled_organizations__enabled_as_direct_grant_date %}
Date when the organization was enabled to Equity service with Direct Grant
{% enddocs %}

{% docs stg_deel_public__equity_enabled_organizations__disabled_as_direct_grant_date %}
Date when the organization was disabled to Equity service with Direct Grant
{% enddocs %}

{% docs stg_deel_public__equity_enabled_organizations__enabled_as_deel_grant_date %}
Date when the organization was enabled to Equity service with Deel Grant
{% enddocs %}

{% docs stg_deel_public__equity_enabled_organizations__disabled_as_deel_grant_date %}
Date when the organization was disabled to Equity service with Deel Grant
{% enddocs %}






# stg_deel_public__invoice_sanity_checks

{% docs stg_deel_public__invoice_sanity_checks__sanity_check_id %}
Primary key
{% enddocs %}

{% docs stg_deel_public__invoice_sanity_checks__subset %}
Invoice sanity check subset
{% enddocs %}

{% docs stg_deel_public__invoice_sanity_checks__found_invoice_count %}
Number of backend invoices found in the check
{% enddocs %}

{% docs stg_deel_public__invoice_sanity_checks__compared_invoice_count %}
Number of backend/invoicing invoices compared in the check
{% enddocs %}

{% docs stg_deel_public__invoice_sanity_checks__mismatch_count %}
Number of data mismatches between Backend DB and Invoicing DB
{% enddocs %}

{% docs stg_deel_public__invoice_sanity_checks__ran_at %}
Date when sanity check was started
{% enddocs %}

{% docs stg_deel_public__invoice_sanity_checks__created_at_from %}
Minimum backend invoice creation timestamp
{% enddocs %}

{% docs stg_deel_public__invoice_sanity_checks__created_at_to %}
Maximum backend invoice creation timestamp
{% enddocs %}

{% docs stg_deel_public__invoice_sanity_checks___fivetran_synced %}
Timestamp when the record was synced via Fivetran
{% enddocs %}

{% docs stg_deel_public__invoice_sanity_checks__mismatch_data %}
List of objects containing mismatches fields between Backend DB and Invoicing DB
{% enddocs %}

{% docs stg_deel_public__invoice_sanity_checks__missing_ids %}
List of backend invoice ids that are not present in Invoicing DB
{% enddocs %}


# stg_deel_public__scopes

{% docs stg_deel_public__scopes__scope_of_work_id %}
PK of the table
{% enddocs %}

{% docs stg_deel_public__scopes__team_id %}
Reference to the team table
{% enddocs %}

{% docs stg_deel_public__scopes__creator_profile_id %}
Profile id of the user who created the scope
{% enddocs %}

{% docs stg_deel_public__scopes__updater_profile_id %}
Profile id of the user who updated the scope
{% enddocs %}

{% docs stg_deel_public__scopes__title %}
Title of the sow
{% enddocs %}

{% docs stg_deel_public__scopes__content %}
Content of the sow
{% enddocs %}

{% docs stg_deel_public__scopes__created_at %}
Date when the sow was created
{% enddocs %}

{% docs stg_deel_public__scopes__updated_at %}
Date when the sow was updated
{% enddocs %}

# stg_deel_public__organization_eor_deposit_rules

{% docs stg_deel_public__organization_eor_deposit_rules__eor_deposit_rule_id %}
Unique technical ID referring to the exception specific to the organization and country
{% enddocs %}

{% docs stg_deel_public__organization_eor_deposit_rules__organization_id %}
Organization ID
{% enddocs %}

{% docs stg_deel_public__organization_eor_deposit_rules__country %}
Country where the Deposit exception applies
{% enddocs %}

{% docs stg_deel_public__organization_eor_deposit_rules__months %}
Number of deposit months of the exception. This is an exception from the default number of months, deposit_months, found
in EOR Contracts data.
{% enddocs %}


# stg_deel_public__withdraw_method

{% docs stg_deel_public__withdraw_method__withdraw_method_id %}
Primary key
{% enddocs %}

{% docs stg_deel_public__withdraw_method__profile_id %}
Foreign key. References public.profile.id
{% enddocs %}

{% docs stg_deel_public__withdraw_method__integration_id %}
Foreign key. References public.integrations.id
{% enddocs %}

{% docs stg_deel_public__withdraw_method__payment_method %}
Payment method
{% enddocs %}

{% docs stg_deel_public__withdraw_method__status %}
Status
{% enddocs %}

{% docs stg_deel_public__withdraw_method__is_default %}
Whether or not withdraw method is default
{% enddocs %}

{% docs stg_deel_public__withdraw_method___fivetran_deleted %}
Whether or not the record has been (hard) deleted via Fivetran
{% enddocs %}

{% docs stg_deel_public__withdraw_method__created_at %}
Timestamp when the withdraw method record was created
{% enddocs %}

{% docs stg_deel_public__withdraw_method__deleted_at %}
Timestamp when the withdraw method record was (soft) deleted
{% enddocs %}

{% docs stg_deel_public__withdraw_method___fivetran_synced %}
Timestamp when the record was synced via Fivetran
{% enddocs %}

{% docs stg_deel_public__withdraw_method__payload %}
data related to specific method (email|iban|bank account)
{% enddocs %}


# stg_deel_public__automation_rules

{% docs stg_deel_public__automation_rules__automation_rule_id %}
Primary key

 A few special ones are reserved for special circumstances: 
 -200 = Manual approval explicitly required 
 -201 = Pending automated check 
 -1 = The activity was manually approved
{% enddocs %}

{% docs stg_deel_public__automation_rules__name %}
Rule name
{% enddocs %}

{% docs stg_deel_public__automation_rules__type %}
Rule type
{% enddocs %}

{% docs stg_deel_public__automation_rules__is_active %}
used as emergency brake to disable rule
{% enddocs %}


# stg_deel_public__client_methods

{% docs stg_deel_public__client_methods__client_method_id %}
Primary key
{% enddocs %}

{% docs stg_deel_public__client_methods__profile_id %}
Foreign key. References public.profile.id
{% enddocs %}

{% docs stg_deel_public__client_methods__payment_method %}
Payment method
{% enddocs %}

{% docs stg_deel_public__client_methods__bank_details_name %}
Bank details: name
{% enddocs %}

{% docs stg_deel_public__client_methods__bank_details_email %}
Bank details: email
{% enddocs %}

{% docs stg_deel_public__client_methods__bank_details_currency %}
Bank details: currency
{% enddocs %}

{% docs stg_deel_public__client_methods__bank_details_legal_type %}
Bank details: legal type
{% enddocs %}

{% docs stg_deel_public__client_methods__bank_details_account_number %}
Bank details: account number
{% enddocs %}

{% docs stg_deel_public__client_methods__is_default %}
true when this is the default client method
{% enddocs %}

{% docs stg_deel_public__client_methods___fivetran_deleted %}
Whether or not this record is (hard) deleted via Fivetran
{% enddocs %}

{% docs stg_deel_public__client_methods__created_at %}
Timestamp the client method record was created
{% enddocs %}

{% docs stg_deel_public__client_methods__updated_at %}
Timestamp the client method record was last updated
{% enddocs %}

{% docs stg_deel_public__client_methods__deleted_at %}
Timestamp the client method record was (soft) deleted
{% enddocs %}

{% docs stg_deel_public__client_methods___fivetran_synced %}
Timestamp the record was synced via Fivetran
{% enddocs %}

{% docs stg_deel_public__client_methods__payload %}
data related to specific method (email|iban|bank account)
{% enddocs %}


# stg_deel_public__invoice_payments_transactions

{% docs stg_deel_public__invoice_payments_transactions__unique_key %}
Primary surrogate key, by combining invoice_id and payments_transaction_id
{% enddocs %}

{% docs stg_deel_public__invoice_payments_transactions__invoice_id %}
Foreign key. References public.invoice.id
{% enddocs %}

{% docs stg_deel_public__invoice_payments_transactions__payments_transaction_id %}
Foreign key. References public.transaction.id
{% enddocs %}

{% docs stg_deel_public__invoice_payments_transactions__amount %}
transaction amount
{% enddocs %}

{% docs stg_deel_public__invoice_payments_transactions___fivetran_deleted %}
Whether or not the record has been (hard) deleted via Fivetran
{% enddocs %}

{% docs stg_deel_public__invoice_payments_transactions__deleted_at %}
Timestamp when the record was (soft) deleted
{% enddocs %}

{% docs stg_deel_public__invoice_payments_transactions___fivetran_synced %}
Timestamp when the record was synced via Fivetran
{% enddocs %}


# stg_deel_public__invoices_payment_cycles

{% docs stg_deel_public__invoices_payment_cycles__unique_key %}
Primary surrogate key, by combining invoice id and payment cycle id
{% enddocs %}

{% docs stg_deel_public__invoices_payment_cycles__invoice_id %}
Foreign key. References public.invoice.id
{% enddocs %}

{% docs stg_deel_public__invoices_payment_cycles__payment_cycle_id %}
Foreign key. References public.payment_cycle.id
{% enddocs %}

{% docs stg_deel_public__invoices_payment_cycles___fivetran_deleted %}
Whether or not the record is (hard) deleted via Fivetran
{% enddocs %}

{% docs stg_deel_public__invoices_payment_cycles___fivetran_synced %}
Timestamp when the record was synced via Fivetran
{% enddocs %}


# stg_deel_public__invoicing_service_invoices

{% docs stg_deel_public__invoicing_service_invoices__invoice_id %}
Primary key. Backend invoice id. References public.invoice.id
{% enddocs %}

{% docs stg_deel_public__invoicing_service_invoices__invoicing_service_invoice_id %}
Invoicing service invoice id
{% enddocs %}

{% docs stg_deel_public__invoicing_service_invoices__is_created_via_interface %}
Is the invoice was created using Invoicing SDK interface
{% enddocs %}

{% docs stg_deel_public__invoicing_service_invoices__is_issued_via_interface %}
Is the invoice was issued using Invoicing SDK interface
{% enddocs %}

{% docs stg_deel_public__invoicing_service_invoices___fivetran_synced %}
Timestamp when the record was synced via Fivetran
{% enddocs %}


# stg_deel_public__worker_misclassification_assessments

{% docs stg_deel_public__worker_misclassification_assessments__assessment_id %}
PK of the table
{% enddocs %}

{% docs stg_deel_public__worker_misclassification_assessments__public_id %}
The public id of the assessment
{% enddocs %}

{% docs stg_deel_public__worker_misclassification_assessments__hris_profile_id %}
Reference to the HRIS Profile whom the assessment is for
{% enddocs %}

{% docs stg_deel_public__worker_misclassification_assessments__organization_id %}
Reference to the Organization of the worker
{% enddocs %}

{% docs stg_deel_public__worker_misclassification_assessments__assessment_questionnaire_id %}
Reference to the questionnaire used to assess the worker
{% enddocs %}

{% docs stg_deel_public__worker_misclassification_assessments__assessment_result %}
The result of the misclassification assessment, the type of worker suggested
{% enddocs %}

{% docs stg_deel_public__worker_misclassification_assessments__assessment_status %}
The status of the assessment
{% enddocs %}

{% docs stg_deel_public__worker_misclassification_assessments__assessment_version %}
The version of the questionnaire used to assess the worker
{% enddocs %}

{% docs stg_deel_public__worker_misclassification_assessments__assessment_created_at %}
Timestamp of when assessment was created
{% enddocs %}

{% docs stg_deel_public__worker_misclassification_assessments__assessment_updated_at %}
Timestamp of when assessment was updated
{% enddocs %}

{% docs stg_deel_public__worker_misclassification_assessments__misclassification_assessment_deleted_at %}
Timestamp of when assessment was deleted
{% enddocs %}

{% docs stg_deel_public__worker_misclassification_assessments__ai_server_response %}
The response from the AI server
{% enddocs %}

{% docs stg_deel_public__worker_misclassification_assessments__questionnaire_answers %}
The answers submitted by the client
{% enddocs %}


# stg_deel_public__misclassification_signals

{% docs stg_deel_public__misclassification_signals__signal_id %}
PK of the table
{% enddocs %}

{% docs stg_deel_public__misclassification_signals__contract_id %}
Contract ID that the signal is related to 
{% enddocs %}

{% docs stg_deel_public__misclassification_signals__data_point %}
Data point that the signal is related to
{% enddocs %}

{% docs stg_deel_public__misclassification_signals__status %}
Status of the signal
{% enddocs %}

{% docs stg_deel_public__misclassification_signals__created_at %}
Timestamp of when signal was created
{% enddocs %}

{% docs stg_deel_public__misclassification_signals__updated_at %}
Timestamp of when signal was updated
{% enddocs %}

## stg_deel_public__platform_fees

{% docs stg_deel_public__platform_fees__platform_fee_id %}
ID of the platform fee 
{% enddocs %}

{% docs stg_deel_public__platform_fees__reference_id %}
Reference ID of the platform fee
{% enddocs %}

{% docs stg_deel_public__platform_fees__contract_id %}
Contract ID linked to the transaction
{% enddocs %}

{% docs stg_deel_public__platform_fees__service_report_id %}
Service report ID that connects service reports table with platform fee
{% enddocs %}

{% docs stg_deel_public__platform_fees__period_id %}
Period ID using the format of YYYY-MM. Works like a "issue month" of the transaction
{% enddocs %}

{% docs stg_deel_public__platform_fees__description %}
Description of the platform fee
{% enddocs %}

{% docs stg_deel_public__platform_fees__fee_type %}
Fee type that describes the source of the charge
{% enddocs %}

{% docs stg_deel_public__platform_fees__reference_type %}
Reference type of the platform fee
{% enddocs %}

{% docs stg_deel_public__platform_fees__service_report_type %}
Field that will describe in what service report type this platform fee is merged. 
{% enddocs %}

{% docs stg_deel_public__platform_fees__currency %}
Original currency
{% enddocs %}

{% docs stg_deel_public__platform_fees__target_currency %}
Currency being charged on the service report
{% enddocs %}

{% docs stg_deel_public__platform_fees__amount %}
Amount of the charge
{% enddocs %}

{% docs stg_deel_public__platform_fees__consolidate_into_platform_fee %}
Boolean used to know if this platform fee is merged with other in the service report type
{% enddocs %}

{% docs stg_deel_public__platform_fees__created_at %}
Creation of this charge on platform fee
{% enddocs %}

{% docs stg_deel_public__platform_fees__updated_at %}
Last update of this charge on platform fee
{% enddocs %}

# stg_deel_public__auto_publish_settings

{% docs stg_deel_public__auto_publish_settings__id %}
ID of the schedule publish event
{% enddocs %}


{% docs stg_deel_public__auto_publish_settings__legal_entity_id %}
Legal entity id
{% enddocs %}

{% docs stg_deel_public__auto_publish_settings__payroll_event_id %}
Payroll event id
{% enddocs %}

{% docs stg_deel_public__auto_publish_settings__public_id %}
System public id
{% enddocs %}

{% docs stg_deel_public__auto_publish_settings__toggled_by_user_id %}
User id of the user who scheduled the publish action
{% enddocs %}

{% docs stg_deel_public__auto_publish_settings__errors_list %}
String of errors from scheduling publish
{% enddocs %}

{% docs stg_deel_public__auto_publish_settings__is_active %}
Boolean field on whether the schedule publish is still active
{% enddocs %}

{% docs stg_deel_public__auto_publish_settings__publishing_type %}
Type of publish
{% enddocs %}

{% docs stg_deel_public__auto_publish_settings__timezone %}
Timezone of the scheduled publish
{% enddocs %}

{% docs stg_deel_public__auto_publish_settings__timezone_scheduled_publish %}
Time configured for auto publishing on the configured timezone
{% enddocs %}

{% docs stg_deel_public__auto_publish_settings__created_at %}
Auto publish event created at
{% enddocs %}

{% docs stg_deel_public__auto_publish_settings__notified_at %}
Auto publish event notified at
{% enddocs %}

{% docs stg_deel_public__auto_publish_settings__published_at %}
Auto publish event published at
{% enddocs %}

{% docs stg_deel_public__auto_publish_settings__run_at %}
Auto publish event executed at
{% enddocs %}

{% docs stg_deel_public__auto_publish_settings__updated_at %}
Auto publish event updated at
{% enddocs %}

# stg_deel_public__contract_requirement_product_types

{% docs stg_deel_public__contract_requirement_product_types__contract_requirement_product_type_id %}
Contract Requirement Product Type primary key
{% enddocs %}

{% docs stg_deel_public__contract_requirement_product_types__contract_requirement_id %}
Contract requirement ID
{% enddocs %}

{% docs stg_deel_public__contract_requirement_product_types__product_type %}
Indicates if it is applicable for: individual, company, employee or direct employee
{% enddocs %}

{% docs stg_deel_public__contract_requirement_product_types__required_since %}
Indicates since when the document is required
{% enddocs %}

{% docs stg_deel_public__contract_requirement_product_types__required_type %}
Indicates if it is required or optional and when
{% enddocs %}

{% docs stg_deel_public__contract_requirement_product_types__show_to_new_contracts_since %}	
Indicates since when this requirement should be shown to contracts when New Contracts need to provide
{% enddocs %}

{% docs stg_deel_public__contract_requirement_product_types__who_should_provide_documents %}
Indicates who should be asked to provide this document
{% enddocs %}

{% docs stg_deel_public__contract_requirement_product_types__created_at %}
registry creation date
{% enddocs %}

{% docs stg_deel_public__contract_requirement_product_types__updated_at %}
registry update date
{% enddocs %}

 # stg_deel_public__termination_letters

{% docs stg_deel_public__termination_letters__file_id %}
id of the termination letter file
{% enddocs %}

{% docs stg_deel_public__termination_letters__termination_letter_id %}
id for the record
{% enddocs %}

{% docs stg_deel_public__termination_letters__cancel_signature_reason %}
reason for cancelling the signature
{% enddocs %}

{% docs stg_deel_public__termination_letters__signature_requirement_type %}
what type of signature is required from this termination letter
{% enddocs %}

{% docs stg_deel_public__termination_letters__client_signed_at %}
timestamp for the client signing the letter
{% enddocs %}

{% docs stg_deel_public__termination_letters__created_at %}
timestamp for the last time the record was created
{% enddocs %}

{% docs stg_deel_public__termination_letters__updated_at %}
timestamp for the last time the record was updated
{% enddocs %}

{% docs stg_deel_public__termination_letters__worker_signed_at %}
timestamp for the worker signing the letter
{% enddocs %}

# stg_deel_public__customer_deliverable_document_types

{% docs stg_deel_public__customer_deliverable_document_types__customer_deliverable_document_type_id %}
System public id
{% enddocs %}

{% docs stg_deel_public__customer_deliverable_document_types__description %}
Name of the deliverable in local language
{% enddocs %}

{% docs stg_deel_public__customer_deliverable_document_types__label %}
Label of customer deliverable document type
{% enddocs %}

{% docs stg_deel_public__customer_deliverable_document_types__created_at %}
Date the customer document type was created
{% enddocs %}

{% docs stg_deel_public__customer_deliverable_document_types__updated_at %}
Last update date the customer document type was created
{% enddocs %}

# stg_deel_public__customer_deliverable_legal_entities

{% docs stg_deel_public__customer_deliverable_legal_entities__deliverable_id %}
foreign key reference to customer deliverable
{% enddocs %}

{% docs stg_deel_public__customer_deliverable_legal_entities__legal_entity_id %}
foreign key reference to legal entity
{% enddocs %}

{% docs stg_deel_public__customer_deliverable_legal_entities__unique_key %}
Table PK
{% enddocs %}

{% docs stg_deel_public__customer_deliverable_legal_entities__created_at %}
Date when the legal entity created the payroll document 
{% enddocs %}

{% docs stg_deel_public__customer_deliverable_legal_entities__updated_at %}
""
{% enddocs %}

# stg_deel_public__customer_deliverables

{% docs stg_deel_public__customer_deliverables__customer_deliverable_id %}
Table PK
{% enddocs %}

{% docs stg_deel_public__customer_deliverables__document_type_id %}
foreign key reference to document type
{% enddocs %}

{% docs stg_deel_public__customer_deliverables__cadence %}
Deliverable cadence one of MONTHLY, PER_CYCLE
{% enddocs %}

{% docs stg_deel_public__customer_deliverables__country_code %}
Country code (e.g US, CA, CN)
{% enddocs %}

{% docs stg_deel_public__customer_deliverables__days_after_approval %}
number of days after the approval date of the current cycle to deliver the document, null means delivery is part of payroll package
{% enddocs %}

{% docs stg_deel_public__customer_deliverables__delivery_method %}
Delivery method one of DEEL
{% enddocs %}

{% docs stg_deel_public__customer_deliverables__description %}
A short description of this deliverable
{% enddocs %}

{% docs stg_deel_public__customer_deliverables__document_status %}
Document status one of STATUTORY, CUSTOM
{% enddocs %}

{% docs stg_deel_public__customer_deliverables__name %}
Name of the deliverable
{% enddocs %}

{% docs stg_deel_public__customer_deliverables__name_locale %}
Name of the deliverable in local language
{% enddocs %}

{% docs stg_deel_public__customer_deliverables__region_code %}
Region code (e.g NY, ON, CN-BJ)
{% enddocs %}

{% docs stg_deel_public__customer_deliverables__created_at %}
Creation date of the deliverable. It identifies when the document for a specific country was created but do not identify when a specific entity created the document
{% enddocs %}

{% docs stg_deel_public__customer_deliverables__updated_at %}
Last update date of the deliverable
{% enddocs %}

 # stg_deel_public__equipment_events

{% docs stg_deel_public__equipment_events__equipment_contract_id %}
Key to the equipment contracts table
{% enddocs %}

{% docs stg_deel_public__equipment_events__equipment_event_id %}
Unique key
{% enddocs %}

{% docs stg_deel_public__equipment_events__equipment_id %}
Id of the equipment
{% enddocs %}

{% docs stg_deel_public__equipment_events__equipment_usage_id %}
Equipment usage id
{% enddocs %}

{% docs stg_deel_public__equipment_events__public_id %}
System public id
{% enddocs %}

{% docs stg_deel_public__equipment_events__requester_profile_id %}
Id of the requester profile
{% enddocs %}

{% docs stg_deel_public__equipment_events__type %}
Type of the event
{% enddocs %}

{% docs stg_deel_public__equipment_events__created_at %}
Timestamp when the event was created.
{% enddocs %}


# stg_deel_public__equipment_usages

{% docs stg_deel_public__equipment_usages__device_id %}
device short unique ID for client UI
{% enddocs %}

{% docs stg_deel_public__equipment_usages__equipment_id %}
Equipment id
{% enddocs %}

{% docs stg_deel_public__equipment_usages__equipment_usage_id %}
PK
{% enddocs %}

{% docs stg_deel_public__equipment_usages__organization_id %}
organization FK
{% enddocs %}

{% docs stg_deel_public__equipment_usages__public_id %}
System public id
{% enddocs %}

{% docs stg_deel_public__equipment_usages__is_modification %}
Boolean showing whether there was modification
{% enddocs %}

{% docs stg_deel_public__equipment_usages__kept_notes %}
Note for the kept equipment
{% enddocs %}

{% docs stg_deel_public__equipment_usages__lost_notes %}
Notes about the lost equipment
{% enddocs %}

{% docs stg_deel_public__equipment_usages__model %}
Model
{% enddocs %}

{% docs stg_deel_public__equipment_usages__note %}
Notes
{% enddocs %}

{% docs stg_deel_public__equipment_usages__rejection_note %}
Rejection note
{% enddocs %}

{% docs stg_deel_public__equipment_usages__serial_number %}
Serial number
{% enddocs %}

{% docs stg_deel_public__equipment_usages__show_on_agreement %}
Should Equipment present on Agreement document
{% enddocs %}

{% docs stg_deel_public__equipment_usages__status %}
Status of the equipment usage
{% enddocs %}

{% docs stg_deel_public__equipment_usages__type %}
Type of the equipment
{% enddocs %}

{% docs stg_deel_public__equipment_usages__type_other %}
The type of equipment if it is not one of the predefined types (user input)
{% enddocs %}

{% docs stg_deel_public__equipment_usages__created_at %}
Timestamp when the record was created
{% enddocs %}

{% docs stg_deel_public__equipment_usages__deleted_at %}
Timestamp when the record was deleted
{% enddocs %}

{% docs stg_deel_public__equipment_usages__kept_at %}
Date when the equipment was kept by the worker
{% enddocs %}

{% docs stg_deel_public__equipment_usages__lost_at %}
The date at which the equipment was lost
{% enddocs %}

{% docs stg_deel_public__equipment_usages__updated_at %}
Timestamp when the record was updated
{% enddocs %}

{% docs stg_deel_public__equipment_usages__ended_at %}
Timestamp when the equipment usage ended. (Deactivation date)
{% enddocs %}

 # stg_deel_public__equipment_usages_to_contracts

{% docs stg_deel_public__equipment_usages_to_contracts__equipment_contract_id %}
Equipment contract id
{% enddocs %}

{% docs stg_deel_public__equipment_usages_to_contracts__equipment_usage_id %}
Equipmeny usage id
{% enddocs %}

{% docs stg_deel_public__equipment_usages_to_contracts__equipment_usage_to_contract_id %}
PK
{% enddocs %}

{% docs stg_deel_public__equipment_usages_to_contracts__deleted_at %}
Soft delete date for the row
{% enddocs %}

# stg_deel_public__pricing

{% docs stg_deel_public__pricing__creator_id %}
Person who created the pricing
{% enddocs %}

{% docs stg_deel_public__pricing__fallback_pricing_id %}
""
{% enddocs %}

{% docs stg_deel_public__pricing__pricing_id %}
Table PK
{% enddocs %}

{% docs stg_deel_public__pricing__description %}
Friendly description of the pricing plan for display purpose
{% enddocs %}

{% docs stg_deel_public__pricing__expires_after %}
Number of months when the trial period will expire
{% enddocs %}

{% docs stg_deel_public__pricing__pricing_plan_fee %}
Fee in usd of the pricing plan
{% enddocs %}

{% docs stg_deel_public__pricing__fee_type %}
Type of the fee, FLAT, PER_CONTRACT, et
{% enddocs %}

{% docs stg_deel_public__pricing__pricing_plan_name %}
Name of the pricing plan'
{% enddocs %}

{% docs stg_deel_public__pricing__product_type %}
Type of the product that the pricing applies, like EOR, CONTRACTOR, etc
{% enddocs %}

{% docs stg_deel_public__pricing__salary_fee %}
""
{% enddocs %}

{% docs stg_deel_public__pricing__is_standard %}
""
{% enddocs %}

{% docs stg_deel_public__pricing__trial_expires_after %}
Number of months when the trial period will expire
{% enddocs %}

{% docs stg_deel_public__pricing__type %}
Type of the pricing plan, can be either PRESET or CUSTOM
{% enddocs %}

{% docs stg_deel_public__pricing__warranty_amount %}
Warranty amount for the pricing plan
{% enddocs %}

{% docs stg_deel_public__pricing__created_at %}
Time when pricing plan was created
{% enddocs %}

{% docs stg_deel_public__pricing__updated_at %}
Last updated date when pricing plan was created
{% enddocs %}

# stg_deel_public__pricing_gp

{% docs stg_deel_public__pricing_gp__pricing_gp_id %}
Table PK
{% enddocs %}

{% docs stg_deel_public__pricing_gp__pricing_id %}
FK for pricing table
{% enddocs %}

{% docs stg_deel_public__pricing_gp__advance_repayment_fee_per_employee %}
Advance repayment fee per employee
{% enddocs %}

{% docs stg_deel_public__pricing_gp__assistance_creating_branch_fee_per_branch %}
Assistance creating a branch fee
{% enddocs %}

{% docs stg_deel_public__pricing_gp__assistance_legal_control_fee_per_hour %}
assistance legal control fee per hour
{% enddocs %}

{% docs stg_deel_public__pricing_gp__assistance_opening_bank_account_fee_per_account %}
Assistance opening bank account fee
{% enddocs %}

{% docs stg_deel_public__pricing_gp__china_iit_declaration_fee_per_declaration %}
China IIT declaration fee per declaration
{% enddocs %}

{% docs stg_deel_public__pricing_gp__currency %}
Currency of the pricing configuration
{% enddocs %}

{% docs stg_deel_public__pricing_gp__electronic_safe_payslips_fee_per_employee %}
Electronic safe payslips fee
{% enddocs %}

{% docs stg_deel_public__pricing_gp__employee_agreement_fee_per_contract %}
Employee agreement fee per contract
{% enddocs %}

{% docs stg_deel_public__pricing_gp__eoy_report_fee_per_employee %}
End of the year report fee per employee
{% enddocs %}

{% docs stg_deel_public__pricing_gp__exceptional_matters_fee_per_hour %}
Exceptional matters fee flat
{% enddocs %}

{% docs stg_deel_public__pricing_gp__funding_fee %}
Fee for handling entity cycle funding with Deel (percentage)
{% enddocs %}

{% docs stg_deel_public__pricing_gp__global_rerun_fee_flat %}
Global rerun fee flat
{% enddocs %}

{% docs stg_deel_public__pricing_gp__meal_voucher_fee_per_employee %}
Meal voucher fee per employee
{% enddocs %}

{% docs stg_deel_public__pricing_gp__medical_visit_fee_per_employee %}
Medical visit fee per employee
{% enddocs %}

{% docs stg_deel_public__pricing_gp__minimum_monthly_fee %}
Minimal monthly fee for a global payroll entity
{% enddocs %}

{% docs stg_deel_public__pricing_gp__non_automated_lodgement_fee_per_employee %}
Non automated lodgement fee
{% enddocs %}

{% docs stg_deel_public__pricing_gp__off_cycle_fee_flat %}
Off cycle fee flat
{% enddocs %}

{% docs stg_deel_public__pricing_gp__off_cycle_fee_per_employee %}
Off cycle fee per employee
{% enddocs %}

{% docs stg_deel_public__pricing_gp__payroll_connect_fee_min_flat %}
Minimum total fee for payroll connect
{% enddocs %}

{% docs stg_deel_public__pricing_gp__payroll_connect_fee_per_employee %}
Fee per employee for payroll connect
{% enddocs %}

{% docs stg_deel_public__pricing_gp__payroll_connect_setup_entity_fee_flat %}
Flat fee for payroll connect
{% enddocs %}

{% docs stg_deel_public__pricing_gp__platform_fee_discount %}
Percentage of discount for entity global payroll fees
{% enddocs %}

{% docs stg_deel_public__pricing_gp__reports_fee_per_hour %}
Reports fee per hour
{% enddocs %}

{% docs stg_deel_public__pricing_gp__setup_entity_fee_flat %}
Flat fee charged for setting up legal entities
{% enddocs %}

{% docs stg_deel_public__pricing_gp__treasury_fee_key %}
Identifier of the treasury fee
{% enddocs %}

{% docs stg_deel_public__pricing_gp__treasury_fee_price %}
Price of the treasury fee
{% enddocs %}

{% docs stg_deel_public__pricing_gp__treasury_fee_type %}
Type of the treasury fee
{% enddocs %}

{% docs stg_deel_public__pricing_gp__treasury_fee_breakpoints %}
Breakpoints of the treasury fee
{% enddocs %}

{% docs stg_deel_public__pricing_gp__work_visa_fee_per_visa %}
Work visa fee per visa
{% enddocs %}

{% docs stg_deel_public__pricing_gp__created_at %}
Time when the gp pricing record was created
{% enddocs %}

{% docs stg_deel_public__pricing_gp__updated_at %}
Last updated date when the gp pricing record was updated
{% enddocs %}

# stg_deel_public__pricing_applied

{% docs stg_deel_public__pricing_applied__agreement_id %}
Agreement id
{% enddocs %}

{% docs stg_deel_public__pricing_applied__creator_id %}
Person who applied the pricing to the organization or team
{% enddocs %}

{% docs stg_deel_public__pricing_applied__legal_entity_id %}
Entity ID
{% enddocs %}

{% docs stg_deel_public__pricing_applied__organization_id %}
Client ID
{% enddocs %}

{% docs stg_deel_public__pricing_applied__pricing_applied_id %}
Table PK
{% enddocs %}

{% docs stg_deel_public__pricing_applied__pricing_id %}
FK to pricing model
{% enddocs %}

{% docs stg_deel_public__pricing_applied__team_id %}
""
{% enddocs %}

{% docs stg_deel_public__pricing_applied__product_type %}
Type of product that the pricing applies
{% enddocs %}

{% docs stg_deel_public__pricing_applied__created_at %}
Time when the pricing applied record was created
{% enddocs %}

{% docs stg_deel_public__pricing_applied__pricing_expired_at %}
""
{% enddocs %}

{% docs stg_deel_public__pricing_applied__pricing_expires_at %} 
Date when plan will expire and fallback to another plan
{% enddocs %}

{% docs stg_deel_public__pricing_applied__trial_expires_at %}
Date when trial will expire
{% enddocs %}

{% docs stg_deel_public__pricing_applied__updated_at %}
Last time when the pricing applied record was updated
{% enddocs %}

# stg_deel_public__pricing_breakpoint

{% docs stg_deel_public__pricing_breakpoint__pricing_breakpoint_id %}
Table PK
{% enddocs %}

{% docs stg_deel_public__pricing_breakpoint__pricing_id %}
""
{% enddocs %}

{% docs stg_deel_public__pricing_breakpoint__breakpoint_sequence %}
A incremental number to maintain the order of the breakpoints
{% enddocs %}

{% docs stg_deel_public__pricing_breakpoint__contracts_count %}
Number of contracts to apply the price once it hits this breakpoint
{% enddocs %}

{% docs stg_deel_public__pricing_breakpoint__fee %}
Fee of the breakpoint
{% enddocs %}

{% docs stg_deel_public__pricing_breakpoint__fee_leaver %}
Fee for handling termination per employee for an entity
{% enddocs %}

{% docs stg_deel_public__pricing_breakpoint__fee_starter %}
Fee for handling onboarding pew new employee for an entity
{% enddocs %}

{% docs stg_deel_public__pricing_breakpoint__created_at %}
Time when the pricing breakpoint record was created
{% enddocs %}

{% docs stg_deel_public__pricing_breakpoint__updated_at %}
Last time when the pricing breakpoint record was updated
{% enddocs %}

# stg_deel_public__feedbacks
{% docs stg_deel_public__feedbacks__feedback_id %} 
"unique key" 
{% enddocs %}

{% docs stg_deel_public__feedbacks__category_type %} 
"the type of action that prompted the feedback" 
{% enddocs %}

{% docs stg_deel_public__feedbacks__contract_id %} 
"Id of contract related to feedback" 
{% enddocs %}

{% docs stg_deel_public__feedbacks__profile_id %}
"" 
{% enddocs %}

{% docs stg_deel_public__feedbacks__country %}
"" 
{% enddocs %}

{% docs stg_deel_public__feedbacks__text %} 
"" 
{% enddocs %}

{% docs stg_deel_public__feedbacks__topic %}
"feedback topic in category" 
{% enddocs %}

{% docs stg_deel_public__feedbacks__user_type %} 
"User type of who left the feedback" 
{% enddocs %}

{% docs stg_deel_public__feedbacks__created_at %} 
"" 
{% enddocs %}

{% docs stg_deel_public__feedbacks__deleted_at %}
"" 
{% enddocs %}

{% docs stg_deel_public__feedbacks__updated_at %}
"" 
{% enddocs %}

{% docs stg_deel_public__feedbacks___fivetran_synced %}
"" 
{% enddocs %}

# stg_deel_public__email_preferences

{% docs stg_deel_public__email_preferences__email_preferences_id %}
Unique Id of the record
{% enddocs %}

{% docs stg_deel_public__email_preferences__email_template_group_id %}
Unique Id of the template group
{% enddocs %}

{% docs stg_deel_public__email_preferences__is_opt_out %}
Whether the user has opted out of this particulate email group
{% enddocs %}

{% docs stg_deel_public__email_preferences__notification_format %}
If the user has decided to include this email in the daily digest
{% enddocs %}

{% docs stg_deel_public__email_preferences__created_at %}
timestamp for record creation
{% enddocs %}

{% docs stg_deel_public__email_preferences__deleted_at %}
timestamp for record deletion
{% enddocs %}

{% docs stg_deel_public__email_preferences__updated_at %}
timestamp for record last update
{% enddocs %}

# stg_deel_public__notifications

{% docs stg_deel_public__notifications__notification_id %}
unique identifier for the record
{% enddocs %}

{% docs stg_deel_public__notifications__public_id %}
unique identifier for the record public key
{% enddocs %}

{% docs stg_deel_public__notifications__action_text %}
What action is the user prompted to perform 
{% enddocs %}

{% docs stg_deel_public__notifications__description %}
Notification description
{% enddocs %}

{% docs stg_deel_public__notifications__origin_code %}
where is the notification orginated
{% enddocs %}

{% docs stg_deel_public__notifications__title %}
notification title shown
{% enddocs %}

{% docs stg_deel_public__notifications__created_at %}
timestamp for record creation
{% enddocs %}

{% docs stg_deel_public__notifications__seen_at %}
timestamp for record read
{% enddocs %}

{% docs stg_deel_public__notifications__updated_at %}
timestamp for record last update
{% enddocs %}

{% docs stg_deel_public__notifications__icon %}
What icon is shown to the user
{% enddocs %}

 # stg_deel_public__notification_types

{% docs stg_deel_public__notification_types__notification_type_id %}
Unique identifier of the records
{% enddocs %}

{% docs stg_deel_public__notification_types__code %}
Notification type code which describes the action
{% enddocs %}

{% docs stg_deel_public__notification_types__deel_team %}
what team is responsible of the notification
{% enddocs %}

{% docs stg_deel_public__notification_types__description_template %}
template for the notification type
{% enddocs %}

{% docs stg_deel_public__notification_types__title_template %}
title for the notification type
{% enddocs %}

 # stg_deel_public__notification_settings

{% docs stg_deel_public__notification_settings__notification_settings_id %}
Unique Id for the record
{% enddocs %}

{% docs stg_deel_public__notification_settings__daily_digest_hour %}
when did the user choose to receive its emails
{% enddocs %}

{% docs stg_deel_public__notification_settings__notification_format %}
does the user want the edaily digest or not
{% enddocs %}

 # stg_deel_public__email_template_groups

{% docs stg_deel_public__email_template_groups__email_template_group_id %}
Unique Id for the record
{% enddocs %}

{% docs stg_deel_public__email_template_groups__description %}
template description
{% enddocs %}

{% docs stg_deel_public__email_template_groups__is_hidden %}
Is the template group hidden from creation
{% enddocs %}

{% docs stg_deel_public__email_template_groups__permission %}
what team has permission to operate on this template group
{% enddocs %}

{% docs stg_deel_public__email_template_groups__title %}
template group title
{% enddocs %}

{% docs stg_deel_public__email_template_groups__created_at %}
timestamp for record creation
{% enddocs %}

{% docs stg_deel_public__email_template_groups__deleted_at %}
timestamp for record deletion
{% enddocs %}

{% docs stg_deel_public__email_template_groups__updated_at %}
timestamp for record last update
{% enddocs %}

# stg_deel_public__g2n_report_validations

{% docs stg_deel_public__g2n_report_validations__contract_id %}
Reference to Contract
{% enddocs %}

{% docs stg_deel_public__g2n_report_validations__contract_oid %}
oid of the concerned employee
{% enddocs %}

{% docs stg_deel_public__g2n_report_validations__g2n_report_id %}
Reference to G2NReport parent
{% enddocs %}

{% docs stg_deel_public__g2n_report_validations__g2n_report_validation_id %}
G2NReportValidation primary key
{% enddocs %}

{% docs stg_deel_public__g2n_report_validations__category %}
type of validation
{% enddocs %}

{% docs stg_deel_public__g2n_report_validations__column_name %}
name for the column used for the validation
{% enddocs %}

{% docs stg_deel_public__g2n_report_validations__data_type %}
data type for the column used for the validation
{% enddocs %}

{% docs stg_deel_public__g2n_report_validations__employee_name %}
name of the concerned employee
{% enddocs %}

{% docs stg_deel_public__g2n_report_validations__created_at %}
Creation date of the g2n validation record
{% enddocs %}

{% docs stg_deel_public__g2n_report_validations__updated_at %}
Last time when the g2n validation record was updated
{% enddocs %}

# stg_deel_public__equity_organization_agreements

{% docs stg_deel_public__equity_organization_agreements__equity_organization_agreement_id %}
PK of the table
{% enddocs %}

{% docs stg_deel_public__equity_organization_agreements__file_id %}
Reference to the file
{% enddocs %}

{% docs stg_deel_public__equity_organization_agreements__organization_id %}
Reference to the organization
{% enddocs %}

{% docs stg_deel_public__equity_organization_agreements__public_id %}
System public id
{% enddocs %}

{% docs stg_deel_public__equity_organization_agreements__created_as_type %}
Indicates whether the agreement was created as already signed or as custom or regular
{% enddocs %}

{% docs stg_deel_public__equity_organization_agreements__date_of_msa %}
The Master Service Agreement date of the terms_and_conditions and addendum types
{% enddocs %}

{% docs stg_deel_public__equity_organization_agreements__exhibit_letter %}
Exhibit letter value of the exhibit_letter agreement type
{% enddocs %}

{% docs stg_deel_public__equity_organization_agreements__price_per_eor %}
Price per EOR of the terms_and_conditions agreement type
{% enddocs %}

{% docs stg_deel_public__equity_organization_agreements__section_number %}
Section number of the "addendum" agreement type created as "standard" one.
{% enddocs %}

{% docs stg_deel_public__equity_organization_agreements__status %}
Status of the agreement
{% enddocs %}

{% docs stg_deel_public__equity_organization_agreements__type %}
Agreement type
{% enddocs %}

{% docs stg_deel_public__equity_organization_agreements__created_at %}
Date when the agreement was created
{% enddocs %}

{% docs stg_deel_public__equity_organization_agreements__signed_at %}
Agreement effective date
{% enddocs %}

{% docs stg_deel_public__equity_organization_agreements__updated_at %}
Date when the agreement was last updated
{% enddocs %}

# stg_deel_public__equity_organization_agreements_hris_profiles
{% docs stg_deel_public__equity_organization_agreements_hris_profiles__equity_organization_agreement_id %}
Reference to the equity organization agreement
{% enddocs %}

{% docs stg_deel_public__equity_organization_agreements_hris_profiles__hris_profile_id %}
Reference to the hris profile
{% enddocs %}

# stg_deel_public__daily_digest_email_settings
{% docs stg_deel_public__daily_digest_email_settings__is_active %}
is the email daily digest activated for this organization
{% enddocs %}

# stg_deel_public__legal_entity_credit_scores

{% docs stg_deel_public__legal_entity_credit_scores__insurance_buyer_id %}
This is the number we will use to identify the client for insurance purposes
{% enddocs %}

{% docs stg_deel_public__legal_entity_credit_scores__legal_entity_id %}
Reference to the legal_entity entity
{% enddocs %}

{% docs stg_deel_public__legal_entity_credit_scores__legal_entity_score_id %}
legal_entity_credit_scores table pk
{% enddocs %}

{% docs stg_deel_public__legal_entity_credit_scores__credit_limit %}
The limit of credit they can get from Deel
{% enddocs %}

{% docs stg_deel_public__legal_entity_credit_scores__credit_limit_currency %}
The credit limit currency
{% enddocs %}

{% docs stg_deel_public__legal_entity_credit_scores__credit_score %}
The current client score
{% enddocs %}

{% docs stg_deel_public__legal_entity_credit_scores__insurance_amount %}
Amount covered by insurance
{% enddocs %}

{% docs stg_deel_public__legal_entity_credit_scores__created_at %}
Creation date for legal entity credit score record 
{% enddocs %}

{% docs stg_deel_public__legal_entity_credit_scores__updated_at %}
Last time when the legal entity credit score record was updated
{% enddocs %}

# EOR Contract Job Scope Update Overview

{% docs stg_deel_public__eor_contract_job_scope_update_overview__job_scope_update_id %}
Unique key
{% enddocs %}

{% docs stg_deel_public__eor_contract_job_scope_update_overview__job_scope_update_oid %}
Unique key formatted as OID
{% enddocs %}

{% docs stg_deel_public__eor_contract_job_scope_update_overview__eor_contract_id %}
EOR Contract ID for which the job title/scope were changed
{% enddocs %}

{% docs stg_deel_public__eor_contract_job_scope_update_overview__edit_description %}
Description of edit
{% enddocs %}

{% docs stg_deel_public__eor_contract_job_scope_update_overview__is_auto_quote_validation_passed %}
Whether automatic quote validation was passed upon creation of the contract
{% enddocs %}

{% docs stg_deel_public__eor_contract_job_scope_update_overview__new_job_description %}
New job description after changes
{% enddocs %}

{% docs stg_deel_public__eor_contract_job_scope_update_overview__new_job_title %}
New job title after changes
{% enddocs %}

{% docs stg_deel_public__eor_contract_job_scope_update_overview__old_job_description %}
Old job description before changes
{% enddocs %}

{% docs stg_deel_public__eor_contract_job_scope_update_overview__old_job_title %}
Old job title before changes
{% enddocs %}

{% docs stg_deel_public__eor_contract_job_scope_update_overview__reason_for_edit %}
Reason for edits
{% enddocs %}

stg_deel_public__shield_contracts

{% docs deel_public_shield_contracts__contractId %}
Primary key - unique id of the contracts
{% enddocs %}

{% docs deel_public_shield_contracts__shieldAgreementDatumId %}
ID of the Shield agreement datum
{% enddocs %}

{% docs deel_public_shield_contracts__createdAt %}
Date of the contract creation
{% enddocs %}

{% docs deel_public_shield_contracts__updatedAt %}
Date of updating the contract
{% enddocs %}

{% docs deel_public_shield_contracts__shieldDepositRequiredBeforeSign %}
Boolean whether a deposit is required before signing
{% enddocs %}

{% docs deel_public_shield_contracts__is_deposit_required %}
Flag to different deposits for old and new contracts
{% enddocs %}

{% docs deel_public_shield_contracts__client_signature %}
Client's signature
{% enddocs %}

{% docs deel_public_shield_contracts__client_signed_at %}
When did client signed the contract
{% enddocs %}

{% docs deel_public_shield_contracts__client_signature_audit %}
Json with signature info
{% enddocs %}

# stg_deel_public__cost_centers

{% docs stg_deel_public__cost_centers__client_legal_entity_id %}
Legal entity id of the client
{% enddocs %}

{% docs stg_deel_public__cost_centers__cost_centers_id %}
Id of cost centers
{% enddocs %}

{% docs stg_deel_public__cost_centers__name %}
Name of the cost centers
{% enddocs %}

{% docs stg_deel_public__cost_centers__number %}
""
{% enddocs %}

{% docs stg_deel_public__cost_centers__created_at %}
Cost centers created at timestamp
{% enddocs %}

{% docs stg_deel_public__cost_centers__updated_at %}
Cost centers updated at timestamp
{% enddocs %}

# stg_deel_public__g2n_report_items_variance_reasons

{% docs stg_deel_public__g2n_report_items_variance_reasons__g2n_report_item_variance_reason_id %}
Id of the variance reason
{% enddocs %}

{% docs stg_deel_public__g2n_report_items_variance_reasons__is_active %}
Boolean field indicates whether the variance reason is active
{% enddocs %}

{% docs stg_deel_public__g2n_report_items_variance_reasons__country %}
Country code
{% enddocs %}

{% docs stg_deel_public__g2n_report_items_variance_reasons__default_note %}
Variance reason's default note
{% enddocs %}

{% docs stg_deel_public__g2n_report_items_variance_reasons__has_custom_note %}
Variance reason's custom note
{% enddocs %}

{% docs stg_deel_public__g2n_report_items_variance_reasons__title %}
Title of the variance reason
{% enddocs %}

{% docs stg_deel_public__g2n_report_items_variance_reasons__created_at %}
Variance reason's created at timestamp
{% enddocs %}

{% docs stg_deel_public__g2n_report_items_variance_reasons__updated_at %}
Variance reason's updated at timestamp
{% enddocs %}

# stg_deel_public__g2n_report_items_variances

{% docs stg_deel_public__g2n_report_items_variances__contract_id %}
Contract ID of the g2n report items variance
{% enddocs %}

{% docs stg_deel_public__g2n_report_items_variances__g2n_report_item_id %}
G2n report item id of the variance
{% enddocs %}

{% docs stg_deel_public__g2n_report_items_variances__g2n_report_item_variance_id %}
The ID of the variance
{% enddocs %}

{% docs stg_deel_public__g2n_report_items_variances__last_g2n_report_item_id %}
Last g2n report item id
{% enddocs %}

{% docs stg_deel_public__g2n_report_items_variances__payroll_event_id %}
Payroll event id
{% enddocs %}

{% docs stg_deel_public__g2n_report_items_variances__payroll_report_column_id %}
Payroll report column id
{% enddocs %}

{% docs stg_deel_public__g2n_report_items_variances__category %}
Category of the variance
{% enddocs %}

{% docs stg_deel_public__g2n_report_items_variances__difference %}
The amount difference of value vs last value
{% enddocs %}

{% docs stg_deel_public__g2n_report_items_variances__label %}
Label of the variance
{% enddocs %}

{% docs stg_deel_public__g2n_report_items_variances__last_value %}
The last value of the g2n report item
{% enddocs %}

{% docs stg_deel_public__g2n_report_items_variances__percentual_difference %}
The difference amount devided by last value
{% enddocs %}

{% docs stg_deel_public__g2n_report_items_variances__status %}
The status of the variance
{% enddocs %}

{% docs stg_deel_public__g2n_report_items_variances__subcategory %}
Subcategory of the variance
{% enddocs %}

{% docs stg_deel_public__g2n_report_items_variances__value %}
Original value of the g2n report item
{% enddocs %}

{% docs stg_deel_public__g2n_report_items_variances__created_at %}
Variance created at timestamp
{% enddocs %}

{% docs stg_deel_public__g2n_report_items_variances__updated_at %}
Variance updated at timestamp
{% enddocs %}

# stg_deel_public__g2n_report_items_variance_explanations

{% docs stg_deel_public__g2n_report_items_variance_explanations__reason_id %}
The reason id of the variance explanation
{% enddocs %}

{% docs stg_deel_public__g2n_report_items_variance_explanations__g2n_item_variance_explanation_id %}
The id of the variance explanation
{% enddocs %}

{% docs stg_deel_public__g2n_report_items_variance_explanations__variance_id %}
The id of the variance
{% enddocs %}

{% docs stg_deel_public__g2n_report_items_variance_explanations__note %}
The note of variance explanation
{% enddocs %}

{% docs stg_deel_public__g2n_report_items_variance_explanations__created_at %}
Variance explanation created at timestamp
{% enddocs %}

{% docs stg_deel_public__g2n_report_items_variance_explanations__updated_at %}
Variance explanation updated at timestamp
{% enddocs %}

# stg_deel_public__hris_employments

{% docs stg_deel_public__hris_employments__client_legal_entity_id %}
Reference to the client legal entity
{% enddocs %}

{% docs stg_deel_public__hris_employments__contract_oid %}
Reference to the contract
{% enddocs %}

{% docs stg_deel_public__hris_employments__hris_employment_id %}
System public id. Table PK
{% enddocs %}

{% docs stg_deel_public__hris_employments__hris_profile_id %}
Reference to the hris profile
{% enddocs %}

{% docs stg_deel_public__hris_employments__team_id %}
Reference to Team
{% enddocs %}

{% docs stg_deel_public__hris_employments__amendment_status %}
Employment amendment status
{% enddocs %}

{% docs stg_deel_public__hris_employments__contract_coverage %}
Employment contract coverage
{% enddocs %}

{% docs stg_deel_public__hris_employments__country %}
Employment country
{% enddocs %}

{% docs stg_deel_public__hris_employments__hiring_status %}
Employment hiring status
{% enddocs %}

{% docs stg_deel_public__hris_employments__is_primary %}
Indicates if the employment is the primary one
{% enddocs %}

{% docs stg_deel_public__hris_employments__job_title %}
Employment job title
{% enddocs %}

{% docs stg_deel_public__hris_employments__name %}
Employment name
{% enddocs %}

{% docs stg_deel_public__hris_employments__seniority_level %}
Employment seniority level
{% enddocs %}

{% docs stg_deel_public__hris_employments__state %}
Employment state
{% enddocs %}

{% docs stg_deel_public__hris_employments__completion_date %}
Date when the employment finishes
{% enddocs %}

{% docs stg_deel_public__hris_employments__created_at %}
Date when the entry was created
{% enddocs %}

{% docs stg_deel_public__hris_employments__start_date %}
Date when the employment starts
{% enddocs %}

{% docs stg_deel_public__hris_employments__updated_at %}
Date when the entry was last updated
{% enddocs %}

# stg_deel_public__hris_compensations

{% docs stg_deel_public__hris_compensations__hris_compensation_id %}
Table PK
{% enddocs %}

{% docs stg_deel_public__hris_compensations__hris_employment_id %}
Reference to the hris employment
{% enddocs %}

{% docs stg_deel_public__hris_compensations__compensation_type %}
Employment compensation type
{% enddocs %}

{% docs stg_deel_public__hris_compensations__currency %}
Employment compensation currency
{% enddocs %}

{% docs stg_deel_public__hris_compensations__rate %}
Employment compensation rate
{% enddocs %}

{% docs stg_deel_public__hris_compensations__scale %}
Employment compensation scale
{% enddocs %}

{% docs stg_deel_public__hris_compensations__created_at %}
Date when the entry was created
{% enddocs %}

{% docs stg_deel_public__hris_compensations__updated_at %}
Date when the entry was last updated
{% enddocs %}

# stg_deel_public__hourly_report_root_presets

{% docs deel_public__hourly_report_root_presets__hourly_report_root_preset_id %}
PK of the table
{% enddocs %}

{% docs deel_public__hourly_report_root_presets__public_id %}
System public id
{% enddocs %}

{% docs deel_public__hourly_report_root_presets__organization_id %}
Organization reference
{% enddocs %}

{% docs deel_public__hourly_report_root_presets__title %}
Title of root preset
{% enddocs %}

{% docs deel_public__hourly_report_root_presets__description %}
Description of root preset
{% enddocs %}

{% docs deel_public__hourly_report_root_presets__status %}
Current status of root preset
{% enddocs %}

{% docs deel_public__hourly_report_root_presets__attachment_key %}
Storage key of attachment
{% enddocs %}

{% docs deel_public__hourly_report_root_presets__attachment_filename %}
Readable name of attachment file
{% enddocs %}

{% docs deel_public__hourly_report_root_presets__created_at %}
Timestamp when the record was created
{% enddocs %}

{% docs deel_public__hourly_report_root_presets__updated_at %}
Timestamp when the record was updated
{% enddocs %}

{% docs deel_public__hourly_report_root_presets__attachment_updated_at %}
Timestamp when attachment was changed
{% enddocs %}

# stg_deel_public__hourly_report_presets

{% docs deel_public__hourly_report_presets__hourly_report_preset_id %}
PK of the table
{% enddocs %}

{% docs deel_public__hourly_report_presets__public_id %}
System public id
{% enddocs %}

{% docs deel_public__hourly_report_presets__contract_id %}
Reference to the contract
{% enddocs %}

{% docs deel_public__hourly_report_presets__work_statement_id %}
Reference to the work statement
{% enddocs %}

{% docs deel_public__hourly_report_presets__hourly_report_root_preset_id %}
{% enddocs %}


{% docs deel_public__hourly_report_presets__title %}
Title of root preset
{% enddocs %}

{% docs deel_public__hourly_report_presets__description %}
Description of root preset
{% enddocs %}

{% docs deel_public__hourly_report_presets__attachment_key %}
Storage key of attachment
{% enddocs %}

{% docs deel_public__hourly_report_presets__attachment_filename %}
Readable name of attachment file
{% enddocs %}

{% docs deel_public__hourly_report_presets__rate %}
Custom rate for connected hourly report
{% enddocs %}

{% docs deel_public__hourly_report_presets__created_at %}
Timestamp when the record was created
{% enddocs %}

{% docs deel_public__hourly_report_presets__updated_at %}
Timestamp when the record was updated
{% enddocs %}

{% docs deel_public__hourly_report_presets__attachment_updated_at %}
Timestamp when attachment was changed
{% enddocs %}

# stg_deel_public__document_signatures

{% docs stg_deel_public__document_signatures__client_signer_profile_id %}
The profile who signed as client
{% enddocs %}

{% docs stg_deel_public__document_signatures__contractor_signer_profile_id %}
The profile who signed as contractor, usually Deel
{% enddocs %}

{% docs stg_deel_public__document_signatures__document_signature_id %}
Unique identifier of Document Signature
{% enddocs %}

{% docs stg_deel_public__document_signatures__client_job_title %}
Client job title used in signature
{% enddocs %}

{% docs stg_deel_public__document_signatures__client_signature %}
Signature of the client
{% enddocs %}

{% docs stg_deel_public__document_signatures__contractor_job_title %}
Contractor job title used in signature
{% enddocs %}

{% docs stg_deel_public__document_signatures__contractor_signature %}
Signature of the contractor
{% enddocs %}

{% docs stg_deel_public__document_signatures__client_signed_at %}
Date of signature by client side of the document
{% enddocs %}

{% docs stg_deel_public__document_signatures__contractor_signed_at %}
Date of signature by contractor side of the document, usually Dee
{% enddocs %}

{% docs stg_deel_public__document_signatures__signed_at %}
Source of truth for the last signature date - when document was signed by both parties, should duplicate either client or contractor signed field
{% enddocs %}

# stg_deel_public__supporting_legal_documents

{% docs stg_deel_public__supporting_legal_documents__client_legal_entity_id %}
The legal entity of the client who signed this document
{% enddocs %}

{% docs stg_deel_public__supporting_legal_documents__contractor_legal_entity_id %}
The legal entity of the contractor who signed this document, usually Deel
{% enddocs %}

{% docs stg_deel_public__supporting_legal_documents__document_template_id %}
Reference to the supporting document template
{% enddocs %}

{% docs stg_deel_public__supporting_legal_documents__old_id %}
Temp column with EORAddon id to be able to track possible migration bugs
{% enddocs %}

{% docs stg_deel_public__supporting_legal_documents__related_document_id %}
Reference to the related document in case the documents are connected with each other
{% enddocs %}

{% docs stg_deel_public__supporting_legal_documents__signature_id %}
Join key to document_signatures
{% enddocs %}

{% docs stg_deel_public__supporting_legal_documents__supporting_legal_document_id %}
Unique identifier for supporting legal document
{% enddocs %}

{% docs stg_deel_public__supporting_legal_documents__template_instance_id %}
Template instance id (references eor_experience.template_instances)
{% enddocs %}

{% docs stg_deel_public__supporting_legal_documents__attachment %}
Name of the file attachment, if it is present it means there was a non-standard (custom) file uploaded
{% enddocs %}

{% docs stg_deel_public__supporting_legal_documents__domains %}
The domains to which this document belongs
{% enddocs %}

{% docs stg_deel_public__supporting_legal_documents__file_path %}
S3 path to the document
{% enddocs %}

{% docs stg_deel_public__supporting_legal_documents__is_migrated %}
If the document is migrated from old structure
{% enddocs %}

{% docs stg_deel_public__supporting_legal_documents__type %}
Type of the document, e.g. MSA addendum
{% enddocs %}

{% docs stg_deel_public__supporting_legal_documents__effective_date %}
The effective date of this document
{% enddocs %}

# stg_deel_public__contract_supporting_legal_documents

{% docs stg_deel_public__contract_supporting_legal_documents__contract_id %}
Contract ID
{% enddocs %}

{% docs stg_deel_public__contract_supporting_legal_documents__contract_supporting_legal_document_id %}
Unique identifier for the link between Contract and Supporting Legal Document
{% enddocs %}

{% docs stg_deel_public__contract_supporting_legal_documents__supporting_legal_document_id %}
Supporting Legal Document ID
{% enddocs %}

# stg_deel_public__supporting_document_templates

{% docs stg_deel_public__supporting_document_templates__supporting_document_template_id %}
Unique identifier of supporting document template
{% enddocs %}

{% docs stg_deel_public__supporting_document_templates__country %}
Country for which the template is active. Renamed to country_old on prod - to be confirmed if this is deprecated.
{% enddocs %}

{% docs stg_deel_public__supporting_document_templates__domains %}
The domains to which this document belongs
{% enddocs %}

{% docs stg_deel_public__supporting_document_templates__is_active %}
Specify if the template is currently used
{% enddocs %}

{% docs stg_deel_public__supporting_document_templates__name %}
Name of the template
{% enddocs %}

{% docs stg_deel_public__supporting_document_templates__type %}
Type of the document, e.g. MSA addendum
{% enddocs %}

# stg_deel_public__g2n_report_items_variance_automated_explanations

{% docs stg_deel_public__g2n_report_items_variance_automated_explanations__reason_id %}
The reason id of the variance explanation
{% enddocs %}

{% docs stg_deel_public__g2n_report_items_variance_automated_explanations__g2n_item_variance_automated_explanation_id %}
The id of the automated variance explanation
{% enddocs %}

{% docs stg_deel_public__g2n_report_items_variance_automated_explanations__variance_id %}
The id of the variance
{% enddocs %}

{% docs stg_deel_public__g2n_report_items_variance_automated_explanations__confidence %}
The probability that the model defines reason correctly
{% enddocs %}

{% docs stg_deel_public__g2n_report_items_variance_automated_explanations__created_at %}
Variance explanation created at timestamp
{% enddocs %}

{% docs stg_deel_public__g2n_report_items_variance_automated_explanations__updated_at %}
Variance explanation updated at timestamp
{% enddocs %}

{% docs stg_deel_public__g2n_report_items_variance_automated_explanations___fivetran_synced %}
Timestamp when fivetran was synced
{% enddocs %}

# stg_deel_public__async_tasks

{% docs stg_deel_public__async_tasks__async_task_id %}
Table PK
{% enddocs %}

{% docs stg_deel_public__async_tasks__payroll_event_id %}
Reference to payroll events
{% enddocs %}

{% docs stg_deel_public__async_tasks__public_id %}
System public id
{% enddocs %}

{% docs stg_deel_public__async_tasks__task_description %}
User friendly description of an individual task
{% enddocs %}

{% docs stg_deel_public__async_tasks__task_status %}
The status of the async task
{% enddocs %}

{% docs stg_deel_public__async_tasks__task_type %}
Type of the task, decided by the client
{% enddocs %}

{% docs stg_deel_public__async_tasks__created_at %}
Date when table record was created
{% enddocs %}

{% docs stg_deel_public__async_tasks__task_ended_at %}
The time the task finished executing, can be used to track the time it took to complete the task
{% enddocs %}

{% docs stg_deel_public__async_tasks__task_started_at %}
The time the task started executing, can be used to track the time it took to complete the task
{% enddocs %}

{% docs stg_deel_public__async_tasks__updated_at %}
Date when table record was last updated
{% enddocs %}

# stg_deel_public__compliance_docs_validation_logs

{% docs stg_deel_public__compliance_docs_validation_logs__compliance_doc_validation_id %}
Unique Identifier for each document validation. Primary key of this model.
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__public_id %}
Public identifier of the document validation
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__contract_id %}
ID of the employee contract that the document has been submitted for
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__s3_key %}
S3 bucket location that the document is stored in
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__document_type %}
Type of document that has been submitted for validation eg. passport
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__is_submitted_with_failure %}
Boolean to indicate whether the document validation was submitted with a failure
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__is_validation_passed %}
Boolean to indicate whether the document validation passed
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__is_rejected_for_wrong_document %}
Boolean to indicate whether the document had the rejection reason 'WRONG_DOCUMENT'
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__is_rejected_for_poor_quality %}
Boolean to indicate whether the document had the rejection reason 'POOR_QUALITY'
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__is_rejected_for_document_expired %}
Boolean to indicate whether the document had the rejection reason 'DOCUMENT_EXPIRED'
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__is_rejected_for_inaccurate_data %}
Boolean to indicate whether the document had the rejection reason 'INACCURATE_DATA'
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__has_valid_date_of_birth %}
Boolean to indicate whether the validation could find a valid date of birth on the document
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__has_valid_first_name %}
Boolean to indicate whether the validation could find a valid first name on the document
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__has_valid_last_name %}
Boolean to indicate whether the validation could find a valid last name on the document
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__has_valid_nationality %}
Boolean to indicate whether the validation could find a valid nationality on the document
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__validation_expires_at %}
Timestamp of when the document validation expires. This is 15 days after the validation was created.
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__validation_updated_at %}
Timestamp of when the document validation was last updated
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__validation_created_at %}
Timestamp of when the document validation was created
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__rejection_reasons %}
Raw JSON field that lists the rejection reasons linked to the document validation 
{% enddocs %}

{% docs stg_deel_public__compliance_docs_validation_logs__verification_response %}
Raw variant field that contains all details of the validation
{% enddocs %}

# stg_deel_public__hris_teams

{% docs stg_deel_public__hris_teams__external_id %}
""
{% enddocs %}

{% docs stg_deel_public__hris_teams__hris_org_structure_id %}
""
{% enddocs %}

{% docs stg_deel_public__hris_teams__hris_team_id %}
""
{% enddocs %}

{% docs stg_deel_public__hris_teams__parent_id %}
""
{% enddocs %}

{% docs stg_deel_public__hris_teams__hris_team_name %}
""
{% enddocs %}

{% docs stg_deel_public__hris_teams__created_at %}
""
{% enddocs %}

{% docs stg_deel_public__hris_teams__updated_at %}
""
{% enddocs %}

{% docs stg_deel_public__hris_teams___fivetran_synced %}
""
{% enddocs %}

# stg_deel_public__hris_positions

{% docs stg_deel_public__hris_positions__hris_position_id %}
""
{% enddocs %}

{% docs stg_deel_public__hris_positions__hris_profile_id %}
""
{% enddocs %}

{% docs stg_deel_public__hris_positions__hris_team_id %}
""
{% enddocs %}

{% docs stg_deel_public__hris_positions__role_id %}
""
{% enddocs %}

{% docs stg_deel_public__hris_positions__is_supportive %}
""
{% enddocs %}

{% docs stg_deel_public__hris_positions__created_at %}
""
{% enddocs %}

{% docs stg_deel_public__hris_positions__updated_at %}
""
{% enddocs %}

{% docs stg_deel_public__hris_positions___fivetran_synced %}
""
{% enddocs %}

# stg_deel_public__hris_org_structures

{% docs stg_deel_public__hris_org_structures__external_id %}
""
{% enddocs %}

{% docs stg_deel_public__hris_org_structures__hris_org_structure_id %}
""
{% enddocs %}

{% docs stg_deel_public__hris_org_structures__organization_id %}
""
{% enddocs %}

{% docs stg_deel_public__hris_org_structures__are_roles_enabled %}
""
{% enddocs %}

{% docs stg_deel_public__hris_org_structures__is_multiselect %}
""
{% enddocs %}

{% docs stg_deel_public__hris_org_structures__org_structure_name %}
""
{% enddocs %}

{% docs stg_deel_public__hris_org_structures__org_structure_type %}
""
{% enddocs %}

{% docs stg_deel_public__hris_org_structures__created_at %}
""
{% enddocs %}

{% docs stg_deel_public__hris_org_structures__updated_at %}
""
{% enddocs %}

{% docs stg_deel_public__hris_org_structures___fivetran_synced %}
""
{% enddocs %}

# stg_deel_public__termination_impacts

{% docs stg_deel_public__termination_impacts__termination_impact_id %}
Primary Key for table
{% enddocs %}

{% docs stg_deel_public__termination_impacts__public_id %}
Public ID for exposure to clients
{% enddocs %}

{% docs stg_deel_public__termination_impacts__organization_id %}
FK to Organization table
{% enddocs %}

{% docs stg_deel_public__termination_impacts__termination_impact %}
""
{% enddocs %}

{% docs stg_deel_public__termination_impacts__status %}
""
{% enddocs %}

{% docs stg_deel_public__termination_impacts__created_at %}
""
{% enddocs %}

{% docs stg_deel_public__termination_impacts__updated_at %}
""
{% enddocs %}

{% docs stg_deel_public__termination_impacts__hiring_types %}
""
{% enddocs %}

# stg_deel_public__ready_reports_templates

{% docs stg_deel_public__ready_reports_templates__created_by_user_id %}
The user id of the prm who created the template
{% enddocs %}

{% docs stg_deel_public__ready_reports_templates__ready_report_template_id %}
Primary key of the table
{% enddocs %}

{% docs stg_deel_public__ready_reports_templates__content %}
Content
{% enddocs %}

{% docs stg_deel_public__ready_reports_templates__country_code %}
Country code of the report
{% enddocs %}

{% docs stg_deel_public__ready_reports_templates__functions %}
""
{% enddocs %}

{% docs stg_deel_public__ready_reports_templates__is_completed %}
Boolean indidates whether the report template is completed
{% enddocs %}

{% docs stg_deel_public__ready_reports_templates__is_eor %}
Boolean indidates whether the report template is for eor
{% enddocs %}

{% docs stg_deel_public__ready_reports_templates__is_gp %}
Boolean indidates whether the report template is for gp
{% enddocs %}

{% docs stg_deel_public__ready_reports_templates__raw_data_content %}
Raw data content
{% enddocs %}

{% docs stg_deel_public__ready_reports_templates__raw_data_file_key %}
""
{% enddocs %}

{% docs stg_deel_public__ready_reports_templates__report_template_name %}
Report template name
{% enddocs %}

{% docs stg_deel_public__ready_reports_templates__report_type %}
Report type
{% enddocs %}

{% docs stg_deel_public__ready_reports_templates__created_at %}
Report created at timestamp
{% enddocs %}

{% docs stg_deel_public__ready_reports_templates__updated_at %}
Report updated at timestamp
{% enddocs %}

