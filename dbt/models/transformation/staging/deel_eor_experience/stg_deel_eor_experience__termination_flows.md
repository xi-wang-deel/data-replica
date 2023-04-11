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

{% docs stg_deel_eor_experience__termination_flows_time_off_used_in_days %}
Time off used in days total
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_is_csm_input_required %}
True if CSM input is required
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_is_legal_input_required %}
True if legal input is required
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_is_employee_informed %}
True if employee has been informed about termination
{% enddocs %}

{% docs stg_deel_eor_experience__termination_flows_time_off_used_in_days_by_year %}
Time of used in days split by year
{% enddocs %}