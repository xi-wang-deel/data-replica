# eor_offcycle_payroll_requests

{% docs eor_offcycle_payroll_requests__contract_oid %}
Contract related to ODP. External reference to public.contract.oid
{% enddocs %}

{% docs eor_offcycle_payroll_requests__eor_contract_id %}
Primary key for eor contract
{% enddocs %}

{% docs eor_offcycle_payroll_requests__invoice_id %}
Id of the invoice generated for the OFF-CYCLE payment. 
External reference to public.invoice.id
{% enddocs %}

{% docs eor_offcycle_payroll_requests__on_demand_payroll_id %}
Sequential primary key for the table
{% enddocs %}

{% docs eor_offcycle_payroll_requests__payment_request_id %}
Reference to payment request table
{% enddocs %}

{% docs eor_offcycle_payroll_requests__payroll_event_id %}
Reference to employment.payroll_events
{% enddocs %}

{% docs eor_offcycle_payroll_requests__submitted_by_profile_id %}
Id of user profile that submitted the ODP. 
External reference to public.profile.id
{% enddocs %}

{% docs eor_offcycle_payroll_requests__anytime_payroll_fee_usd %}
Fee charged for running On Time Payroll
{% enddocs %}

{% docs eor_offcycle_payroll_requests__contract_termination_completed %}
TRUE if the EOR contract termination is COMPLETED
{% enddocs %}

{% docs eor_offcycle_payroll_requests__employment_country %}
Country of employment
{% enddocs %}

{% docs eor_offcycle_payroll_requests__hours_open_payment %}
Hours, excluding weekends, between the payment request is created and the payment request is completed
{% enddocs %}

{% docs eor_offcycle_payroll_requests__hours_open_prm %}
Hours, excluding weekends, between the ODP is submitted and the payroll cycle is closed
{% enddocs %}

{% docs eor_offcycle_payroll_requests__hours_open_total %}
Hours, excluding weekends, between the ODP is submitted and the payment request is completed
{% enddocs %}

{% docs eor_offcycle_payroll_requests__hours_payroll_processing %}
Hours, excluding weekends, between the ODP creation time and the payout request creation time
{% enddocs %}

{% docs eor_offcycle_payroll_requests__is_active %}
Define if the ODP is active or already finished
{% enddocs %}

{% docs eor_offcycle_payroll_requests__is_ongoing_termination %}
TRUE if the termination is ongoing
{% enddocs %}

{% docs eor_offcycle_payroll_requests__is_payment_completed %}
TRUE if the payment request is completed
{% enddocs %}

{% docs eor_offcycle_payroll_requests__is_payroll_cycle_closed %}
TRUE if the payroll cycle status is CLOSED
{% enddocs %}

{% docs eor_offcycle_payroll_requests__odp_payment_processing_sla %}
Number of days estimated between PRM requests the payment (payout) to payment is made
{% enddocs %}

{% docs eor_offcycle_payroll_requests__odp_payment_settlement_sla %}
Number of days estimated between payment is made to money arrives in the employee’s bank account.
{% enddocs %}

{% docs eor_offcycle_payroll_requests__odp_payroll_processing_sla %}
Number of days estimated between client request to PRM issues the invoice
{% enddocs %}

{% docs eor_offcycle_payroll_requests__odp_total_buffer %}
It has a value of one if the odp_payment_processing_sla + odp_payment_settlement_sla + odp_payroll_processing_sla is zero.
When the sum of all ODP SLAs is greater than zero, the value is the sum of the ODP SLAs
{% enddocs %}

{% docs eor_offcycle_payroll_requests__one_off_payment_initiated_by %}
Let us know whose kind of user started the ODP.
Values could be: TERMINATION, CLIENT and DEEL
{% enddocs %}

{% docs eor_offcycle_payroll_requests__payment_request_status %}
Status of the payment request
{% enddocs %}

{% docs eor_offcycle_payroll_requests__payroll_event_state %}
State of the payroll cycle
{% enddocs %}

{% docs eor_offcycle_payroll_requests__request_status %}
Status of the ODP
{% enddocs %}

{% docs eor_offcycle_payroll_requests__unique_key %}
Table UK
{% enddocs %}

{% docs eor_offcycle_payroll_requests__created_at %}
Timestamp of when the record was created
{% enddocs %}

{% docs eor_offcycle_payroll_requests__cycle_closed_at %}
Date when the cycle was closed
{% enddocs %}

{% docs eor_offcycle_payroll_requests__deel_reviewed_at %}
Date when ODP has been reviewed by Deel
{% enddocs %}

{% docs eor_offcycle_payroll_requests__estimated_payday_at %}
Estimated date when employee will be paid. submitted_at + ODP buffer
{% enddocs %}

{% docs eor_offcycle_payroll_requests__last_payout_request_deleted_at %}
Last payout request deleted for each contract and payroll cycles
{% enddocs %}

{% docs eor_offcycle_payroll_requests__payment_completed_at %}
Timestamp when the payment request is completed
{% enddocs %}

{% docs eor_offcycle_payroll_requests__payment_created_at %}
Timestamp when the payment request is created
{% enddocs %}

{% docs eor_offcycle_payroll_requests__submitted_at %}
Date when ODP has been submitted
{% enddocs %}

{% docs eor_offcycle_payroll_requests__termination_completed_end_date %}
Contract termination end date
{% enddocs %}

{% docs eor_offcycle_payroll_requests__termination_requested_at %}
Contract termination creation date
{% enddocs %}

{% docs eor_offcycle_payroll_requests__updated_at %}
Timestamp of when the record was last updated
{% enddocs %}
