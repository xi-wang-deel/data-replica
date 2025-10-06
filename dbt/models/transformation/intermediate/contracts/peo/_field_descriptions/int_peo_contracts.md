# int_peo_contracts

{% docs int_peo_contracts__additional_details_status %}
Status of an onboarding step - additional details submission
{% enddocs %}

{% docs int_peo_contracts__admin_contract_status %}
Status of a contract on Deel Admin
{% enddocs %}

{% docs int_peo_contracts__prism_contract_admin_status %}
The status of the contract-related integration on Prism as displayed in Deel Admin.
{% enddocs %}

{% docs int_peo_contracts__bank_details_status %}
Status of an onboarding step - bank details submission
{% enddocs %}

{% docs int_peo_contracts__mandatory_compliance_documents_submitted_vs_required %}
Number of mandatory compliance docs provided vs mandatory docs required
{% enddocs %}

{% docs int_peo_contracts__mandatory_compliance_documents_submitted_vs_required_within_30_days %}
Number of mandatory compliance docs provided vs mandatory docs required within 30 days after start date
{% enddocs %}

{% docs int_peo_contracts__mandatory_compliance_documents_submitted_vs_required_before_start %}
Number of mandatory compliance docs provided vs mandatory docs required before start
{% enddocs %}

{% docs int_peo_contracts__required_compliance_documents_titles %}
List of titles of all required mandatory compliance documents
{% enddocs %}

{% docs int_peo_contracts__submitted_compliance_documents_titles %}
List of titles of all submitted mandatory compliance documents
{% enddocs %}

{% docs int_peo_contracts__missing_compliance_documents_titles %}
List of titles of all missing mandatory compliance documents
{% enddocs %}

{% docs int_peo_contracts__missing_compliance_documents_titles_required_before_start %}
List of titles of missing mandatory compliance documents, required before start date
{% enddocs %}



{% docs int_peo_contracts__country %}
Country of an employee
{% enddocs %}

{% docs int_peo_contracts__employee_email %}
Email of an employee from profile table.
{% enddocs %}

{% docs int_peo_contracts__has_additional_details_submitted %}
Flag (T/F) if onboarding step (additional details submitted) is completed. Data comes from employee_onboarding_steps table.
{% enddocs %}

{% docs int_peo_contracts__has_arbitration_agreement_completed %}
Flag (T/F) if one of PEO documents - arbitration agreement is completed. Data comes from table peo_agreements
{% enddocs %}

{% docs int_peo_contracts__has_bank_details_submitted %}
Flag (T/F) if onboarding step (bank details submitted) is completed. Data comes from employee_onboarding_steps table.
{% enddocs %}

{% docs int_peo_contracts__has_all_mandatory_compliance_documents_submitted %}
Flag (T/F) if all mandatory compliance documents were provided. Data comes from tables contract_requirements and peo_file_submissions.
{% enddocs %}

{% docs int_peo_contracts__has_all_mandatory_compliance_documents_required_within_30_days %}
Flag (T/F) if all mandatory compliance documents required within 30 days were provided. Data comes from tables contract_requirements and peo_file_submissions.
{% enddocs %}

{% docs int_peo_contracts__has_all_mandatory_compliance_documents_required_before_start %}
Flag (T/F) if all mandatory compliance documents required before start were provided. Data comes from tables contract_requirements and peo_file_submissions.
{% enddocs %}

{% docs int_peo_contracts__has_employee_communication_consent_completed %}
Flag (T/F) if one of PEO documents - communication consent is completed. Data comes from table peo_agreements
{% enddocs %}

{% docs int_peo_contracts__has_i9_section1_submitted %}
Flag (T/F) if i9 section 1 is submitted.
{% enddocs %}

{% docs int_peo_contracts__has_i9_section2_representative_elected %}
Flag (T/F) if a representative was elected for i9 section 2
{% enddocs %}

{% docs int_peo_contracts__has_i9_section2_submitted_by_representative %}
Flag (T/F) if i9 section 2 is submitted and reviewed by representative
{% enddocs %}

{% docs int_peo_contracts__has_w4_submitted %}
Flag (T/F) if W-4 compliance document was provided. Data comes from tables contract_requirements and peo_file_submissions.
{% enddocs %}

{% docs int_peo_contracts__has_wse_notice_of_peo_relationship %}
Flag (T/F) if WSE notice was submitted.
{% enddocs %}

{% docs int_peo_contracts__is_employee_invited_to_deel %}
Was invitation email sent to employee (template: PEO_EMPLOYEE_SIGNUP_INVITATION)
{% enddocs %}

{% docs int_peo_contracts__is_employee_profile_created %}
Employee profile exists in profiles public table
{% enddocs %}

{% docs int_peo_contracts__is_prism_client_profile_created %}
Prism client profile ID is populated
{% enddocs %}

{% docs int_peo_contracts__is_prism_employee_profile_created %}
Prism employee profile ID is populated
{% enddocs %}

{% docs int_peo_contracts__state %}
State/province of an employee
{% enddocs %}

{% docs int_peo_contracts__legal_company_name_clean %}
Clean and standardised company name from organizations table
{% enddocs %}

{% docs int_peo_contracts__job_title %}
Job title of an employee
{% enddocs %}

{% docs int_peo_contracts__timestamp_all_mandatory_compliance_documents_submitted %}
Timestamp when all mandatory compliance documents were submitted.
{% enddocs %}

{% docs int_peo_contracts__is_org_first_peo_contract_created %}
Flag indicating whether the contract was the first PEO contract (or part of the first batch of PEO contracts) created by the organization
{% enddocs %}

{% docs int_peo_contracts__org_first_peo_contract_created_at %}
Timestamp when the organization's first PEO contracted was created
{% enddocs %}

# int_prism_resource_requests

{% docs int_prism_resource_requests__contract_id %}
Array containing contract ID's that applied for the resource
{% enddocs %}

# int_peo_user_events_pivoted

{% docs int_peo_user_events_pivoted__unique_key %}
Unique key for pivoted PEO user events, consisting of contract_id + resource_id.
{% enddocs %}

{% docs int_peo_user_events_pivoted__position_approved_timestamp %}
Timestamp when position was approved
{% enddocs %}

{% docs int_peo_user_events_pivoted__position_requested_timestamp %}
Timestamp when position was requested
{% enddocs %}

{% docs int_peo_user_events_pivoted__work_location_approved_timestamp %}
Timestamp when work location was approved
{% enddocs %}

{% docs int_peo_user_events_pivoted__work_location_requested_timestamp %}
Timestamp when work location was requested
{% enddocs %}

{% docs int_peo_user_events_pivoted__ru_started_timestamp %}
Timestamp when RU (Risk Underwriting Questionnaire) was started
{% enddocs %}

{% docs int_peo_user_events_pivoted__ru_submitted_timestamp %}
Timestamp when RU (Risk Underwriting Questionnaire) was submitted
{% enddocs %}

{% docs int_peo_user_events_pivoted__ghq_started_timestamp %}
Timestamp when GHQ (Group Health Questionnaire) was started
{% enddocs %}

{% docs int_peo_user_events_pivoted__ghq_submitted_timestamp %}
Timestamp when GHQ (Group Health Questionnaire) was submitted
{% enddocs %}

{% docs int_peo_user_events_pivoted__services_selected_timestamp %}
Timestamp when services were selected
{% enddocs %}

{% docs int_peo_user_events_pivoted__entity_created_timestamp %}
Timestamp when entity was created
{% enddocs %}

{% docs int_peo_contracts__status_onboarding_at %}
Snapshot timestamp when contract status was first recorded as "onboarding".
May not be the exact timestamp when status entered this state.
{% enddocs %}

{% docs int_peo_contracts__status_in_progress_at %}
Snapshot timestamp when contract status was first recorded as "in_progress".
May not be the exact timestamp when status entered this state.
{% enddocs %}

{% docs int_peo_contracts__status_waiting_for_employee_sign_at %}
Snapshot timestamp when contract status was first recorded as "waiting_for_employee_sign".
May not be the exact timestamp when status entered this state.
{% enddocs %}

{% docs int_peo_contracts__status_onboarded_at %}
Snapshot timestamp when contract status was first recorded as "onboarded".
May not be the exact timestamp when status entered this state.
{% enddocs %}

{% docs int_peo_contracts__status_under_review_at %}
Snapshot timestamp when contract status was first recorded as "under_review".
May not be the exact timestamp when status entered this state.
{% enddocs %}

{% docs int_peo_contracts__status_user_cancelled_at %}
Snapshot timestamp when contract status was first recorded as "user_cancelled".
May not be the exact timestamp when status entered this state.
{% enddocs %}

{% docs int_peo_contracts__status_waiting_for_contractor_sign_at %}
Snapshot timestamp when contract status was first recorded as "waiting_for_contractor_sign".
May not be the exact timestamp when status entered this state.
{% enddocs %}

{% docs int_peo_contracts__status_completed_at %}
Snapshot timestamp when contract status was first recorded as "completed_at".
May not be the exact timestamp when status entered this state.
{% enddocs %}

{% docs int_peo_contracts__client_legal_entity_created_at %}
Creation timestamp of the PEO client's legal entity
{% enddocs %}

{% docs int_peo_contracts__client_salesforce_opportunity_close_date %}
Date when the salesforce opportunity corresponding to the PEO client was closed
{% enddocs %}

{% docs int_peo_contracts__prism_contract_status_started_at %}
Timestamp when the PEO contract status was turned to 'STARTED' on Prism
{% enddocs %}

{% docs int_peo_contracts__peo_csa_signed_at %}
Timestamp when the client associated with the contract signed the PEO Client Service Agreement
{% enddocs %}

{% docs int_peo_contracts__step_bank_details_completed_at %}
Timestamp when Bank Details onboarding step was completed
{% enddocs %}

{% docs int_peo_contracts__step_additional_details_completed_at %}
Timestamp when Additional Details onboarding step was completed
{% enddocs %}

{% docs int_peo_contracts__step_compliance_documents_completed_at %}
Timestamp when Compliance Documents onboarding step was completed
{% enddocs %}

{% docs int_peo_contracts__invitation_email_sent_at %}
Timestamp when the invitation email was sent to the PEO worker.
{% enddocs %}

{% docs int_peo_contracts__compensation_effective_date %}
The first date on which the employment contract takes effect
{% enddocs %}

{% docs int_peo_contracts__days_missed_past_72_sla %}
Number of days (excluding weekends) past the 72-hour SLA from the contract's creation date
{% enddocs %}

{% docs int_peo_contracts__qle_compliance_doc_status %}
Status of QLE Compliance Doc Submission
{% enddocs %}

{% docs int_peo_contracts__qle_compliance_doc_submitted_at %}
Time of QLE Compliance Doc Submission
{% enddocs %}

{% docs int_peo_contracts__is_qle_compliance_doc_submitted %}
Boolean indicating if QLE Compliance Doc has been submitted for the contract
{% enddocs %}

{% docs int_peo_contracts__i9_representative_name %}
Full name of I9 section 2 representative name
{% enddocs %}

{% docs int_peo_contracts__employee_profile_created_at %}
When the Employee Profile was creaeted
{% enddocs %}

{% docs int_peo_contracts__job_scope_type %}
Indicates whether the job scope was made via a Custom Template, a Deel Template, or no template.
{% enddocs %}

{% docs int_peo_contracts__citizen_status_text %}
Human-readable text indicating citizen_status
{% enddocs %}

{% docs int_peo_contracts__i9_document_1_document_name %}
Document name of 1st document submitted for I9 Section 2
{% enddocs %}

{% docs int_peo_contracts__i9_document_1_document_number %}
Document number of 1st document submitted for I9 Section 2
{% enddocs %}

{% docs int_peo_contracts__i9_document_1_issuing_authority %}
Issuing authority of 1st document submitted for I9 Section 2
{% enddocs %}

{% docs int_peo_contracts__i9_document_1_expiration_date %}
Expiration date of 1st document submitted for I9 Section 2
{% enddocs %}

{% docs int_peo_contracts__i9_document_1_document_type_code %}
Document code of 1st document submitted for I9 Section 2
{% enddocs %}

{% docs int_peo_contracts__i9_document_1_document_category %}
Document category (e.g. List A, List B, List C) of 1st document submitted for I9 Section 2
{% enddocs %}

{% docs int_peo_contracts__i9_document_2_document_name %}
Document name of 2nd document submitted for I9 Section 2
{% enddocs %}

{% docs int_peo_contracts__i9_document_2_document_number %}
Document number of 2nd document submitted for I9 Section 2
{% enddocs %}

{% docs int_peo_contracts__i9_document_2_issuing_authority %}
Issuing authority of 2nd document submitted for I9 Section 2
{% enddocs %}

{% docs int_peo_contracts__i9_document_2_expiration_date %}
Expiration date of 2nd document submitted for I9 Section 2
{% enddocs %}

{% docs int_peo_contracts__i9_document_2_document_type_code %}
Document code of 2nd document submitted for I9 Section 2
{% enddocs %}

{% docs int_peo_contracts__i9_document_2_document_category %}
Document category (e.g. List A, List B, List C) of 2nd document submitted for I9 Section 2
{% enddocs %}

{% docs int_peo_contracts__i9_document_3_document_name %}
Document name of 3rd document submitted for I9 Section 2
{% enddocs %}

{% docs int_peo_contracts__i9_document_3_document_number %}
Document number of 3rd document submitted for I9 Section 2
{% enddocs %}

{% docs int_peo_contracts__i9_document_3_issuing_authority %}
Issuing authority of 3rd document submitted for I9 Section 2
{% enddocs %}

{% docs int_peo_contracts__i9_document_3_expiration_date %}
Expiration date of 3rd document submitted for I9 Section 2
{% enddocs %}

{% docs int_peo_contracts__i9_document_3_document_type_code %}
Document code of 3rd document submitted for I9 Section 2
{% enddocs %}

{% docs int_peo_contracts__i9_document_3_document_category %}
Document category (e.g. List A, List B, List C) of 3rd document submitted for I9 Section 2
{% enddocs %}

{% docs int_peo_contracts__peo_job_title %}
Alternative PEO-scoped Job Title
{% enddocs %}

{% docs int_peo_contracts__scope %}
PEO Job Scope
{% enddocs %}

{% docs int_peo_contracts__peo_hrx_manager_user_id %}
User ID of PEO HRX Manager. Scoped by Legal Entity
{% enddocs %}

{% docs int_peo_contracts__peo_hrx_manager_full_name %}
Full Name of PEO HRX Manager. Scoped by Legal Entity
{% enddocs %}

{% docs int_peo_contracts__peo_hrx_manager_email %}
Email Address of PEO HRX Manager. Scoped by Legal Entity
{% enddocs %}

{% docs int_peo_contracts__peo_company_name %}
Company name associated with the PEO client for this contract (prefers PEO client name; falls back to the base contract company name when unavailable).
{% enddocs %}

{% docs int_peo_contracts__peo_first_payment_at %}
Timestamp of the first payroll issued for the contract in the PEO context (coalesced from payroll events where applicable).
{% enddocs %}

{% docs int_peo_contracts__compensation_scale_y_or_h %}
Normalized compensation scale flag derived for PEO reporting:
- **'Y'** = annual salary
- **'H'** = hourly rate
{% enddocs %}

{% docs int_peo_contracts__has_immigration_revenue %}
TBD
{% enddocs %}