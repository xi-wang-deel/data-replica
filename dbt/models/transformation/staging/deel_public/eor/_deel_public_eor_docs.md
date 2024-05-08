# stg_deel_public_eor__eor_contract_addons

{% docs deel_public_eor__eor_contract_addons_unique_id %}
Primary key for each record. This is just artificial fivetran ID to make sure all records are unique. 
{% enddocs %}

{% docs deel_public_eor__eor_contract_addons_addon_id %}
Addon ID that can be used to join EORADDONS table.
{% enddocs %}

{% docs deel_public_eor__eor_contract_addons_eor_contract_id %}
EOR Contract ID that can be used to join EORCONTRACTS table.
{% enddocs %}

# stg_deel_public_eor__eor_employee_post_onboardings
{% docs deel_public_eor_employee_post_onboardings__post_onboarding_id %}
Post onboarding unique id.
{% enddocs %}

{% docs deel_public_eor_employee_post_onboardings__eor_contract_id %}
EOR Contract ID that can be used to join EORCONTRACTS table.
{% enddocs %}

{% docs deel_public_eor_employee_post_onboardings__created_at %}
Timestamp when post onboarding record was created.
{% enddocs %}

{% docs deel_public_eor_employee_post_onboardings__updated_at %}
Timestamp when any post onboarding record was recently updated.
{% enddocs %}

{% docs deel_public_eor_employee_post_onboardings__social_security_enrollment_status %}
Status of the social security enrollment task.
{% enddocs %}

{% docs deel_public_eor_employee_post_onboardings__medical_check_status %}
Status of the medical check task.
{% enddocs %}

{% docs deel_public_eor_employee_post_onboardings__mandatory_trainings_status %}
Status of the mandatory trainings task.
{% enddocs %}

{% docs deel_public_eor_employee_post_onboardings__health_benefit_status %}
Status of the health benefit task.
{% enddocs %}

{% docs deel_public_eor_employee_post_onboardings__pension_benefit_status %}
Status of the pension benefit.
{% enddocs %}

{% docs deel_public_eor_employee_post_onboardings__e_verify_status %}
Status of the e-verify task.
{% enddocs %}

{% docs deel_public_eor_employee_post_onboardings__i9_status %}
Status of the I9 task.
{% enddocs %}

{% docs deel_public_eor_employee_post_onboardings__pit_registration_status %}
Status of the PIT registration task.
{% enddocs %}

{% docs deel_public_eor_employee_post_onboardings__tax_ruling_30_status %}
Status of the 30% tax ruling task.
{% enddocs %}

{% docs deel_public_eor_employee_post_onboardings__bank_details_check_status %}
Status of the bank details check task.
{% enddocs %}

{% docs deel_public_eor_employee_post_onboardings__jd_translation__status %}
Status of the JD translation task.
{% enddocs %}

{% docs deel_public_eor_employee_post_onboardings__ea_category_status %}
Status of the EA category task.
{% enddocs %}

{% docs deel_public_eor_employee_post_onboardings__mom_pep_notification_status %}
Status of the MOM PEP notification task.
{% enddocs %}

{% docs deel_public_eor_employee_post_onboardings__t2_card_registration_status %}
Status of the T2 card registration task.
{% enddocs %}

{% docs deel_public_eor_employee_post_onboardings__cor_code_status %}
Status of the COR code task.
{% enddocs %}

{% docs deel_public_eor_employee_post_onboardings__visa_application_status %}
Status of the visa application task.
{% enddocs %}

{% docs deel_public_eor_employee_post_onboardings__education_level_and_title_status %}
Status of the education level and title task.
{% enddocs %}

{% docs deel_public_eor_employee_post_onboardings__service_book_enrollment_status %}
Status of the service book enrollment tasks.
{% enddocs %}

{% docs deel_public_eor_employee_post_onboardings__edf_form_status %}
Status of the EDF form task.
{% enddocs %}

# stg_deel_public__benefits

{% docs deel_public_eor__benefits_benefit_id %}
Unique id for each benefit
{% enddocs %}

{% docs deel_public_eor__benefits_name %}
Name for each benefit
{% enddocs %}

{% docs deel_public_eor__benefits_description %}
Description of each benefit
{% enddocs %}

{% docs deel_public_eor__benefits_created_at %}
Timestamp for record creation
{% enddocs %}

{% docs deel_public_eor__benefits_updated_at %}
Timestamp for record update
{% enddocs %}

# stg_deel_public_eor__amendment_items

{% docs deel_public_eor__amendment_items_item_id %}
Unique id for each row
{% enddocs %}

{% docs deel_public_eor__amendment_items_eor_sow_id %}
Related id to EOR SOW table
{% enddocs %}

{% docs deel_public_eor__amendment_items_amended_item %}
Item amended 
{% enddocs %}

{% docs deel_public_eor__amendment_items_previous_value %}
Old value of amended item
{% enddocs %}

{% docs deel_public_eor__amendment_items_new_value %}
New value of amended item
{% enddocs %}

{% docs deel_public_eor__amendment_items_created_at %}
Timestamp for record creation
{% enddocs %}

# stg_deel_public_eor__amendment_logs

{% docs deel_public_eor__amendment_logs_log_id %}
Unique id for each row
{% enddocs %}

{% docs deel_public_eor__amendment_logs_actioner_user_id %}
Related user id for person action that generated log record
{% enddocs %}

{% docs deel_public_eor__amendment_logs_eor_sow_id %}
Related id to EOR SOW table
{% enddocs %}

{% docs deel_public_eor__amendment_logs_previous_log_id %}
Related id for previous log record
{% enddocs %}

{% docs deel_public_eor__amendment_logs_action %}
Action for each log record
{% enddocs %}

{% docs deel_public_eor__amendment_logs_created_at %}
Timestamp for record creation
{% enddocs %}

# stg_deel_public_eor__eor_addons

{% docs deel_public_eor__eor_addons_addon_id %}
Unique id for each row
{% enddocs %}

{% docs deel_public_eor__eor_addons_eor_team_id %}
{% enddocs %}

{% docs deel_public_eor__eor_addons_client_team_id %}
{% enddocs %}

{% docs deel_public_eor__eor_addons_signed_for_eor_contract_id %}
{% enddocs %}

{% docs deel_public_eor__eor_addons_client_id %}
{% enddocs %}

{% docs deel_public_eor__eor_addons_employee_id %}
{% enddocs %}

{% docs deel_public_eor__eor_addons_country %}
{% enddocs %}

{% docs deel_public_eor__eor_addons_original_msa_contract_oid %}
{% enddocs %}

{% docs deel_public_eor__eor_addons_addon_type %}
{% enddocs %}

{% docs deel_public_eor__eor_addons_attachment %}
{% enddocs %}

{% docs deel_public_eor__eor_addons_template_name %}
{% enddocs %}

{% docs deel_public_eor__eor_addons_annex_number %}
{% enddocs %}

{% docs deel_public_eor__eor_addons_is_deel %}
{% enddocs %}

{% docs deel_public_eor__eor_addons_deel_signed_at %}
{% enddocs %}

{% docs deel_public_eor__eor_addons_created_at %}
{% enddocs %}

{% docs deel_public_eor__eor_addons_deleted_at %}
{% enddocs %}

{% docs deel_public_eor__eor_addons_fully_signed_at %}
{% enddocs %}

{% docs deel_public_eor__eor_addons_effective_date %}
{% enddocs %}

{% docs deel_public_eor__eor_addons_client_signed_at %}
{% enddocs %}

{% docs deel_public_eor__eor_addons_updated_at %}
{% enddocs %}




# stg_deel_public_eor__eor_addons

{% docs stg_deel_public_eor__eor_sow_eor_sow_id %}
Unique id for each row
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_eor_contract_id %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_employee_template_id %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_client_template_id %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_employee_personal_id %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_seniority_id %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_actioned_by %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_requested_by %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_previous_active_eorsow_id %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_job_title %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_employee_legal_name %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_employee_email %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_employee_address %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_employee_nationality %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_employment_type %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_variable %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_organization_type %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_holidays_type %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_probation_period_type %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_scope %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_status %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_employee_qualification %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_eor_client_signature %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_eor_employee_signature %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_employee_signature %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_client_signature %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_amendment_type %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_notice_period_type %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_document_type %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_employer_cost %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_management_fee %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_health_benefit %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_annual_variable_compensation %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_holidays %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_probation_period %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_management_fee_usd %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_salary %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_sick_leave_days %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_eor_management_fee %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_eor_management_fee_usd %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_notice_period_after_probation %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_notice_period_during_probation %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_is_initial %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_is_created_by_admin %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_start_date %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_late_start_date %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_effective_date %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_end_date %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_created_at %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_updated_at %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_sent_to_client_at %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_sent_to_employee_at %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_eor_client_signed_at %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_eor_employee_signed_at %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_client_signed_at %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_employee_signed_at %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_amended_items %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_work_schedule %}
{% enddocs %}

{% docs stg_deel_public_eor__eor_sow_time_off_type %}
Legal or specific time off
{% enddocs %}

# stg_deel_public_eor__deposit_accruals

{% docs deel_public_eor__deposit_accruals_deposit_accrual_id %}
Primary key for each record.
{% enddocs %}

{% docs deel_public_eor__deposit_accruals_eor_contract_id %}
EOR Contract ID that can be used to join EORCONTRACTS table.
{% enddocs %}

{% docs deel_public_eor__deposit_accruals_status %}
Status of deposit accrual
{% enddocs %}

{% docs deel_public_eor__deposit_accruals_reference %}
Reference field
{% enddocs %}

{% docs deel_public_eor__deposit_accruals_type %}
Type of accrual
{% enddocs %}

{% docs deel_public_eor__deposit_accruals_total %}
Total deposit accrual
{% enddocs %}

{% docs deel_public_eor__deposit_accruals_total_months %}
Number of months accrued
{% enddocs %}

{% docs deel_public_eor__deposit_accruals_months_left %}
Months left to accrue 
{% enddocs %}

{% docs deel_public_eor__deposit_accruals_updated_at %}
Timestamp of record last update
{% enddocs %}

{% docs deel_public_eor__deposit_accruals_created_at %}
Timestamp of record creation
{% enddocs %}



# stg_deel_public_eor__eors

{% docs deel_public_eor__eors_eor_id %}
Primary key for each record.
{% enddocs %}

{% docs deel_public_eor__eors_profile_id %}
{% enddocs %}

{% docs deel_public_eor__eors_team_id %}
{% enddocs %}

{% docs deel_public_eor__eors_eor_taxdata_id %}
{% enddocs %}

{% docs deel_public_eor__eors_last_health_provider_id %}
{% enddocs %}

{% docs deel_public_eor__eors_icp_id %}
{% enddocs %}

{% docs deel_public_eor__eors_legal_entity_id %}
{% enddocs %}

{% docs deel_public_eor__eors_billing_legal_entity_id %}
{% enddocs %}

{% docs deel_public_eor__internal_name %}
{% enddocs %}

{% docs deel_public_eor__eors_country %}
{% enddocs %}

{% docs deel_public_eor__eors_original_eor_management_commission %}
{% enddocs %}

{% docs deel_public_eor__eors_quote_currency %}
{% enddocs %}

{% docs deel_public_eor__eors_first_payroll_lock %}
{% enddocs %}

{% docs deel_public_eor__eors_second_payroll_lock %}
{% enddocs %}

{% docs deel_public_eor__eors_first_payroll_end %}
{% enddocs %}

{% docs deel_public_eor__eors_payroll_cycle_type %}

{% enddocs %}

{% docs deel_public_eor__eors_signatory_position %}
{% enddocs %}

{% docs deel_public_eor__eors_sample_ea_file_name %}
{% enddocs %}

{% docs deel_public_eor__eors_health_insurance_status %}
Months left to accrue 
{% enddocs %}

{% docs deel_public_eor__eors_pay_day_type %}
{% enddocs %}

{% docs deel_public_eor__eors_is_deel %}
{% enddocs %}

{% docs deel_public_eor__eors_is_enabled %}
{% enddocs %}

{% docs deel_public_eor__eors_has_health_insurance %}
{% enddocs %}

{% docs deel_public_eor__eors_has_work_visa %}
{% enddocs %}

{% docs deel_public_eor__eors_is_deposit_accrual_enabled %}
{% enddocs %}

{% docs deel_public_eor__eors_is_affiliate %}
{% enddocs %}

{% docs deel_public_eor__eors_is_internal %}
{% enddocs %}

{% docs deel_public_eor__eors_is_invoice_breakdown_enabled %}
{% enddocs %}

{% docs deel_public_eor__eors_is_countersign_enabled %}
{% enddocs %}

{% docs deel_public_eor__eors_is_deel_or_affiliate %}
is_deel = true or is_affiliate = true
{% enddocs %}

{% docs deel_public_eor__eors_payment_due_day %}
{% enddocs %}

{% docs deel_public_eor__eors_pay_day %}
{% enddocs %}

{% docs deel_public_eor__is_employee_agreement_countersign_enabled %}
Controls the automatic countersignature by Deel on the Employment Agreement docs
{% enddocs %}

{% docs deel_public_eor_contracts__cancellation_reason %}
A reason behind contract onboarding cancellation.
{% enddocs %}

{% docs deel_public_eor_contracts__cancellation_message %}
A detailed reasoning (free text) behind contract onboarding cancellation.
{% enddocs %}

{% docs deel_public_eor_contracts__is_employee_onboarding_delayed %}
Flag indicating if employee onboarding is delayed. 
{% enddocs %}

{% docs deel_public_eor_contracts__is_early_invoice_enabled %}
Flag indicating if early invoicing is enabled for the EOR contract. Flag is enabled at an organization-level.
{% enddocs %}

{% docs deel_public_eor_contracts__is_consultant_contract %}
Determines whether EOR is employed by Deel to provide consultancy services to the client.
{% enddocs %}

# stg_deel_public__eor_sow_qes

{% docs stg_deel_public__eor_sow_qes__qes_db_id %}
Auto increment primary key of this table
{% enddocs %}

{% docs stg_deel_public__eor_sow_qes__qes_id %}
QES ID - only applicable for on platform flow
{% enddocs %}

{% docs stg_deel_public__eor_sow_qes__eor_sow_id %}
SOW ID - foreign key to eor_sow table
{% enddocs %}

{% docs stg_deel_public__eor_sow_qes__qes_verification_program_id %}
ID of QES verification program - foreign key to qes_verification_programs table
{% enddocs %}

{% docs stg_deel_public__eor_sow_qes__qes_status %}
Current status of QES - only applicable for on platform flow
{% enddocs %}

{% docs stg_deel_public__eor_sow_qes__created_at %}
Timestamp when QES record was created
{% enddocs %}

{% docs stg_deel_public__eor_sow_qes__updated_at %}
Timestamp when QES record was last updated
{% enddocs %}

{% docs stg_deel_public__eor_sow_qes__fivetran_synced %}
Timestamp when QES record was synced in fivetran
{% enddocs %}

{% docs stg_deel_public__eor_sow_qes__is_on_platform %}
Flag T/F indicating if QES is on platform
{% enddocs %}

{% docs stg_deel_public__eor_sow_qes__is_off_platform %}
Flag T/F indicating if QES is off platform
{% enddocs %}

# stg_deel_public__eor_quote_rejections

{% docs stg_deel_public__eor_quote_rejections__eor_quote_rejection_id %}
ID of the quote rejection
{% enddocs %}

{% docs stg_deel_public__eor_quote_rejections__eor_contract_id %}
ID of the EOR contract
{% enddocs %}

{% docs stg_deel_public__eor_quote_rejections__rejected_by_profile_id %}
ID of the profile who made the rejection
{% enddocs %}

{% docs stg_deel_public__eor_quote_rejections__rejection_type %}
Whether the quote was rejected by the client/internal deel agent
{% enddocs %}

{% docs stg_deel_public__eor_quote_rejections__rejection_reason %}
Reason for the rejection
{% enddocs %}

{% docs stg_deel_public__rejection_message %}
Detailed reason for the rejection
{% enddocs %}

# stg_deel_public__eor_incorrect_quote_validation_reports

{% docs stg_deel_public__eor_incorrect_quote_validation_reports__quote_validation_report_id %}
Unique ID of the quote validation feedback report
{% enddocs %}

{% docs stg_deel_public__eor_incorrect_quote_validation_reports__reporter_user_id %}
Id of user who reports the incorrect validation
{% enddocs %}

{% docs stg_deel_public__eor_incorrect_quote_validation_reports__additional_info %}
Additional info about why validation result is incorrect
{% enddocs %}

{% docs stg_deel_public__eor_incorrect_quote_validation_reports__incorrect_job_scope_result %}
Determines whether job scope validation result is incorrect or not
{% enddocs %}

{% docs stg_deel_public__eor_incorrect_quote_validation_reports__incorrect_job_title_result %}
Determines whether job title validation result is incorrect or not
{% enddocs %}

{% docs stg_deel_public__eor_incorrect_quote_validation_reports__job_scope %}
Job scope content
{% enddocs %}

{% docs stg_deel_public__eor_incorrect_quote_validation_reports__job_title %}
Job title content
{% enddocs %}

# EOR Quote Validation Logs

{% docs stg_deel_public__eor_quote_validation_logs__client_organization_id %}
Reference to organization of the client
{% enddocs %}

{% docs stg_deel_public__eor_quote_validation_logs__client_profile_id %}
Reference to client user who ran the validation
{% enddocs %}

{% docs stg_deel_public__eor_quote_validation_logs__eor_contract_id %}
Reference to EOR contract that is created after the validation
{% enddocs %}

{% docs stg_deel_public__eor_quote_validation_logs__eor_quote_validation_log_id %}
Unique key of the quote validation log.
{% enddocs %}

{% docs stg_deel_public__eor_quote_validation_logs__is_expired %}
Indicates if the log is expired, i.e. removed from Production data
{% enddocs %}

{% docs stg_deel_public__eor_quote_validation_logs__is_validation_passed %}
Determines wheter validation is passed or not
{% enddocs %}

{% docs stg_deel_public__eor_quote_validation_logs__job_scope %}
Job scope that is validated
{% enddocs %}

{% docs stg_deel_public__eor_quote_validation_logs__job_title %}
Job title that is validated
{% enddocs %}

{% docs stg_deel_public__eor_quote_validation_logs__client_legal_entity_name %}
Name of client legal entity
{% enddocs %}

{% docs stg_deel_public__eor_quote_validation_logs__client_organization_name %}
Name of client organization
{% enddocs %}

{% docs stg_deel_public__eor_quote_validation_logs__employee_name %}
Name of employee
{% enddocs %}

{% docs stg_deel_public__eor_quote_validation_logs__eor_name %}
Name of Employer of Record
{% enddocs %}

{% docs stg_deel_public__eor_quote_validation_logs__logs %}
Validation logs. JSON containing data, error messages, results, and other important info for each existing validation prompt.
{% enddocs %}

{% docs stg_deel_public__eor_quote_validation_logs__names %}	
Names for employee, EOR, Organization, and Legal Entity that are used for validation
{% enddocs %}

{% docs stg_deel_public__eor_quote_validation_logs__expires_at %}
When the data expires, i.e. is removed from Production data
{% enddocs %}

# I9 Sections 1
{% docs stg_deel_public__i9_sections_1__reviewer_id %}
Unique Identifier of the user who reviewed the document. Links to the user_id.
{% enddocs %}

