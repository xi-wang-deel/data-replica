# fact_payroll_cycles

{% docs fact_payroll_cycles__icp_id %}
"FK for ICP database"
{% enddocs %}

{% docs fact_payroll_cycles__payroll_calendar_id %}
"FK for calendar database. Identify the payroll calendar configuration"
{% enddocs %}

{% docs fact_payroll_cycles__payroll_event_id %}
"Identify the payroll event (cycle)"
{% enddocs %}

{% docs fact_payroll_cycles__payroll_legal_entity_id %}
"Identify the entity running the payroll event"
{% enddocs %}

{% docs fact_payroll_cycles__payroll_schedule_id %}
""
{% enddocs %}

{% docs fact_payroll_cycles__payroll_settings_id %}
"Identify the configuration of the payroll event"
{% enddocs %}

{% docs fact_payroll_cycles__cycle_action_state %}
"The state of payroll event that is reflected to GP clients"
{% enddocs %}

{% docs fact_payroll_cycles__cycle_state %}
"The state of payroll. It could be OPEN, LOCKED or CLOSED"
{% enddocs %}

{% docs fact_payroll_cycles__cycle_type %}
"Indicates the type of payroll event"
{% enddocs %}

{% docs fact_payroll_cycles__days_till_expected_payroll_approval %}
"Number of days left from the current date to reach the expected payroll approval date"
{% enddocs %}

{% docs fact_payroll_cycles__days_till_expected_payroll_publishing %}
"Number of days left from the current date to reach the expected payroll publishing date"
{% enddocs %}

{% docs fact_payroll_cycles__days_till_expected_payroll_submission %}
"Number of days left from the current date to reach the expected payroll submission date"
{% enddocs %}

{% docs fact_payroll_cycles__days_till_expected_payslip_published %}
"Number of days left from the current date to reach the expected payslip publishing date"
{% enddocs %}

{% docs fact_payroll_cycles__experience_type %}
"Identifies the type of experience (GP or EOR) these settings refer to"
{% enddocs %}

{% docs fact_payroll_cycles__hours_between_prm_uploaded_to_published %}
"Number of hours between the date the PRM uploaded the documents and the publication of the payroll"
{% enddocs %}

{% docs fact_payroll_cycles__hours_between_published_to_approved %}
"Number of hours between the publication date of the payroll and the payroll approval"
{% enddocs %}

{% docs fact_payroll_cycles__hours_between_submitted_to_prm_uploaded %}
"Number of hours between the payroll submission date and the date the PRM uploaded the documents"
{% enddocs %}

{% docs fact_payroll_cycles__is_g2n_report_uploaded %}
"TRUE value if a payroll event has uploaded G2N report"
{% enddocs %}

{% docs fact_payroll_cycles__is_gl_report_uploaded %}
"TRUE value if a payroll event has uploaded General Ledger report"
{% enddocs %}

{% docs fact_payroll_cycles__is_liabilities_report_uploaded %}
"TRUE value if a payroll event has uploaded Liabilities report"
{% enddocs %}

{% docs fact_payroll_cycles__is_deel_liabilities_report_uploaded %}
"TRUE value if a payroll event has uploaded Deel Liabilities report. It is the payroll package type deelLiabilitiesReport"
{% enddocs %}

{% docs fact_payroll_cycles__is_liability_payment_uploaded %}
"TRUE value if a payroll event has generated Liability Payment package"
{% enddocs %}

{% docs fact_payroll_cycles__is_payroll_entity_setting_active %}
""
{% enddocs %}

{% docs fact_payroll_cycles__is_salary_payment_uploaded %}
"TRUE value if a payroll event has generated Salary Payment package"
{% enddocs %}

{% docs fact_payroll_cycles__is_soft_gp_enabled %}
""
{% enddocs %}

{% docs fact_payroll_cycles__payroll_approval_datediff %}
""
{% enddocs %}

{% docs fact_payroll_cycles__payroll_approval_status %}
""
{% enddocs %}

{% docs fact_payroll_cycles__payroll_cycle_reference %}
""
{% enddocs %}

{% docs fact_payroll_cycles__payroll_event_type %}
""
{% enddocs %}

{% docs fact_payroll_cycles__payroll_publishing_datediff %}
""
{% enddocs %}

{% docs fact_payroll_cycles__payroll_publishing_status %}
""
{% enddocs %}

{% docs fact_payroll_cycles__payroll_submission_datediff %}
""
{% enddocs %}

{% docs fact_payroll_cycles__payroll_submission_status %}
""
{% enddocs %}

{% docs fact_payroll_cycles__payslip_published_datediff %}
""
{% enddocs %}

{% docs fact_payroll_cycles__payslip_publishing_status %}
""
{% enddocs %}

{% docs fact_payroll_cycles__calendar_updated_at %}
""
{% enddocs %}

{% docs fact_payroll_cycles__cycle_end_date %}
""
{% enddocs %}

{% docs fact_payroll_cycles__cycle_lock_at %}
""
{% enddocs %}

{% docs fact_payroll_cycles__cycle_start_date %}
""
{% enddocs %}

{% docs fact_payroll_cycles__expected_pay_date %}
""
{% enddocs %}

{% docs fact_payroll_cycles__expected_payment_receipt_date %}
"Deadline for receipt of client funds"
{% enddocs %}

{% docs fact_payroll_cycles__expected_payroll_approval_date %}
"Deadline for client to approve payroll package          "
{% enddocs %}

{% docs fact_payroll_cycles__expected_payroll_funding_date %}
"Deadline for client to fund Deel"
{% enddocs %}

{% docs fact_payroll_cycles__expected_payroll_publishing_date %}
"Deadline for PRM to publish payroll package"
{% enddocs %}

{% docs fact_payroll_cycles__expected_payroll_submission_date %}
"Deadline for client to submit client payroll report"
{% enddocs %}

{% docs fact_payroll_cycles__expected_payslips_published_date %}
"Deadline for PRM to publish employee payslips"
{% enddocs %}

{% docs fact_payroll_cycles__first_payroll_approved_at %}
"First date the client approved the payroll event"
{% enddocs %}

{% docs fact_payroll_cycles__first_payroll_prm_uploaded_at %}
"First date the PRM uploaded G2N and Payslips files. For offcyles and parallel events the payslips file is not mandatory"
{% enddocs %}

{% docs fact_payroll_cycles__first_payroll_published_at %}
"First date the PRM published the payroll package on GP Cycle View          "
{% enddocs %}

{% docs fact_payroll_cycles__first_payroll_submitted_at %}
"First date the client submitted the payroll report"
{% enddocs %}

{% docs fact_payroll_cycles__first_payslip_published_at %}
"After a payroll is closed, this is the first timestamp of when the payslip has been published on entity + cycle level    "
{% enddocs %}

{% docs fact_payroll_cycles__last_payroll_approved_at %}
"Last date the client approved the payroll event"
{% enddocs %}

{% docs fact_payroll_cycles__last_payroll_prm_uploaded_at %}
"Last date the PRM uploaded G2N and Payslips files. For offcyles and parallel events the payslips file is not mandatory"
{% enddocs %}

{% docs fact_payroll_cycles__last_payroll_published_at %}
"Last date the PRM  published the payroll package on GP Cycle View          "
{% enddocs %}

{% docs fact_payroll_cycles__last_payroll_submitted_at %}
"Last date the client submitted the payroll report"
{% enddocs %}

{% docs fact_payroll_cycles__last_payslip_published_at %}
"After a payroll is closed, this is the last timestamp of when the payslip has been published on entity + cycle level    "
{% enddocs %}

{% docs fact_payroll_cycles__payroll_event_created_at %}
"Date when the payroll cycle (event) was created"
{% enddocs %}

{% docs fact_payroll_cycles__g2n_created_at %}
"Date when the G2N report was created"
{% enddocs %}

{% docs fact_payroll_cycles__g2n_updated_at %}
"Last date when the G2N report was updated"
{% enddocs %}

{% docs fact_payroll_cycles__employer_cost %}
g2n total cost
{% enddocs %}

{% docs fact_payroll_cycles__liabilities %}
g2n liability value
{% enddocs %}

{% docs fact_payroll_cycles__net_salaries %}
g2n net salary value
{% enddocs %}

{% docs fact_payroll_cycles__g2n_total_employees %}
number of contracts in g2n report 
{% enddocs %}

{% docs fact_payroll_cycles__g2n_contracts_discrepancies %}
number of contracts with discrepancy comparing with payroll client report
{% enddocs %}

{% docs fact_payroll_cycles__count_client_report_contracts %}
number of contracts in client payroll report
{% enddocs %}

{% docs fact_payroll_cycles__has_gl_generation_error %}
TRUE if general ledger report was failed to be generated. It is true when the gl report id is null and gl log id is not null
{% enddocs %}

{% docs fact_payroll_cycles__payroll_current_version %}
Current version of the same payroll cycle
{% enddocs %}

{% docs fact_payroll_cycles__gl_log_type %}
GL log type
{% enddocs %}

{% docs fact_payroll_cycles__global_ledger_log_id %}
Global Ledger Log ID
{% enddocs %}

{% docs fact_payroll_cycles__is_gpgl_report_uploaded %}
Boolean flag to identify whether the payroll cycle has a general ledger generated through the platform 
{% enddocs %}

{% docs fact_payroll_cycles__has_payroll_milestone_due_today %}
TRUE if the payroll cycle has a payroll milestone due in the current date
{% enddocs %}

{% docs fact_payroll_cycles__has_payroll_milestone_overdue %}
TRUE if the payroll cycle has a payroll milestone overdue
{% enddocs %}

{% docs fact_payroll_cycles__has_payment_milestone_due_today %}
TRUE if the payroll cycle has a payment milestone due in the current date
{% enddocs %}

{% docs fact_payroll_cycles__has_payment_milestone_overdue %}
TRUE if the payroll cycle has a payment milestone overdue
{% enddocs %}

{% docs fact_payroll_cycles__has_approval_milestone_overdue %}
TRUE if the payroll cycle has a approval milestone overdue
{% enddocs %}

{% docs fact_payroll_cycles__has_submission_milestone_overdue %}
TRUE if the payroll cycle has a submission milestone overdue
{% enddocs %}

{% docs fact_payroll_cycles__has_milestone_due_today %}
TRUE if the payroll cycle has a payment or a payroll milestone due in the current date 
{% enddocs %}

{% docs fact_payroll_cycles__has_milestone_overdue %}
TRUE if the payroll cycle has a payment or a payroll milestone overdue
{% enddocs %}

{% docs fact_payroll_cycles__payroll_setting_deactivated_at %}
The timestamp of the the entity deactivated their payroll setting 
{% enddocs %}

{% docs fact_payroll_cycles__is_cycle_post_deactivation %}
TRUE if the payroll cycle started after the the payroll setting is already deactivated
{% enddocs %}

{% docs fact_payroll_cycles__first_g2n_variance_created_at %}
The timestamp of the first variance created at for that payroll cycle
{% enddocs %}

{% docs fact_payroll_cycles__first_g2n_variance_explained_at %}
The timestamp of the first variance explained at for that payroll cycle
{% enddocs %}

{% docs fact_payroll_cycles__first_payroll_mark_paid_at %}
First date on which the payroll cycle has been marked as paid by the client when client pays the employees
{% enddocs %}

{% docs fact_payroll_cycles__last_payroll_mark_paid_at %}
Last date on which the payroll cycle has been marked as paid by the client when client pays the employees
{% enddocs %}

{% docs fact_payroll_cycles__first_payroll_mark_completed_at %}
First date on which the payroll cycle has been marked as completed. 
MARK COMPLETED action is an “automatic” action taken by the system and occurs when the system confirms that payslips have been published and payments to employees have been made (the client has marked paid or, if paying with deel, the client has funded Deel).
It can be reverted
{% enddocs %}

{% docs fact_payroll_cycles__last_payroll_mark_completed_at %}
Last date on which the payroll cycle has been marked as completed. 
MARK COMPLETED action is an “automatic” action taken by the system and occurs when the system confirms that payslips have been published and payments to employees have been made (the client has marked paid or, if paying with deel, the client has funded Deel).
It can be reverted
{% enddocs %}

{% docs fact_payroll_cycles__first_payroll_reverted_at %}
First date on which the reverted action was triggered in the payroll cycle. Any step can be reverted, including after the cycle is marked as complete
{% enddocs %}

{% docs fact_payroll_cycles__last_payroll_reverted_at %}
Last date on which the reverted action was triggered in the payroll cycle. Any step can be reverted, including after the cycle is marked as complete
{% enddocs %}

{% docs fact_payroll_cycles__first_payroll_rejected_at %}
First date on which the client rejects the published payroll documents in the payroll cycle
{% enddocs %}

{% docs fact_payroll_cycles__last_payroll_rejected_at %}
Last date on which the client rejects the published payroll documents in the payroll cycle
{% enddocs %}

{% docs fact_payroll_cycles__payroll_payment_method %}
Indicates whether the payroll cycle will be paid by DEEL or by the customer (SELF)
{% enddocs %}

{% docs fact_payroll_cycles__prm_list %}
List of PRMs. The value is null for future cycles until the cycle starts and it is null for cycles before year 2024
{% enddocs %}

{% docs fact_payroll_cycles__prm_backup_list %}
List of PRM backups. The value is null for future cycles until the cycle starts and it is null for cycles before year 2024
{% enddocs %}

{% docs fact_payroll_cycles__count_total_tickets %}
Total amount of zendesk tickets raised for 'Payroll' and 'Global Payroll'
{% enddocs %}

{% docs fact_payroll_cycles__count_payslip_tickets %}
Total amount of zendesk tickets raised for 'Payroll' and 'Global Payroll' for 'Payroll Payslips' domain
{% enddocs %}

{% docs fact_payroll_cycles__count_payroll_calcs_tickets %}
Total amount of zendesk tickets raised for 'Payroll' and 'Global Payroll' for 'Payroll Calculations' domain
{% enddocs %}

{% docs fact_payroll_cycles__count_payroll_invoices_tickets %}
Total amount of zendesk tickets raised for 'Payroll' and 'Global Payroll' for 'Payroll Invoices' domain
{% enddocs %}

{% docs fact_payroll_cycles__count_payroll_adjustments_tickets %}
Total amount of zendesk tickets raised for 'Payroll' and 'Global Payroll' for 'Payroll Adjustments' domain
{% enddocs %}

{% docs fact_payroll_cycles__count_payroll_payouts_tickets %}
Total amount of zendesk tickets raised for 'Payroll' and 'Global Payroll' for 'Payroll Payouts' domain
{% enddocs %}

{% docs fact_payroll_cycles__payroll_legal_entity_country_code %}
Payroll legal entity country code in alpha-2 format 
{% enddocs %}

{% docs fact_payroll_cycles__first_icp_g2n_uploaded_at %}
First icp g2n uploaded timestamp of the payroll cycle 
{% enddocs %}

{% docs fact_payroll_cycles__last_icp_g2n_uploaded_at %}
Last icp g2n uploaded timestamp of the payroll cycle 
{% enddocs %}

{% docs fact_payroll_cycles__is_pcc_cycle_deactivated %}
TRUE: if the payroll cycle is deactivated in PCC
FALSE: the payroll cycle is re-activate through PCC OR the cycle isn't updated status through PCC therefore by default it is active
{% enddocs %}

{% docs fact_payroll_cycles__last_status_changed_at %}
The timestamp of the last status update in PCC by PRM
{% enddocs %}

{% docs fact_payroll_cycles__last_cycle_status_action %}
Deactivate if the cycle was turned off by PRM, activate if the deactivate action was undo by PRM
{% enddocs %}

{% docs fact_payroll_cycles__last_status_changed_by_id %}
The user_id of the PRM who took action on the cycle in PCC
{% enddocs %}

{% docs fact_payroll_cycles__expected_auto_published_date %}
The expected date when payslips in the cycle should be auto published
{% enddocs %}

{% docs fact_payroll_cycles__count_data_changes_in_contracts %}
Number of the data changes in contracts between the cycle start and end date
{% enddocs %}

{% docs fact_payroll_cycles__count_starter_contracts %}
Number of contracts with label 'Starter' in cycle
{% enddocs %}

{% docs fact_payroll_cycles__count_leaver_contracts %}
Number of contracts with label 'Leaver' in cycle
{% enddocs %}

{% docs fact_payroll_cycles__count_pre_submission_documents %}
Number of the pre submission documents in the cycle
{% enddocs %}

{% docs fact_payroll_cycles__count_contracts_with_expense %}
Number of contracts with expenses.
{% enddocs %}

{% docs fact_payroll_cycles__has_client_payroll_report %}
Flag if cycle has client payroll report uploaded
{% enddocs %}

{% docs fact_payroll_cycles__has_recurring_payroll_items_report %}
Flag if cycle has recurring payroll items report uploaded
{% enddocs %}

{% docs fact_payroll_cycles__has_contracts_data_changes %}
Flag if between cycle start and cycle end there were changes in contract data
{% enddocs %}

{% docs fact_payroll_cycles__has_starter_contracts %}
Flag if cycle has contracts with 'Starter' label
{% enddocs %}

{% docs fact_payroll_cycles__has_leaver_contracts %}
Flag if cycle has contracts with 'Leaver' label
{% enddocs %}

{% docs fact_payroll_cycles__has_pre_submission_documents %}
Flag if cycle has pre submission documents uploaded
{% enddocs %}

{% docs fact_payroll_cycles__has_time_off_report %}
Flag if cycle has time off report uploaded
{% enddocs %}

{% docs fact_payroll_cycles__has_pension_report %}
Flag if cycle has pension report uploaded
{% enddocs %}

{% docs fact_payroll_cycles__has_timesheet_report %}
Flag if cycle has timesheet report uploaded
{% enddocs %}

{% docs fact_payroll_cycles__is_missing_payroll_calendar %}
TRUE if the cycle does not have a payroll calendar attached to it
{% enddocs %}

{% docs fact_payroll_cycles__is_payroll_calendar_wrong_order %}
TRUE if the calendar dates in payroll calendar is following the wrong order.
For DEEL payment cycles the right order is: cycle start date > publishing/processing date > approval date > funding date > payment receipt date > payslip publishing date > pay date
For SELF payment cycles the right order is: cycle start date > publishing/processing date > approval date > payslip publishing date > pay date
{% enddocs %}

{% docs fact_payroll_cycles__has_calendar_date_above_threshold %}
TRUE if at least one of the payroll calendar dates is 61 days or more forward of the cycle start date. The limit is 60 days.
{% enddocs %}

{% docs fact_payroll_cycles__has_calendar_date_before_start_date %}
TRUE if at least one of the payroll calendar dates is before the cycle start date
{% enddocs %}

{% docs fact_payroll_cycles__has_payroll_calendar_issue %}
TRUE if at least one of the payroll calendar checks fails meaning the payroll calendar should fix their dates
{% enddocs %}

{% docs fact_payroll_cycles__is_first_regular_cycle_approved %}
TRUE if the payroll cycle is the first REGULAR cycle with an approval date for the payroll entity
{% enddocs %}

{% docs fact_payroll_cycles__has_rtp_enabled %}
TRUE if the entity has Real Time Payroll (RTP) enabled.
In order to use RTP, each entity needs to be configured and turned on
{% enddocs %}

{% docs fact_payroll_cycles__funding_invoice_issued_date %}
Date when the payroll funding invoice was issued.
{% enddocs %}

{% docs fact_payroll_cycles__funding_invoice_paid_date %}
Date when the payroll funding invoice was paid.
{% enddocs %}

{% docs fact_payroll_cycles__funding_money_received_date %}
Date when the funding payment was received.
{% enddocs %}

{% docs fact_payroll_cycles__employee_paid_date %}
Date when the employee was paid.
{% enddocs %}

{% docs fact_payroll_cycles__days_funding_invoice_issued_to_paid %}
Difference in days between the funding invoice's Issued Date and Paid Date.
{% enddocs %}

{% docs fact_payroll_cycles__days_funding_invoice_paid_to_money_received %}
Difference in days between the funding invoice's Paid Date and Funding Updated Date (date when the money was received).
{% enddocs %}

{% docs fact_payroll_cycles__days_money_received_to_employee_paid %}
Difference in days between Funding Updated Date (date when the money was received) and Payout Package Updated Date (date when the employee was paid).
{% enddocs %}

{% docs fact_payroll_cycles__has_payslip_retrieval_dl %}
TRUE for cycles with payslip retrieval for Deel Local (PAYSPACE)
{% enddocs %}

{% docs fact_payroll_cycles__icp_name %}
Name for the ICP
{% enddocs %}

{% docs fact_payroll_cycles__employments_w_recurring_items %}
Count of cycle employees with recurring payroll items
{% enddocs %}

{% docs fact_payroll_cycles__days_till_expected_payment_receipt_date %}
Number of days between current date and the expected date for payment receipt
{% enddocs %}

{% docs fact_payroll_cycles__organization_id %}
The organization ID of the payroll entity
{% enddocs %}

{% docs fact_payroll_cycles__recurring_items_amount %}
The amount of recurring items per cycle
{% enddocs %}

{% docs fact_payroll_cycles__auto_publish_created_at %}
Creation date of the auto publish settings
{% enddocs %}

{% docs fact_payroll_cycles__auto_published_at %}
Publishing date of the auto publish settings
{% enddocs %}

{% docs fact_payroll_cycles__payment_receipt_datediff %}
Days difference between the actual and expected payment receipt date
{% enddocs %}

{% docs fact_payroll_cycles__total_recurring_items %}
The total of employee recurring items per payroll cycle
{% enddocs %}

{% docs fact_payroll_cycles__has_expenses %}
TRUE identifies if the payroll cycle has expenses as a component of payroll
{% enddocs %}

{% docs fact_payroll_cycles__is_first_parallel_cycle %}
TRUE for the entity's first parallel cycle
{% enddocs %}

{% docs fact_payroll_cycles__is_first_regular_cycle %}
TRUE for the entity's first regular cycle
{% enddocs %}

{% docs fact_payroll_cycles__payment_receipt_date %}
The salary payment receipt date 
{% enddocs %}

{% docs fact_payroll_cycles__is_auto_published %}
TRUE for cycles with auto publish configuration published
{% enddocs %}

{% docs fact_payroll_cycles__payment_receipt_status %}
Categorizes the status of a payment based on the difference between the actual receipt date and the expected payment date, 
or the proximity to the expected date if the payment hasn’t yet been received.
{% enddocs %}

{% docs fact_payroll_cycles__has_active_autopublish_setting %}
TRUE for cycles with ACTIVE auto publish configuration
{% enddocs %}

{% docs fact_payroll_cycles__is_offcycle_automated %}
TRUE if the cycle was generated automatically using the Instant Offcycle feature
{% enddocs %}