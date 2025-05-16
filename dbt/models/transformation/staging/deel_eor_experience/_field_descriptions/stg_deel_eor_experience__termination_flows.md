# stg_deel_eor_experience__termination_flows

{% docs stg_deel_eor_experience__termination_flows__created_at %}
When the termination was created
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__request_step__time_off_used_in_days %}
Time off used in days total
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__request_step__severance_amount %}
Severance amount on request step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__is_sensitive %}
True if the termination is set as sensitive
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__is_addressable %}
True if the eor termination is addressable. Defined by a combination of Reason and Additional Reasons.
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__ex_review_step__is_csm_input_required %}
True if CSM input is required
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__ex_review_step__is_legal_input_required %}
True if legal input is required
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__documents_step__is_employee_informed %}
True if employee has been informed about termination
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__offboarding_payments_step__is_severance_confirmed %}
Is severance confirmed on offboarding payment step? (T/F)
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__end_date %}
Final end date set on termination processing
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__cancelled_at %}
When the termination was cancelled
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__updated_at %}
Timestamp when termination flow was last updated
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__ex_review_step__confirmed_at %}
Timestamp when step EX review was confirmed (finished)
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__csm_review_step__confirmed_at %}
Timestamp when step CSM review was confirmed (finished)
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__legal_review_step__confirmed_at %}
Timestamp when step Legal review was confirmed (finished)
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__resignation_step__confirmed_at %}
Timestamp when step Resignation was confirmed (finished)
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__end_details_step__confirmed_at %}
Timestamp when step End details was confirmed (finished)
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__offboarding_payments_step__confirmed_at %}
Timestamp when step Offboarding payments was confirmed (finished)
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__documents_step__confirmed_at %}
Timestamp when step Documents was confirmed (finished)
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__unenrollment_step__confirmed_at %}
Timestamp when step Unenrollment was confirmed (finished)
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__off_cycle_step__confirmed_at %}
Timestamp when step Off cycle was confirmed (finished)
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__fee_and_adjustments_step__confirmed_at %}
Timestamp when step Fee and adjustments was confirmed (finished)
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__deposit_refund_step__confirmed_at %}
Timestamp when step Deposit refund was confirmed (finished)
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__request_step__time_off_used_in_days_by_year %}
Time of used in days split by year
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__legal_fee_amount %}
Either cash value or TBD legal fee
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__pto_amount %}
Either cash value or amount of pto
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__is_employee_staying_with_deel %}
User selected TRUE when asked if employee is staying with Deel. In the case that the user did not select any option,
we assume that this is FALSE. 
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__request_step__severance_type %}
Severance type on request step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__termination_id %}
primary key Id of the termination
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__requester_id %}
Id of the requester
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__severance_amount %}
Either cash value or amount of severanceTimeUnit
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__old_termination_id %}
Id from the termination in the old schema
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__xstate_template_id %}
Reference to the template used for creating the machine instance
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__resignation_template_id %}
Reference to the resignation template used
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__prm_status %}
PRM request statuses, which only take place when a PRM reviewed the termination request
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__severance_state %}
Severance state
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__final_invoice_type %}
type If the final payment will be off cycle or on cycle
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__pto_state %}
PTO state
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__legal_fee_state %}
Termination legal fee state (AMOUNT, NO_NEED, or TBD)
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__triggered_by %}
Enum to show if flow was triggered by client or employee, defaults to client
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__ex_assignee_id %}
Id of the EX assignee
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__type %}
Termination type
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__cancelled_by %}
Who cancelled the termination
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__request_step__reason_detail %}
Detailed reason / open comment why termination was requested
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__request_step__reason %}
Reason why termination was requested
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__legal_review_step__severance_type %}
Severance type from legal review step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__documents_step__status %}
Status of documents step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__request_step__additional_reason %}
Additional reason why termination was requested
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__deposit_refund_step__status %}
Status of deposit refund step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__legal_review_step__status %}
Status of legal review step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__csm_review_step__status %}
Status of CSM review step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__status %}
Current termination status
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__end_details_step__status %}
Status of end details step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__unenrollment_data %}
Data input from the Unenrollment step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__employee_sign_off__confirmed_at %}
Timestamp when termination docs were signed by employee. Pertains to Employee Sign-off feature.  
In the intermediate layer, this column is coalesced with as a fallback when documents_step__confirmed_at is not available.
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__request_step__confirmed_at %}
Timestamp when step Request was confirmed (finished)
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__employee_documents_sent_offline %}
Whether employee sent documents offline during the employee sign-off step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__client_documents_sent_offline %}
Whether client sent documents offline during the client sign-off step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__is_migrated %}
Is termination record migrated from previous termination flow? (T/F)
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__deposit_refund_data %}
Data input from the Deposit refund step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__fee_and_adjustments_data %}
Data input from the Fee and Adjustments step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__off_cycle_data %}
Data input from the Offcycle step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__documents_data %}
Data input from the Documents step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__ex_review_data %}
Data input from the EX review step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__end_details_data %}
Data input from the End Details step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__resignation_data %}
Data input from the Resignation step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__legal_review_data %}
Data input from the Legal Review step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__csm_review_data %}
Data input from the CSM review step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__request_data %}
Data input from the request step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__eor_contract_id %}
Reference to the eor_terminations id, should be dropped in the future after migration to V3 is done
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__machine_instance %}
XState machine instance for this termination
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__desired_end_date %}
Expected end date from client input
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__offboarding_payments_data %}
Data input from the Offboarding payments step
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__has_client_provided_consent_to_get_hired %}
Indicates if client provided consent to get hired
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__is_deel_pto_confirmed %}
Boolean field to mark whether the client validated the PTO amount during the termination process
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__is_pto_auto_confirmed %}
Boolean indicating whether EOR resignation was auto-confirmed
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__has_client_accepted_resignation_request %}
Boolean indicating whether EOR resignation was accepted by the client
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__pto_auto_confirmed_at %}
Timestamp indicating when EOR resignation was auto-confirmed
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__client_submitted_pto_at %}
Timestamp indicating when EOR resignation was accepted by the client
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__time_off_scheduled_until_end_date_hrx %}
Employee remaining PTO until end date, as inputted by HRX
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__time_off_scheduled_until_end_date_client %}
Employee remaining PTO until end date, as inputted by the client
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__is_eligible_for_rehire %}
Boolean indicating if the worker is eligible for being rehired
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows__is_automated_resignation_flow_enabled_on_country %}
Boolean indicating if automated resignation flow is enabled in employee country
{% enddocs %}