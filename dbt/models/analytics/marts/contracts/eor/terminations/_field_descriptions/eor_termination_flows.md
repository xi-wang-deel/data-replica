# eor_termination_flows

{% docs eor_termination_flows__ex_assignee_email %}
Email of EX assignee to termination flow
{% enddocs %}

{% docs eor_termination_flows__active_termination_step %}
Steps in the termination process are consecutive, so only one at the time is active. This dimensions indicates which step is currently ongoing.List of all steps:
- Cancelled
- Cancelled
- Request step
- EX review step
- CSM review step
- Legal review step
- Resignation step
- End details step
- Offboarding payments step
- Documents step
- Unenrollment step
- Off cycle step
- Fee and adjustments step
- Deposit refund step
{% enddocs %}

{% docs eor_termination_flows__hrx_actionable_step %}
Dimension indicates what's the current actionable step by HRX team. If termination is not currently actionable by HRX team, value would be null.
List of all HRX actionable steps:
- AWAITING_EX_REVIEW
- AWAITING_EMPLOYEE_SIGNATURE
- CONFIRMED_EMPLOYEE_SIGNED
- AWAITING_CLIENT_EMPLOYEE_NOTIFICATION
- AWAITING_TERMINATION_DOCS_CONFIRMATION
- AWAITING_OFFBOARDING_PAYMENTS_CONFIRMATION
- AWAITING_END_DETAILS_CONFIRMATION
- AWAITING_UNENROLLMENT_CONFIRMATION
{% enddocs %}

{% docs eor_termination_flows__unenrollment_status %}
"Confirmed" if unenrollment step has been confirmed. Otherwise, "Not confirmed"
{% enddocs %}

{% docs eor_termination_flows__deposit_refund_status %}
"Confirmed" if deposit refund step has been confirmed. Otherwise, "Not confirmed"
{% enddocs %}

{% docs eor_termination_flows__aged_or_expired_category %}
Indicates "Documents being processed longer than 10 b-days" or "Requested over 14 days ago" for the termination flow
{% enddocs %}

{% docs eor_termination_flows__fees_and_adjustments_status %}
"Confirmed" if deposit fees and adjustments step has been confirmed. Otherwise, "Not confirmed"
{% enddocs %}

{% docs eor_termination_flows__off_cycle_status %}
"Confirmed" if off-cycle step has been confirmed. Otherwise, "Not confirmed"
{% enddocs %}

{% docs eor_termination_flows__request_hours_to_confirmed %}
Duration in hours between confirmed step (Request) and previous step.
{% enddocs %}

{% docs eor_termination_flows__ex_review_hours_to_confirmed %}
Duration in hours between confirmed step (EX Review) and previous step.
{% enddocs %}

{% docs eor_termination_flows__csm_review_hours_to_confirmed %}
Duration in hours between confirmed step (CSM Review) and previous step.
{% enddocs %}

{% docs eor_termination_flows__legal_review_hours_to_confirmed %}
Duration in hours between confirmed step (Legal Review) and previous step.
{% enddocs %}

{% docs eor_termination_flows__resignation_hours_to_confirmed %}
Duration in hours between confirmed step (Resignation) and previous step.
{% enddocs %}

{% docs eor_termination_flows__end_details_hours_to_confirmed %}
Duration in hours between confirmed step (End Details) and previous step.
{% enddocs %}

{% docs eor_termination_flows__offboarding_payments_hours_to_confirmed %}
Duration in hours between confirmed step (Offboarding Payments) and previous step.
{% enddocs %}

{% docs eor_termination_flows__documents_hours_to_confirmed %}
Duration in hours between confirmed step (Documents) and previous step.
{% enddocs %}

{% docs eor_termination_flows__unenrollment_hours_to_confirmed %}
Duration in hours between confirmed step (Unenrollment) and previous step.
{% enddocs %}

{% docs eor_termination_flows__offcycle_invoice_hours_to_confirmed %}
Duration in hours between confirmed step (Offcycle) and previous step.
{% enddocs %}

{% docs eor_termination_flows__fee_and_adjustments_hours_to_confirmed %}
Duration in hours between confirmed step (Fee and adjustments) and previous step.
{% enddocs %}

{% docs eor_termination_flows__deposit_hours_to_confirmed %}
Duration in hours between confirmed step (Deposit) and previous step.
{% enddocs %}

{% docs eor_termination_flows__hours_from_request_to_unenrollment_confirmed %}
Duration to complete step in hours, calculated as the time from termination created date to unenrollment step confirmed at.
{% enddocs %}

{% docs eor_termination_flows__employee_experience_processing_time_hours %}
Processing time in hours by HRX team. It includes steps: EX review, end details, offboarding payments, doucuments, unenrollment.
{% enddocs %}

{% docs eor_termination_flows__employee_experience_processing_time_business_hours %}
Processing time in business hours by HRX team (excluding weekends). It includes steps: EX review, end details, offboarding payments, doucuments, unenrollment.
{% enddocs %}

{% docs eor_termination_flows__active_step_documents_duration_business_days %}
Processing time in business days (excluding weekends) of Documents step, only when currently active. When completed then null.
{% enddocs %}

{% docs eor_termination_flows__days_since_end_date %}
Number of days since termination end date
{% enddocs %}

{% docs eor_termination_flows__time_from_created_to_documents_confirmed %}
Number of hours between when the termination was created at when documents were confirmed (documents_step__confirmed_at)
{% enddocs %}

{% docs eor_termination_flows__confirmed_severance_amount %}
Severance amount if confirmed. If not, then "Not confirmed"
{% enddocs %}

{% docs eor_termination_flows__days_since_created %}
Number of days since the termination was created
{% enddocs %}

{% docs eor_termination_flows__is_employee_notified_by_client %}
Flag indicating whether or not employee was notified about the termination by the client during the documents step
{% enddocs %}

{% docs eor_termination_flows__is_aged_or_expired %}
Flag indicating if the termination was requested over 14 days ago
{% enddocs %}

{% docs eor_termination_flows__deposit_refund_step__sent_at %}
Time when we send the deposit refund back to the client
{% enddocs %}

{% docs eor_termination_flows__last_step_confirmed_at %}
Dimension indicates what's the confirmed at timestamp of the latest completed termination step.
{% enddocs %}

{% docs eor_termination_flows__off_cycle_or_fee_and_adjustments_step__confirmed %}
Timestamp when fee and adjustments step was confirmed, if available. If not, then timestamp when off-cycle step was confirmed
{% enddocs %}

{% docs eor_termination_flows__confirmed_severance_time %}
Field not working - pending fix
{% enddocs %}

{% docs eor_termination_flows__notice_end %}
End of termination notice period
{% enddocs %}

{% docs eor_termination_flows__current_statuses_array %}
Array containing current statuses for termination record. Data derived from termination_flow_status table.
{% enddocs %}

{% docs eor_termination_flows__is_final_invoice_confirmed %}
Flag indicating whether final invoice has been confirmed as part of the termination flow
{% enddocs %}

{% docs eor_termination_flows__is_resignation_ex_duration_excluding_weekends_sla_breached %}
Flag indicating if the time for EX to process the termination breaches a specified SLA (e.g. 72 hours) excluding weekends. Applies if termination is a resignation
{% enddocs %}

{% docs eor_termination_flows__is_resignation_ex_duration_sla_breached %}
Flag indicating if the time for EX to process the termination breaches a specified SLA (e.g. 72 hours). Applies if termination is a resignation
{% enddocs %}

{% docs eor_termination_flows__is_resignation_general_duration_sla_breached %}
Flag indicating if the overall time to process the termination breaches a specified SLA (e.g. 120 hours). Applies if termination is a resignation
{% enddocs %}

{% docs eor_termination_flows__is_termination_ex_duration_excluding_weekends_sla_breached %}
Flag indicating if the time for EX to process the termination breaches a specified SLA (e.g. 72 hours) excluding weekends. Applies if termination is an actual termination and not a resignation.
{% enddocs %}

{% docs eor_termination_flows__is_termination_ex_duration_sla_breached %}
Flag indicating if the time for EX to process the termination breaches a specified SLA (e.g. 72 hours). Applies if termination is an actual termination and not a resignation.
{% enddocs %}

{% docs eor_termination_flows__is_termination_general_duration_sla_breached %}
Flag indicating if the overall time to process the termination breaches a specified SLA (e.g. 120 hours). Applies if termination is an actual termination and not a resignation.
{% enddocs %}

{% docs eor_termination_flows__last_confirmed_step %}
The last step in the termination process that has been confirmed.
{% enddocs %}

{% docs eor_termination_flows__termination_impact_id %}
ID to join to termination_impacts table
{% enddocs %}

{% docs eor_termination_flows__termination_flows__is_eligible_for_rehire %}
Boolean indicating if the worker is eligible for being rehired
{% enddocs %}

{% docs eor_termination_flows__has_support_thread %}
Flag indicating if a support thread was opened for the termination
{% enddocs %}