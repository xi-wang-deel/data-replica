{% docs deel_eor_experience_one_off_payments__one_off_payment_id %}
Unique id for each row
{% enddocs %}

{% docs deel_eor_experience_one_off_payments__invoice_id %}
Invoice id generated for one-off payment
{% enddocs %}

{% docs deel_eor_experience_one_off_payments__eor_contract_id %}
External key to deel "EORContracts"
{% enddocs %}

{% docs deel_eor_experience_one_off_payments__submitted_by_profile_id %}
External key to deel "profile", id of the user who submitted
{% enddocs %}

{% docs deel_eor_experience_one_off_payments__status %}
Status related to one off situation
{% enddocs %}

{% docs deel_eor_experience_one_off_payments__is_active %}
An active payment means it is the current to be paid. Can only have one active per contract.
{% enddocs %}

{% docs deel_eor_experience_one_off_payments__estimated_payday %}
Estimated date when it will be paid. Submitted_at + EOR.oneOffPaymentBuffer
{% enddocs %}

{% docs deel_eor_experience_one_off_payments__deel_reviewed_at %}
Date when it has been reviewed by Deel
{% enddocs %}

{% docs deel_eor_experience_one_off_payments__submitted_at %}
Date when it has been submitted
{% enddocs %}



-- TAX REDUCTION
{% docs stg_deel_eor_experience_tax_reduction__tax_reduction_id %}
Primary key for tax_reduction table
{% enddocs %}

{% docs stg_deel_eor_experience_tax_reduction__tax_reduction_rule_id %}
Foreign key to tax_reduction_rule table
{% enddocs %}

{% docs stg_deel_eor_experience_tax_reduction__eor_contract_id %}
External key to deel "EORContracts"
{% enddocs %}

{% docs stg_deel_eor_experience_tax_reduction__invoice_id %}
Foreign key to invoices table
{% enddocs %}

{% docs stg_deel_eor_experience_tax_reduction__application_status %}
Status of a tax reduction application
{% enddocs %}

{% docs stg_deel_eor_experience_tax_reduction__client_confirmed_data %}
Information if client confirmed the tax reduction.

Values:
-YES
-NO
-YES_WITH_SALARY_CAP
-YES_WITHOUT_SALARY_CAP
{% enddocs %}

{% docs stg_deel_eor_experience_tax_reduction__has_client_confirmed %}
Flag indicating whether client confirmed tax reduction.
{% enddocs %}

{% docs stg_deel_eor_experience_tax_reduction__has_employee_confirmed %}
Flag indicating whether employee confirmed tax reduction.
{% enddocs %}

{% docs stg_deel_eor_experience_tax_reduction__slack_sent_at %}
Timestamp when slack notification was sent
{% enddocs %}

{% docs stg_deel_eor_experience_tax_reduction__email_sent_at %}
Timestamp when email notification was sent
{% enddocs %}

{% docs stg_deel_eor_experience_tax_reduction__employee_confirmed_at %}
Timestamp when employee confirmed tax reduction
{% enddocs %}

{% docs stg_deel_eor_experience_tax_reduction__created_at %}
Timestamp when tax reduction record was created
{% enddocs %}

{% docs stg_deel_eor_experience_tax_reduction__deleted_at %}
Timestamp when record was deleted
{% enddocs %}

{% docs stg_deel_eor_experience_tax_reduction__application_status_updated_at %}
Timestamp when application status was updated
{% enddocs %}

{% docs stg_deel_eor_experience_tax_reduction__client_confirmed_at %}
Timestamp when client confirmed tax reduction
{% enddocs %}

{% docs stg_deel_eor_experience_tax_reduction__updated_at %}
Timestamp when tax reduction record was last updated
{% enddocs %}

{% docs stg_deel_eor_experience_tax_reduction__slack_in_progress_sent_at %}
Timestamp when slack in progress notification was sent
{% enddocs %}

{% docs stg_deel_eor_experience_tax_reduction__client_status %}
What is the client status on tax reduction
{% enddocs %}

{% docs stg_deel_eor_experience_tax_reduction__employee_status %}
What is the employee status on tax reduction
{% enddocs %}



{% docs deel_eor_experience_adjustment_categories__adjustment_category_id %}
Unique id for each row
{% enddocs %}

{% docs deel_eor_experience_adjustment_categories__organization_id %}
Related id for organization
{% enddocs %}

{% docs deel_eor_experience_adjustment_categories__adjustment_category_group_id %}
Related id to adjustment_category_group table
{% enddocs %}

{% docs deel_eor_experience_adjustment_categories__adjustment_category_name %}
Name of category
{% enddocs %}

{% docs deel_eor_experience_adjustment_categories__allow_recurring_submissions %}
Boolean for allowing recurring submissions for these type of records
{% enddocs %}

{% docs deel_eor_experience_adjustment_categories__is_attachment_required %}
Boolean for requiring attachments for these type of records
{% enddocs %}

{% docs deel_eor_experience_adjustment_categories__client_only %}
Boolean for whether this record type is only for clients
{% enddocs %}

{% docs deel_eor_experience_adjustment_categories__force_name_as_description %}
{% enddocs %}



{% docs deel_eor_experience_adjustment_category_groups__adjustment_category_group_id %}
Unique key for each row
{% enddocs %}

{% docs deel_eor_experience_adjustment_category_groups__adjustment_category_group_name %}
Name for each category group
{% enddocs %}



{% docs stg_deel_eor_experience__termination_flow_status_termination_flow_id %}
Id of the termination flow 
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flow_status_termination_status_id %}
Id of the status
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_termination_id %}
primary key Id of the termination
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_requester_id %}
Id of the requester
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_ex_assignee_id %}
Id of the EX assignee
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_desired_end_date %}
Expected end date from client input
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_end_date %}
Final end date set on termination processing
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_final_invoice_type %}
type If the final payment will be off cycle or on cycle
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_cancelled_at %}
When the termination was cancelled
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_cancelled_by %}
Who cancelled the termination
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_prm_status %}
PRM request statuses, which only take place when a PRM reviewed the termination request
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_machine_instance %}
XState machine instance for this termination
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_eor_contract_id %}
Reference to the eor_terminations id, should be dropped in the future after migration to V3 is done
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_old_termination_id %}
Id from the termination in the old schema
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_xstate_template_id %}
Reference to the template used for creating the machine instance
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_request_data %}
Data input from the request step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_ex_review_data %}
Data input from the EX review step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_csm_review_data %}
Data input from the CSM review step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_legal_review_data %}
Data input from the Legal Review step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_resignation_data %}
Data input from the Resignation step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_end_details_data %}
Data input from the End Details step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_offboarding_payments_data %}
Data input from the Offboarding payments step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_documents_data %}
Data input from the Documents step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_unenrollment_data %}
Data input from the Unenrollment step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_off_cycle_data %}
Data input from the Offcycle step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_fee_and_adjustments_data %}
Data input from the Fee and Adjustments step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_deposit_refund_data %}
Data input from the Deposit refund step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_resignation_template_id %}
Reference to the resignation template used
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_severance_state %}
Severance state
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_severance_amount %}
Either cash value or amount of severanceTimeUnit
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_pto_state %}
PTO state
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_pto_amount %}
Either cash value or amount of pto
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_legal_fee_state %}
Legal fee state
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_legal_fee_amount %}
Either cash value or TBD legal fee
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_type %}
Termination type
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_status %}
Current termination status
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_triggered_by %}
Enum to show if flow was triggered by client or employee, defaults to client
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_is_sensitive %}
True if the termination is set as sensitive
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_is_addressable %}
True if the eor termination is addressable. Defined by a combination of Reason and Additional Reasons.
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_request_step__time_off_used_in_days %}
Time off used in days total
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_ex_review_step__is_csm_input_required %}
True if CSM input is required
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_ex_review_step__is_legal_input_required %}
True if legal input is required
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_documents_step__is_employee_informed %}
True if employee has been informed about termination
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_request_step__time_off_used_in_days_by_year %}
Time of used in days split by year
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_csm_review_step__status %}
Status of CSM review step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_legal_review_step__status %}
Status of legal review step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_deposit_refund_step__status %}
Status of deposit refund step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_end_details_step__status %}
Status of end details step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_documents_step__status %}
Status of documents step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_legal_review_step__severance_type %}
Severance type from legal review step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_is_migrated %}
Is termination record migrated from previous termination flow? (T/F)
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_is_employee_staying_with_deel %}
User selected TRUE when asked if employee is staying with Deel. In the case that the user did not select any option,
we assume that this is FALSE. 
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_offboarding_payments_step__is_severance_confirmed %}
Is severance confirmed on offboarding payment step? (T/F)
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__client_documents_sent_offline %}
Whether client sent documents offline during the client sign-off step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__employee_documents_sent_offline %}
Whether employee sent documents offline during the employee sign-off step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_request_step__confirmed_at %}
Timestamp when step Request was confirmed (finished)
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_ex_review_step__confirmed_at %}
Timestamp when step EX review was confirmed (finished)
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_csm_review_step__confirmed_at %}
Timestamp when step CSM review was confirmed (finished)
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_legal_review_step__confirmed_at %}
Timestamp when step Legal review was confirmed (finished)
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_resignation_step__confirmed_at %}
Timestamp when step Resignation was confirmed (finished)
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_end_details_step__confirmed_at %}
Timestamp when step End details was confirmed (finished)
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_offboarding_payments_step__confirmed_at %}
Timestamp when step Offboarding payments was confirmed (finished)
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_documents_step__confirmed_at %}
Timestamp when step Documents was confirmed (finished)
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_employee_sign_off__confirmed_at %}
Timestamp when termination docs were signed by employee. Pertains to Employee Sign-off feature.  
In the intermediate layer, this column is coalesced with as a fallback when documents_step__confirmed_at is not available.
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_unenrollment_step__confirmed_at %}
Timestamp when step Unenrollment was confirmed (finished) 
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_off_cycle_step__confirmed_at %}
Timestamp when step Off cycle was confirmed (finished)
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_fee_and_adjustments_step__confirmed_at %}
Timestamp when step Fee and adjustments was confirmed (finished)
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_deposit_refund_step__confirmed_at %}
Timestamp when step Deposit refund was confirmed (finished)
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_request_step__reason %}
Reason why termination was requested
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_request_step__additional_reason %}
Additional reason why termination was requested
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_request_step__reason_detail %}
Detailed reason / open comment why termination was requested
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_request_step__severance_type %}
Severance type on request step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_request_step__severance_amount %}
Severance amount on request step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_is_deel_pto_confirmed %}
Boolean field to mark whether the client validated the PTO amount during the termination process
{% enddocs %}

{% docs stg_deel_eor_experience__termination_statuses_status_id %}
primary key Id of the status
{% enddocs %}

{% docs stg_deel_eor_experience__termination_statuses_name %}
name of the status
{% enddocs %}

{% docs stg_deel_eor_experience__termination_statuses_friendly_name %}
friendly name of the status
{% enddocs %}

{% docs stg_deel_eor_experience__termination_transition_logs_transition_log_id %}
primary key Id of the transition_log
{% enddocs %}

{% docs stg_deel_eor_experience__termination_transition_logs_previous_status_id %}
id of the previous status
{% enddocs %}

{% docs stg_deel_eor_experience__termination_transition_logs_next_status_id %}
id of the next status
{% enddocs %}

{% docs stg_deel_eor_experience__termination_transition_logs_termination_flow_id %}
id of the termination
{% enddocs %}

{% docs stg_deel_eor_experience__termination_transition_logs_profile_id %}
id of the profile
{% enddocs %}

{% docs stg_deel_eor_experience__termination_transition_logs_termination_transition_step %}
step of the termination
{% enddocs %}

{% docs deel_eor_experience__contract_redline_request__redline_request_id %}
Identifier of the redline request
{% enddocs %}

{% docs deel_eor_experience__contract_redline_request__status %}
Status of the request
{% enddocs %}

{% docs deel_eor_experience__contract_redline_request__current_step %}
Current step of the request
{% enddocs %}

{% docs deel_eor_experience__contract_redline_request__confirmed_completed %}
If client confirmed that completed filling the request
{% enddocs %}

{% docs deel_eor_experience__contract_redline_request__apply_to_all_eor_employees %}
If client chose "apply for all employees in this country" option
{% enddocs %}

{% docs deel_eor_experience__contract_redline_request__resolution_date %}
Date when the request was approved or rejected
{% enddocs %}

{% docs deel_eor_experience__contract_redline_request__cancellation_date %}
Date when request was cancelled
{% enddocs %}

{% docs deel_eor_experience__contract_redline_request_item__redline_request_item_id %}
Identifier of the redline request item
{% enddocs %}

{% docs deel_eor_experience__contract_redline_request_item__contract_redline_request_id %}
FK to redline_request_id in redline request
{% enddocs %}

{% docs deel_eor_experience__contract_redline_request_item__item_settings_id %}
FK to redline_request_item_settings_id in redline item settings
{% enddocs %}

{% docs deel_eor_experience__contract_redline_request_item__redline_request_reason_type %}
Type of redline request
{% enddocs %}

{% docs deel_eor_experience__contract_redline_request_item__custom_redline_request_reason_type %}
Type of custom request
{% enddocs %}

{% docs deel_eor_experience__contract_redline_request_item_settings__redline_request_item_settings_id %}
Identifier of the reqline request item setting
{% enddocs %}

{% docs deel_eor_experience__contract_redline_request_item__redline_request_type %}
Type of redline request
{% enddocs %}

{% docs deel_eor_experience__contract_redline_request_item_settings__is_advanced %}
Is advanced change request or not
{% enddocs %}

{% docs deel_eor_experience__contract_redline_request_item_settings__is_enabled %}
Is item enabled or not
{% enddocs %}

{% docs deel_eor_experience__fixed_adjustments__fixed_adjustment_id %}
Id of the fixed adjustment
{% enddocs %}

{% docs deel_eor_experience__fixed_adjustments__adjuster_profile_id %}
Profile id of the adjuster
{% enddocs %}

{% docs deel_eor_experience__fixed_adjustments__eor_sow_id %}
Id of the eor sow
{% enddocs %}

{% docs deel_eor_experience__fixed_adjustments__parent_fixed_adjustment_id %}
Reference to parent fixed adjustment which we have it before amendment
{% enddocs %}

{% docs deel_eor_experience__fixed_adjustments__status %}
Status of the fixed adjustment
{% enddocs %}

{% docs deel_eor_experience__fixed_adjustments__value %}
Value of the fixed adjustment
{% enddocs %}

{% docs deel_eor_experience__fixed_adjustments__description %}
Description of the fixed adjustment
{% enddocs %}

{% docs deel_eor_experience__fixed_adjustments__is_recurring %}
Determines that fixed adjustment is recurring or not
{% enddocs %}

{% docs deel_eor_experience__fixed_adjustments__is_amended %}
Boolean to track fixed adjustment is amended or not
{% enddocs %}


-- AMENDMENT DEPOSITS

{% docs deel_eor_experience__amendment_deposits__amendment_deposit_id %}
Primary key ID of the deposit
{% enddocs %}

{% docs deel_eor_experience__amendment_deposits__amount %}
Amount of additional deposit that needs to be changed
{% enddocs %}

{% docs deel_eor_experience__amendment_deposits__multiplier %}
Amount of additional deposit months that is used for amount calculation
{% enddocs %}

{% docs deel_eor_experience__amendment_deposits__original_deposit_amount %}
Amount of the original deposit that was invoiced
{% enddocs %}

{% docs deel_eor_experience__amendment_deposits__amendment_flow_id %}
Amendment flow created for the change request
{% enddocs %}


-- AMENDMENT DOCUMENTS

{% docs deel_eor_experience__amendment_documents__amendment_document_id %}
Primary key ID of the document
{% enddocs %}

{% docs deel_eor_experience__amendment_documents__amendment_flow_id %}
Amendment flow created for the change request
{% enddocs %}

{% docs deel_eor_experience__amendment_documents__is_pre_confirmed %}
Specifies if the document is confirmed by client/employee
{% enddocs %}

{% docs deel_eor_experience__amendment_documents__signature %}
Client or employee signature depending on document type
{% enddocs %}

{% docs deel_eor_experience__amendment_documents__signed_at %}
Timestamp of client or employee signature depending on document type
{% enddocs %}

{% docs deel_eor_experience__amendment_documents__eor_signature %}
EOR countersignature of the document
{% enddocs %}

{% docs deel_eor_experience__amendment_documents__html_s3_file_id %}
S3 file id containing the html content
{% enddocs %}

{% docs deel_eor_experience__amendment_documents__eor_signed_at %}
Timestamp of EOR countersignature
{% enddocs %}

{% docs deel_eor_experience__amendment_documents__document_type %}
Type of document
{% enddocs %}

{% docs deel_eor_experience__amendment_documents__signed_by %}
Client ID who signed the request 
{% enddocs %}

{% docs deel_eor_experience__amendment_documents__document_number %}
Amendment document sequential number
{% enddocs %}


-- AMENDMENT FLOW ITEMS

{% docs deel_eor_experience__amendment_flow_items__amendment_item_id %}
Primary key ID of the item
{% enddocs %}

{% docs deel_eor_experience__amendment_flow_items__item %}
Amendment item (salary, jobTitle etc)
{% enddocs %}

{% docs deel_eor_experience__amendment_flow_items__previous_value %}
Previous value of amendment item
{% enddocs %}

{% docs deel_eor_experience__amendment_flow_items__new_value %}
New value of amendment item
{% enddocs %}

{% docs deel_eor_experience__amendment_flow_items__is_admin_update %}
Is item updated by admin
{% enddocs %}

{% docs deel_eor_experience__amendment_flow_items__amendment_flow_id %}
Amendment flow for which the item pertains to
{% enddocs %}

{% docs deel_eor_experience__amendment_flow_items__amendment_type %}
Amendment type. 

Values:
-LEGAL - Default
-OPS - Amendments that need to be manually prepared but do not need legal input
-INSTANT - Amendments that can be processed without employee signature
-CUSTOM - Amendments with custom document changes
-DISABLED - Amendments that are forbidden by amendment settings
{% enddocs %}


-- AMENDMENT FLOWS

{% docs deel_eor_experience__amendment_flows__amendment_id %}
Primary key Id of the amendment
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__x_state_template_id %}
Reference to the template used for creating the machine instance
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__eor_contract_id %}
Reference to the EOR Contract Id
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__eor_sow_id %}
Reference to EOR SOW ID. The EOR SOW model is still the source of truth for active amendments (up to date contract data)
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__machine_instance %}
XState machine instance for this amendment
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__effective_date %}
Amendment effective date - date when amendment will be effective at
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__seniority_id %}
Reference to Seniority ID - employee job seniority
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__job_title %}
Job title
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__scope %}
Job scope
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__holidays %}
Number of holidays that employee can use
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__probation_period %}
Number of probation period days - null means that probation period disabled
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__salary %}
Employee salary
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__employee_nationality %}
Employee nationality
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__start_date %}
Employee start date
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__end_date %}
Employee end date
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__work_hours_per_week %}
Amount of weekly work hours
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__sick_leave_days %}
Amount of sick leaves allowed
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__created_at %}
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__updated_at %}
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__time_off_type %}
Type of time off allowed
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__probation_period_type_for_definite %}
Type of probation period for definite contracts
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__employment_type %}
Employment type (part vs full time)
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__amendment_type %}
Amendment type. 

Values:
-LEGAL - Default
-OPS - Amendments that need to be manually prepared but do not need legal input
-INSTANT - Amendments that can be processed without employee signature
-CUSTOM - Amendments with custom document changes
-DISABLED - Amendments that are forbidden by amendment settings
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__document_type %}
Type of document
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__payroll_event_id %}
Payroll event ID referencing employment payroll events where this amendment was picked up by payroll generator
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__legal_context %}
Additional details needed for legal input
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__requested_by %}
Client ID who requested the changes
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__is_hrx_action_needed %}
Declares if ticket went through the legal flow and HRX action is needed for it to proceed
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__void_deadline %}
Date when EOR amendment will become void if not signed
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__void_deadline_type %}
Depending on when the amendment will become void - for frontend messaging purposes
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__rejection_reason %}
Reason submitted for rejection of the amendment.
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__rejection_context %}
Additional details containing rejection reason, etc.
{% enddocs %}

{% docs deel_eor_experience__amendment_flows__active_eor_sow_id %}
Key to EOR SOW model - row which was active at the moment when amendment is created
{% enddocs %}


-- AMENDMENT FLOW STATUSES

{% docs deel_eor_experience__amendment_flow_statuses__amendment_flow_status_id %}
Primary key Id of the link between amendment flow and status 
{% enddocs %}

{% docs deel_eor_experience__amendment_flow_statuses__amendment_flow_id %}
Amendment flow ID to be linked to a status
{% enddocs %}

{% docs deel_eor_experience__amendment_flow_statuses__amendment_status_id %}
Amendment status ID to be linked to a flow
{% enddocs %}


-- AMENDMENT SETTINGS

{% docs deel_eor_experience__amendment_settings__amendment_settings_id %}
Primary key Id of the setting
{% enddocs %}

{% docs deel_eor_experience__amendment_settings__country %}
Country where amendment settings are applied
{% enddocs %}

{% docs deel_eor_experience__amendment_settings__countersign_enabled %}
Is countersign enabled amendment setting
{% enddocs %}

{% docs deel_eor_experience__amendment_settings__probation_removal_allowed %}
Specifies if probation period can be removed from probation period or not
{% enddocs %}

{% docs deel_eor_experience__amendment_settings__backdating_allowed %}
Specifies if amendment backdating (effective date in the past) is allowed or not
{% enddocs %}

{% docs deel_eor_experience__amendment_settings__created_at %}
Timestamp when the setting was created.
{% enddocs %}

{% docs deel_eor_experience__amendment_settings__updated_at %}
Timestamp when the setting was last updated.
{% enddocs %}


-- AMENDMENT SETTINGS ITEMS

{% docs deel_eor_experience__amendment_settings_items__amendment_settings_item_id %}
Primary key Id of the settings item
{% enddocs %}

{% docs deel_eor_experience__amendment_settings_items__amendment_settings_id %}
Foreign key to amendment settings for one-to-many relationships
{% enddocs %}

{% docs deel_eor_experience__amendment_settings_items__item %}
Amendment setting item (salary, variable compensations, etc.) that this setting will be applied to
{% enddocs %}

{% docs deel_eor_experience__amendment_settings_items__setting_type %}
Amendment setting item type

Values:
-LEGAL - triggering a legal flow for the amendment
-INSTANT - allowing instant amendments, or no automatic sendout for specific amendment items.

{% enddocs %}


-- AMENDMENT STATUSES

{% docs deel_eor_experience__amendment_statuses__status_id %}
Primary key Id of the amendment status
{% enddocs %}

{% docs deel_eor_experience__amendment_statuses__name %}
Amendment status used to show on filters
{% enddocs %}

{% docs deel_eor_experience__amendment_statuses__friendly_name %}
Human-readable version of amendment status used to show on filter
{% enddocs %}

{% docs deel_eor_experience__amendment_statuses__client_status %}
Client amendment status used to show on filter
{% enddocs %}

{% docs deel_eor_experience__amendment_statuses__parent_id %}
References parent amendment status
{% enddocs %}

{% docs deel_eor_experience__amendment_statuses__show_admin_filter %}
Represents if the state can be used on admin for filtering or not
{% enddocs %}

{% docs deel_eor_experience__amendment_statuses__is_actionable_queue %}
Represents if the state should be shown in actionable queue of filtering
{% enddocs %}

{% docs deel_eor_experience__amendment_statuses__admin_index %}
Index/order used for showing for admin filtering
{% enddocs %}


-- AMENDMENT TRANSITION LOGS

{% docs deel_eor_experience__amendment_transition_logs__transition_log_id %}
Primary key Id of the transition log
{% enddocs %}

{% docs deel_eor_experience__amendment_transition_logs__amendment_flow_id %}
Amendment flow id
{% enddocs %}

{% docs deel_eor_experience__amendment_transition_logs__previous_status_id %}
Previous amendment status id
{% enddocs %}

{% docs deel_eor_experience__amendment_transition_logs__next_status_id %}
Next amendment status id
{% enddocs %}

{% docs deel_eor_experience__amendment_transition_logs__transition %}
Amendment flow transition that was executed
{% enddocs %}

-- CUSTOM AMENDMENT ITEMS

{% docs stg_deel_eor_experience__custom_amendment_items__custom_amendment_item_id %}
Primary Key
{% enddocs %}

{% docs stg_deel_eor_experience__custom_amendment_items__amendment_flow_id %}
Amendment Flow ID to join to Amendment Flows
{% enddocs %}

{% docs stg_deel_eor_experience__custom_amendment_items__eor_contract_id %}
EOR Contract ID
{% enddocs %}

{% docs stg_deel_eor_experience__custom_amendment_items__eor_sow_id %}
EOR SOW ID to join to EOR SOW table
{% enddocs %}

{% docs stg_deel_eor_experience__custom_amendment_items__legal_ticket_id %}
Internal Ticket identifier
{% enddocs %}

{% docs stg_deel_eor_experience__custom_amendment_items__context %}
If type = FIELD, shows the field that is getting changed. Otherwise, specifies change
{% enddocs %}

{% docs stg_deel_eor_experience__custom_amendment_items__description %}
Further specifies custom amendment request
{% enddocs %}

{% docs stg_deel_eor_experience__custom_amendment_items__rejection_reason %}
Rejection reason in case the amendment was rejected
{% enddocs %}

{% docs stg_deel_eor_experience__custom_amendment_items__status %}
Status for the Amendment Item
{% enddocs %}

{% docs stg_deel_eor_experience__custom_amendment_items__type %}
FIELD if one of the default fields is chosen; OTHER otherwise
{% enddocs %}


-- CONTRACT CHANGE REQUESTS

{% docs deel_eor_experience_contract_change_requests__contract_change_request_id %}
Primary key
{% enddocs %}

{% docs deel_eor_experience__contract_change_requests__amendment_flow_id %}
Amendment flow created for the change request
{% enddocs %}

{% docs deel_eor_experience__contract_change_requests__eor_contract_id %}
EOR Contract ID
{% enddocs %}

{% docs deel_eor_experience__contract_change_requests__redline_request_id %}
Contract redline request created for the change request
{% enddocs %}

{% docs deel_eor_experience__contract_change_requests__confirmed_by_client_profile_id %}
Profile id of client who confirmed change request
{% enddocs %}

{% docs deel_eor_experience__contract_change_requests__created_by_client_profile_id %}
Profile id of client who requested change request
{% enddocs %}

{% docs deel_eor_experience__contract_change_requests__client_confirm_signature %}
Client name confirming/signing change request
{% enddocs %}

{% docs deel_eor_experience__contract_change_requests__change_reasons %}
It does temp storage of change reasons, change reason tracking works based on the transaction id which activates them, 
so we have to do temp storage of the change reasons until amendment activation
{% enddocs %}

{% docs deel_eor_experience__contract_change_requests__note_to_employee %}
Note that is visible to both worker and client about the amendment
{% enddocs %}

-- TEMPLATES

{% docs stg_deel_eor_experience__templates__google_drive_file_id %}
GDrive ID of the template file
{% enddocs %}

{% docs stg_deel_eor_experience__templates__legal_owner_profile_id %}
Legal owner profile id
{% enddocs %}

{% docs stg_deel_eor_experience__templates__organization_id %}
Organization ID that template belongs to
{% enddocs %}

{% docs stg_deel_eor_experience__templates__origin_template_id %}
ID of origin template
{% enddocs %}

{% docs stg_deel_eor_experience__templates__review_jira_ticket_id %}
JIRA Ticket ID
{% enddocs %}

{% docs stg_deel_eor_experience__templates__secondary_language_locale_id %}
Secondary language locale id. Links to language_locales table
{% enddocs %}

{% docs stg_deel_eor_experience__templates__template_id %}
Template ID
{% enddocs %}

{% docs stg_deel_eor_experience__templates__type_id %}
Type ID
{% enddocs %}

{% docs stg_deel_eor_experience__templates__contract_type %}
Contract type that the template applies to
{% enddocs %}

{% docs stg_deel_eor_experience__templates__country_code %}
Country code
{% enddocs %}

{% docs stg_deel_eor_experience__templates__name %}
Name of template
{% enddocs %}

{% docs stg_deel_eor_experience__templates__prefix %}
Prefix of template name
{% enddocs %}

{% docs stg_deel_eor_experience__templates__region_code %}
Region Code
{% enddocs %}

{% docs stg_deel_eor_experience__templates__status %}
Status of template
{% enddocs %}

{% docs stg_deel_eor_experience__templates__suffix %}
Suffix of template name
{% enddocs %}

-- TEMPLATE TYPES

{% docs stg_deel_eor_experience__template_types__base_file_google_drive_id %}
GDrive ID of master stub of templates of this type
{% enddocs %}

{% docs stg_deel_eor_experience__template_types__template_type_id %}
Template Type ID; Primary Key
{% enddocs %}

{% docs stg_deel_eor_experience__template_types__code %}
Template type code
{% enddocs %}

{% docs stg_deel_eor_experience__template_types__description %}
Template type description
{% enddocs %}

{% docs stg_deel_eor_experience__template_types__name %}
Template type name
{% enddocs %}

{% docs stg_deel_eor_experience__template_types__review_jira_project_key %}
Jira project key for review, if null, no Jira ticket needs to be created on review
{% enddocs %}

-- EOR Employee Agreement Template Details

{% docs stg_deel_eor_experience__eor_employee_agreement_template_details__deel_entity_id %}
Deel EOR entity id
{% enddocs %}

{% docs stg_deel_eor_experience__eor_employee_agreement_template_details__template_id %}
ID of main template record
{% enddocs %}

{% docs stg_deel_eor_experience__eor_employee_agreement_template_details__is_auto_send_out_enabled %}
Enable auto send-out for this EA template
{% enddocs %}

# stg_deel_eor_experience__template_instances

{% docs stg_deel_eor_experience__template_instances__google_drive_file_id %}
GDrive ID of the template instance file
{% enddocs %}

{% docs stg_deel_eor_experience__template_instances__secondary_language_locale_id %}
Secondary language locale id of the template instance
{% enddocs %}

{% docs stg_deel_eor_experience__template_instances__template_id %}
Template id from which this instance was created
{% enddocs %}

{% docs stg_deel_eor_experience__template_instances__template_instance_id %}
Unique identifier of template instance
{% enddocs %}

{% docs stg_deel_eor_experience__template_instances__country_code %}
Country code of the template instance
{% enddocs %}

{% docs stg_deel_eor_experience__template_instances__exported_s3_key %}
Exported S3 file key
{% enddocs %}

{% docs stg_deel_eor_experience__template_instances__name %}
Name of the template instance
{% enddocs %}

{% docs stg_deel_eor_experience__template_instances__region_code %}
Region code of the template instance
{% enddocs %}