# fact_employee_payroll_cycles

{% docs fact_employee_payroll_cycles__contract_oid %}
"Hashed ID for the contract, used on Deel Platform."
{% enddocs %}

{% docs fact_employee_payroll_cycles__payroll_event_id %}
"payroll event id"
{% enddocs %}

{% docs fact_employee_payroll_cycles__payroll_legal_entity_id %}
"legal entity id"
{% enddocs %}

{% docs fact_employee_payroll_cycles__contract_type_main %}
"Main contract type:
1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
2. EOR
3. GP
4. HRIS
5. PEO"
{% enddocs %}

{% docs fact_employee_payroll_cycles__has_payment_request_completed %}
"boolean field indicated whether the employee has their payment request completed in that payroll cycle"
{% enddocs %}

{% docs fact_employee_payroll_cycles__unique_key %}
""
{% enddocs %}

{% docs fact_employee_payroll_cycles__cycle_end_date %}
"Payroll event/cycle end date"
{% enddocs %}

{% docs fact_employee_payroll_cycles__cycle_start_date %}
"Payroll event/cycle start date"
{% enddocs %}

{% docs fact_employee_payroll_cycles__pay_cycle_due_date %}
"payroll cycle's expected date to have payment requests completed"
{% enddocs %}

{% docs fact_employee_payroll_cycles__payment_request_completed_at %}
"timestamp when the payment request was completed"
{% enddocs %}

{% docs fact_employee_payroll_cycles__payment_request_created_at %}
"timestamp when the payment request was created"
{% enddocs %}

{% docs fact_employee_payroll_cycles__first_payroll_submitted_at %}
"payroll cycle's first payroll submission timestamp"
{% enddocs %}

{% docs fact_employee_payroll_cycles__payment_request_initiated_at %}
"Timestamp to denote when the payment part was initiated by API"
{% enddocs %}

{% docs fact_employee_payroll_cycles__payment_request_execution_date %}
"The date when the payment_request_part should be executed to reach the beneficiary's bank account on time"
{% enddocs %}

{% docs fact_employee_payroll_cycles__payment_request_max_arrival_time %}
"Timestamp to specify max date when the money for this payment request is supposed to reach the beneficiary’s bank account. This is used mostly for filtering and running payroll however it’s NOT used for the actual payment process, so it is NOT guaranteed in any how that the money will actually arrive by this date"
{% enddocs %}

# fact_deel_employment_payroll_cycles

{% docs fact_deel_employment_payroll_cycles__icp_id %}
"FK for ICP database"
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__payroll_calendar_id %}
"FK for calendar database. Identify the payroll calendar configuration"
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__payroll_event_id %}
"Identify the payroll event (cycle)"
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__payroll_legal_entity_id %}
"Identify the entity running the payroll event"
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__payroll_schedule_id %}
""
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__payroll_settings_id %}
"Identify the configuration of the payroll event"
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__cycle_action_state %}
"The state of payroll event that is reflected to GP clients"
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__cycle_state %}
"The state of payroll. It could be OPEN, LOCKED or CLOSED"
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__cycle_type %}
"Indicates the type of payroll event"
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__days_till_expected_payroll_approval %}
"Number of days left from the current date to reach the expected payroll approval date"
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__days_till_expected_payroll_publishing %}
"Number of days left from the current date to reach the expected payroll publishing date"
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__days_till_expected_payroll_submission %}
"Number of days left from the current date to reach the expected payroll submission date"
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__days_till_expected_payslip_published %}
"Number of days left from the current date to reach the expected payslip publishing date"
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__experience_type %}
"Identifies the type of experience (GP or EOR) these settings refer to"
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__hours_between_prm_uploaded_to_published %}
"Number of hours between the date the PRM uploaded the documents and the publication of the payroll"
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__hours_between_published_to_approved %}
"Number of hours between the publication date of the payroll and the payroll approval"
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__hours_between_submitted_to_prm_uploaded %}
"Number of hours between the payroll submission date and the date the PRM uploaded the documents"
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__is_g2n_report_uploaded %}
"TRUE value if a payroll event has uploaded G2N report"
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__is_gl_report_uploaded %}
"TRUE value if a payroll event has uploaded General Ledger report"
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__is_liabilities_report_uploaded %}
"TRUE value if a payroll event has uploaded Liabilities report"
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__is_liability_payment_uploaded %}
"TRUE value if a payroll event has generated Liability Payment package"
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__is_payroll_entity_setting_active %}
""
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__is_salary_payment_uploaded %}
"TRUE value if a payroll event has generated Salary Payment package"
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__is_soft_gp_enabled %}
""
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__payroll_approval_datediff %}
""
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__payroll_approval_status %}
""
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__payroll_cycle_reference %}
""
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__payroll_event_type %}
""
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__payroll_publishing_datediff %}
""
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__payroll_publishing_status %}
""
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__payroll_submission_datediff %}
""
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__payroll_submission_status %}
""
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__payslip_published_datediff %}
""
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__payslip_publishing_status %}
""
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__calendar_updated_at %}
""
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__cycle_end_date %}
""
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__cycle_lock_at %}
""
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__cycle_start_date %}
""
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__expected_pay_date %}
""
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__expected_payment_receipt_date %}
"Deadline for receipt of client funds"
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__expected_payroll_approval_date %}
"Deadline for client to approve payroll package"
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__expected_payroll_funding_date %}
"Deadline for client to fund Deel"
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__expected_payroll_publishing_date %}
"Deadline for PRM to publish payroll package"
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__expected_payroll_submission_date %}
"Deadline for client to submit client payroll report"
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__expected_payslips_published_date %}
"Deadline for PRM to publish employee payslips"
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__first_payroll_approved_at %}
"First date the client approved the payroll event"
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__first_payroll_prm_uploaded_at %}
"First date the PRM uploaded G2N and Payslips files. For offcycle and parallel events the payslips file is not mandatory"
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__first_payroll_published_at %}
"First date the PRM published the payroll package on GP Cycle View"
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__first_payroll_submitted_at %}
"First date the client submitted the payroll report"
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__first_payslip_published_at %}
"After a payroll is closed, this is the first timestamp of when the payslip has been published on entity + cycle level"
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__last_payroll_approved_at %}
"Last date the client approved the payroll event"
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__last_payroll_prm_uploaded_at %}
"Last date the PRM uploaded G2N and Payslips files. For offcyles and parallel events the payslips file is not mandatory"
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__last_payroll_published_at %}
"Last date the PRM  published the payroll package on GP Cycle View"
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__last_payroll_submitted_at %}
"Last date the client submitted the payroll report"
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__last_payslip_published_at %}
"After a payroll is closed, this is the last timestamp of when the payslip has been published on entity + cycle level"
{% enddocs %}

{% docs fact_deel_employment_payroll_cycles__payroll_event_created_at %}
""
{% enddocs %}

# payroll_packages

{% docs payroll_packages__gp_gl_template_id %}
"The template ID used in the GP General Ledger report"
{% enddocs %}

{% docs payroll_packages__icp_id %}
"FK for ICP database"
{% enddocs %}

{% docs payroll_packages__legal_entity_id %}
"Payroll package entity ID"
{% enddocs %}

{% docs payroll_packages__payroll_event_external_id %}
"Payroll package event ID"
{% enddocs %}

{% docs payroll_packages__payroll_package_id %}
"The package ID"
{% enddocs %}

{% docs payroll_packages__payroll_settings_id %}
"The payroll settings ID"
{% enddocs %}

{% docs payroll_packages__uploader_id %}
"Payroll package uploaded ID"
{% enddocs %}

{% docs payroll_packages__country %}
""
{% enddocs %}

{% docs payroll_packages__cycle_type %}
"The frequency with which payroll occurs. It could be WEEKLY, BIWEEKLY, MONTHLY, BIMONTHLY, etc"
{% enddocs %}

{% docs payroll_packages__experience_type %}
"Identifies the type of experience (GP or EOR) these settings refer to"
{% enddocs %}

{% docs payroll_packages__has_embedded_payroll_enabled %}
"Boolean flag to identify if the payroll setting has embedded payroll enabled. Embedded payroll is an internal term for US Payroll. More information: https://wiki.deel.network/en/internal/pkb/Embedded-payroll/us-embedded-payroll"
{% enddocs %}

{% docs payroll_packages__is_correction %}
""
{% enddocs %}

{% docs payroll_packages__is_payroll_entity_setting_active %}
"Indicates is payroll settings active or not"
{% enddocs %}

{% docs payroll_packages__is_soft_gp_enabled %}
"Indicates that an entity payroll is processed by a third party"
{% enddocs %}

{% docs payroll_packages__number_of_employees %}
"Number of employees in the payroll package type payslips and global payslips packages"
{% enddocs %}

{% docs payroll_packages__number_of_payslips %}
"Number of payslips in the payroll package type payslips and global payslips packages"
{% enddocs %}

{% docs payroll_packages__package_type %}
"Payroll package type"
{% enddocs %}

{% docs payroll_packages__payroll_event_external_reference %}
"Payroll cycle reference from the payroll package in the form of payroll type (weekly, monthly, offycle, etc) and payroll cycle date"
{% enddocs %}

{% docs payroll_packages__payroll_event_external_type %}
"Payroll type (weekly, monthly, offycle, etc)"
{% enddocs %}

{% docs payroll_packages__upload_status %}
"Payroll package upload status"
{% enddocs %}

{% docs payroll_packages__created_at %}
"Timestamp to identify when the payroll settings was created"
{% enddocs %}

{% docs payroll_packages__deleted_at %}
"Timestamp of when the payroll package was deleted"
{% enddocs %}

{% docs payroll_packages__first_payroll_approved_at %}
"First date the client approved the payroll event"
{% enddocs %}

{% docs payroll_packages__first_payroll_prm_uploaded_at %}
"First date the PRM uploaded G2N and Payslips files. For offcyles and parallel events the payslips file is not mandatory"
{% enddocs %}

{% docs payroll_packages__first_payroll_published_at %}
"First date the PRM published the payroll package on GP Cycle View"
{% enddocs %}

{% docs payroll_packages__first_payroll_submitted_at %}
"First date the client submitted the payroll report"
{% enddocs %}

{% docs payroll_packages__published_at %}
"Timestamp of when the payroll package was published"
{% enddocs %}

{% docs payroll_packages__updated_at %}
"Timestamp to identify when the payroll settings was last updated"
{% enddocs %}

{% docs payroll_packages__uploaded_at %}
"Timestamp of when the payroll package was uploaded"
{% enddocs %}

{% docs payroll_packages__work_cycle_end_date %}
"Work cycle end date"
{% enddocs %}

{% docs payroll_packages__work_cycle_start_date %}
"Work cycle end date"
{% enddocs %}
