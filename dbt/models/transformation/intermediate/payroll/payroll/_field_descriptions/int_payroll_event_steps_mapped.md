# int_payroll_event_steps_mapped

{% docs int_payroll_event_steps_mapped__payroll_event_id %}
Primary key. Reference to payroll cycle
{% enddocs %}

{% docs int_payroll_event_steps_mapped__first_payroll_approved_at %}
First date on which the payroll documents were approved by the client.
After April-2024, the action to approve the documents is "CLIENT_APPROVE".
Before April-2024, the action were "SELF_PAYMENT" and "DEEL_PAYMENT"
{% enddocs %}

{% docs int_payroll_event_steps_mapped__last_payroll_approved_at %}
Last date on which the payroll documents were approved by the client.
After April-2024, the action to approve the documents is "CLIENT_APPROVE".
Before April-2024, the action were "SELF_PAYMENT" and "DEEL_PAYMENT"
{% enddocs %}

{% docs int_payroll_event_steps_mapped__first_payroll_mark_completed_at %}
First date on which the payroll cycle has been marked as completed. 
"MARK COMPLETED" action is an “automatic” action taken by the system and occurs when the system confirms that payslips have been published and payments to employees have been made (the client has marked paid or, if paying with deel, the client has funded Deel).
It can be reverted
{% enddocs %}

{% docs int_payroll_event_steps_mapped__last_payroll_mark_completed_at %}
Last date on which the payroll cycle has been marked as completed. 
"MARK COMPLETED" action is an "automatic" action taken by the system and occurs when the system confirms that payslips have been published and payments to employees have been made (the client has marked paid or, if paying with deel, the client has funded Deel).
It can be reverted
{% enddocs %}

{% docs int_payroll_event_steps_mapped__first_payroll_mark_paid_at %}
First date on which the payroll cycle has been marked as paid by the client when client pays the employees
{% enddocs %}

{% docs int_payroll_event_steps_mapped__last_payroll_mark_paid_at %}
Last date on which the payroll cycle has been marked as paid by the client when client pays the employees
{% enddocs %}

{% docs int_payroll_event_steps_mapped__first_payroll_prm_uploaded_at %}
First date on which the payroll documents (payslips, Deel liability report and gross to net report) has been uploaded by PRM for client approval.
After April-2024, the automatic action "PREPARE_PAYROLL" identify when prm uploaded the documents.
Before April-2024, the action was "PUBLISH"
{% enddocs %}

{% docs int_payroll_event_steps_mapped__last_payroll_prm_uploaded_at %}
Last date on which the payroll documents (payslips, Deel liability report and gross to net report) has been uploaded by PRM for client approval.
After April-2024, the automatic action "PREPARE_PAYROLL" identify when prm uploaded the documents.
Before April-2024, the action was "PUBLISH"
{% enddocs %}

{% docs int_payroll_event_steps_mapped__first_payroll_published_at %}
First date on which the payroll documents has been published by PRM for client approval.
From April-2024, the actions to publish are "PUBLISH_TO_CLIENT" and "PUBLISH_SKIP_APPROVAL_DEEL_PAYMENT", the last one only for embedded cycles. 
Before April-2024, the actions were "APPROVE" for all cycle types
{% enddocs %}

{% docs int_payroll_event_steps_mapped__last_payroll_published_at %}
Last date on which the payroll documents has been published by PRM for client approval.
From April-2024, the actions to publish are "PUBLISH_TO_CLIENT" and "PUBLISH_SKIP_APPROVAL_DEEL_PAYMENT", the last one only for embedded cycles. 
Before April-2024, the actions were "APPROVE" for all cycle types
{% enddocs %}

{% docs int_payroll_event_steps_mapped__first_payroll_reverted_at %}
First reverted action in the payroll cycle. Any step can be reverted, including after the cycle is marked as complete
{% enddocs %}

{% docs int_payroll_event_steps_mapped__last_payroll_reverted_at %}
Last reverted action in the payroll cycle. Any step can be reverted, including after the cycle is marked as complete
{% enddocs %}

{% docs int_payroll_event_steps_mapped__first_payroll_submitted_at %}
First date on which the payroll report was submitted
{% enddocs %}

{% docs int_payroll_event_steps_mapped__last_payroll_submitted_at %}
Last date on which the payroll report was submitted
{% enddocs %}

{% docs int_payroll_event_steps_mapped__last_payroll_rejected_at %}
Last document rejection in the payroll cycle
{% enddocs %}

{% docs int_payroll_event_steps_mapped__first_payroll_rejected_at %}
First document rejection in the payroll cycle
{% enddocs %}

{% docs int_payroll_event_steps_mapped__calendar_cycle_start_date %}
Payroll cycle start date added to the payroll calendar 
{% enddocs %}

{% docs int_payroll_event_steps_mapped__payroll_payment_method %}
Identify the company responsible for paying workers (DEEL or SELF/client)
{% enddocs %}

{% docs int_payroll_event_steps_mapped__is_first_regular_cycle %}
TRUE for the first payroll regular cycle
{% enddocs %}

{% docs int_payroll_event_steps_mapped__is_first_parallel_cycle %}
TRUE for the first payroll parallel cycle
{% enddocs %}

{% docs int_payroll_event_steps_mapped__is_deel_liabilities_report_uploaded %}
TRUE if the deel liability report was uploaded in the cycle
{% enddocs %}

{% docs int_payroll_event_steps_mapped__is_gpgl_report_uploaded %}
TRUE if the GL general ledger report was uploaded for GP cycles
{% enddocs %}
