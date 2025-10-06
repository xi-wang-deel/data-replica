# int_eor_adjustment_requests

{% docs int_eor_adjustment_requests__adjuster_profile_id %}
Profile id of the adjuster
{% enddocs %}

{% docs int_eor_adjustment_requests__adjustment_category_id %}
Reference to adjustment category
{% enddocs %}

{% docs int_eor_adjustment_requests__adjustment_request_id %}
Table PK. Reference to adjustment request
{% enddocs %}

{% docs int_eor_adjustment_requests__adjustment_request_oid %}
Unique public uuid identifier.
{% enddocs %}

{% docs int_eor_adjustment_requests__bop_first_verified_by_user_id %}
TBD
{% enddocs %}

{% docs int_eor_adjustment_requests__eor_contract_id %}
Primary key for EOR contract.
An EOR contract is a representation of two distinct contracts: one between the client and Deel, and one between the employee and Deel.
{% enddocs %}

{% docs int_eor_adjustment_requests__expensify_id %}
TBD
{% enddocs %}

{% docs int_eor_adjustment_requests__fixed_adjustment_id %}
Id of the fixed adjustment
{% enddocs %}

{% docs int_eor_adjustment_requests__hourly_report_id %}
Referece to hourly report table
{% enddocs %}

{% docs int_eor_adjustment_requests__last_verified_by_user_id %}
TBD
{% enddocs %}

{% docs int_eor_adjustment_requests__legacy_eor_adjustment_id %}
Reference to migrated EOR adjustment id.
{% enddocs %}

{% docs int_eor_adjustment_requests__one_off_payment_id %}
TBD
{% enddocs %}

{% docs int_eor_adjustment_requests__payroll_event_adjustment_id %}
Sequential primary key for the table.
{% enddocs %}

{% docs int_eor_adjustment_requests__payroll_event_id %}
Reference to employment.payroll_events.
{% enddocs %}

{% docs int_eor_adjustment_requests__payroll_report_column_id %}
Reference to payroll report column table
{% enddocs %}

{% docs int_eor_adjustment_requests__recurring_adjustment_request_id %}
Referecen to recurring adjustment request table
{% enddocs %}

{% docs int_eor_adjustment_requests__reviewer_profile_id %}
References public.profile.id
{% enddocs %}

{% docs int_eor_adjustment_requests__s3_file_id %}
TBD
{% enddocs %}

{% docs int_eor_adjustment_requests__adjuster_type %}
TBD
{% enddocs %}

{% docs int_eor_adjustment_requests__adjustment_category_group_name %}
Group name of the adjustment category
{% enddocs %}

{% docs int_eor_adjustment_requests__adjustment_category_name %}
Name of the adjustment category
{% enddocs %}

{% docs int_eor_adjustment_requests__adjustment_title %}
Title of adjustment
{% enddocs %}

{% docs int_eor_adjustment_requests__amount_usd %}
The adjustment amount value in USD using the current date as fx date and adjustment original currency for conversion
{% enddocs %}

{% docs int_eor_adjustment_requests__bop_first_verification_description %}
TBD
{% enddocs %}

{% docs int_eor_adjustment_requests__bop_first_verification_reason %}
TBD
{% enddocs %}

{% docs int_eor_adjustment_requests__bop_first_verifier_email %}
TBD
{% enddocs %}

{% docs int_eor_adjustment_requests__contract_currency %}
The contract currency of adjustment 
{% enddocs %}

{% docs int_eor_adjustment_requests__contract_currency_amount %}
Amount of adjustment on contract currency
{% enddocs %}

{% docs int_eor_adjustment_requests__count_awaiting_review %}
TBD
{% enddocs %}

{% docs int_eor_adjustment_requests__count_new_supporting_docs_uploaded %}
TBD
{% enddocs %}

{% docs int_eor_adjustment_requests__count_requires_clarification %}
TBD
{% enddocs %}

{% docs int_eor_adjustment_requests__count_requires_clarification_new_supporting_docs %}
TBD
{% enddocs %}

{% docs int_eor_adjustment_requests__decline_reason %}
TBD
{% enddocs %}

{% docs int_eor_adjustment_requests__description %}
Description of the fixed adjustment
{% enddocs %}

{% docs int_eor_adjustment_requests__first_bop_status %}
TBD
{% enddocs %}

{% docs int_eor_adjustment_requests__has_fixed_adjustment_from_quote_flow %}
TBD
{% enddocs %}

{% docs int_eor_adjustment_requests__hours_from_client_review_to_approval_or_now %}
TBD
{% enddocs %}

{% docs int_eor_adjustment_requests__hours_from_client_review_to_bop_verification_or_now %}
TBD
{% enddocs %}

{% docs int_eor_adjustment_requests__hours_from_client_review_to_first_bop_verification %}
TBD
{% enddocs %}

{% docs int_eor_adjustment_requests__business_hours_from_client_review_to_first_bop_verification %}
Hours excluding weekend from the moment the client reviewed the adjustment, until the Back Office Processing team first reviewed it.
{% enddocs %}

{% docs int_eor_adjustment_requests__hours_from_client_review_to_last_bop_verification %}
TBD
{% enddocs %}

{% docs int_eor_adjustment_requests__hours_from_ready_to_followup_review_to_approval_or_now %}
TBD
{% enddocs %}

{% docs int_eor_adjustment_requests__business_hours_from_ready_to_followup_review_to_approval_or_now %}
Hours excluding weekend from the moment that the adjustment request was ready for a followup review, until it was approved (or until now)
{% enddocs %}

{% docs int_eor_adjustment_requests__is_awaiting_1st_review %}
TBD
{% enddocs %}

{% docs int_eor_adjustment_requests__is_awaiting_2nd_review %}
TBD
{% enddocs %}

{% docs int_eor_adjustment_requests__is_bop_sla_breached %}
TBD
{% enddocs %}

{% docs int_eor_adjustment_requests__is_followup_review_sla_breached %}
TBD
{% enddocs %}

{% docs int_eor_adjustment_requests__is_last_verification_done_by_ai %}
TBD
{% enddocs %}

{% docs int_eor_adjustment_requests__is_on_expenses_board %}
TBD
{% enddocs %}

{% docs int_eor_adjustment_requests__is_payout_package_completed %}
TBD
{% enddocs %}

{% docs int_eor_adjustment_requests__is_recurring %}
Determines that fixed adjustment is recurring or not
{% enddocs %}

{% docs int_eor_adjustment_requests__is_total_processing_time_sla_breached %}
TBD
{% enddocs %}

{% docs int_eor_adjustment_requests__last_verification_description %}
TBD
{% enddocs %}

{% docs int_eor_adjustment_requests__last_verification_escalation_description %}
TBD
{% enddocs %}

{% docs int_eor_adjustment_requests__last_verification_escalation_reason %}
TBD
{% enddocs %}

{% docs int_eor_adjustment_requests__last_verification_reason %}
TBD
{% enddocs %}

{% docs int_eor_adjustment_requests__last_verification_status %}
TBD
{% enddocs %}

{% docs int_eor_adjustment_requests__last_verifier_email %}
TBD
{% enddocs %}

{% docs int_eor_adjustment_requests__original_currency %}
Original currency of adjustment for when it was not the contract currency
{% enddocs %}

{% docs int_eor_adjustment_requests__original_currency_amount %}
Amount in original currency of adjustment for when it was not the contract currency
{% enddocs %}

{% docs int_eor_adjustment_requests__payroll_event_reference %}
The reference of payroll, usually a string with payroll type initials (O, R, etc...) and the date of the cycle
{% enddocs %}

{% docs int_eor_adjustment_requests__payroll_report_column_system_name %}
System name of the payroll report column
{% enddocs %}

{% docs int_eor_adjustment_requests__payroll_verification_status %}
Payroll verification status for the adjustments
{% enddocs %}

{% docs int_eor_adjustment_requests__status %}
Status of the fixed adjustment
{% enddocs %}

{% docs int_eor_adjustment_requests__bop_first_verified_at %}
TBD
{% enddocs %}

{% docs int_eor_adjustment_requests__created_at %}
Timestamp when hourly report record was created
{% enddocs %}

{% docs int_eor_adjustment_requests__last_awaiting_review_verified_at %}
TBD
{% enddocs %}

{% docs int_eor_adjustment_requests__last_verified_at %}
TBD
{% enddocs %}

{% docs int_eor_adjustment_requests__reviewed_at %}
Timestamp when hourly report record reviewed
{% enddocs %}

{% docs int_eor_adjustment_requests__updated_at %}
Timestamp of when the record was updated.
{% enddocs %}

{% docs int_eor_adjustment_requests__adjustment_type %}
Reference to the system name of the payroll report column.
{% enddocs %}
