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

{% docs stg_deel_eor_experience__termination_flows_offboarding_payments_step__is_severance_confirmed %}
Is severance confirmed on offboarding payment step? (T/F)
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