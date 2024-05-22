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
5. PEO
6. CMOD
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

{% docs fact_payroll_cycles__global_ledger_report_id %}
Global Ledger report ID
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

{% docs payroll_packages__customer_deliverable_id %}
FK for customer deliverable table.
{% enddocs %}

{% docs payroll_packages__description %}
Payroll package description created by PRMs
{% enddocs %}

# fact_payslips.sql

{% docs fact_payslips__payslip_type %}
The payslip contract type. Could be EOR, GP, PEO or HRIS
{% enddocs %}

{% docs fact_payslips__payslip_publishing_status %}
The publishing status of payslips comparing the expecting publishing date with the actual published date
{% enddocs %}

{% docs fact_payslips__bot_approved_at %}
The approval date of the payslip when it is approved by the bot. The bot approver has a negative user_id 
{% enddocs %}

{% docs fact_payslips__manual_approved_at %}
The approval date of the payslip when it is approved by a person. The human approver has a positive user_id 
{% enddocs %}

{% docs fact_payslips__last_published_payslip_uploaded_at %}
The last payslip published date for each contract ID 
{% enddocs %}

{% docs fact_payslips__payslip_publishing_datediff %}
Number of days between the expected publishing date and the date it was published. A positive number indicates that it was published before the deadline
{% enddocs %}

{% docs fact_payslips__days_till_expected_payslip_publishing %}
Difference in days between the publishing deadline and the current day
{% enddocs %}

{% docs fact_payslips__count_approver %}
Number of payslip approvers
{% enddocs %}

{% docs fact_payslips__contract_oid %}
Contract OID. FK for multiples tables
{% enddocs %}

{% docs fact_payslips__contract_id %}
Contract ID. FK for multiples tables. It is a coalesce of all types of contract id in the payslip model (eor, gp, hris and peo contract id)
{% enddocs %}

{% docs fact_payslips__is_missing_contract_id %}
TRUE if the payslip ID in data source does not have a contract id 
{% enddocs %}

{% docs fact_payslips__is_deleted_contract_id %}
TRUE if the contract ID of the payslip is an deleted contract in the contract models 
{% enddocs %}

# data_changes_management_logs

{% docs data_changes_management_logs__data_changed_in_table %}
Identify the table name where the data changed
{% enddocs %}

# payroll_qa_flags

{% docs deel_payroll_qa_flags__count_daily_active_gp_contracts %}
Total number of daily active GP contracts from the all_contracts_activity
{% enddocs %}

{% docs deel_payroll_qa_flags__count_daily_active_eor_contracts %}
Total number of daily active EOR contracts from the all_contracts_activity
{% enddocs %}

{% docs deel_payroll_qa_flags__count_weekly_active_gp_contracts %}
Total number of weekly active GP contracts from the all_contracts_activity
{% enddocs %}

{% docs deel_payroll_qa_flags__count_weekly_active_eor_contracts %}
Total number of weekly active EOR contracts from the all_contracts_activity
{% enddocs %}

{% docs deel_payroll_qa_flags__count_monthly_active_gp_contracts %}
Total number of monthly active GP contracts from the all_contracts_activity
{% enddocs %}

{% docs deel_payroll_qa_flags__count_monthly_active_eor_contracts %}
Total number of monthly active EOR contracts from the all_contracts_activity
{% enddocs %}

{% docs deel_payroll_qa_flags__last_change_log_message %}
Message of the last flag status change 
{% enddocs %}

{% docs deel_payroll_qa_flags__change_log_message_list %}
List of all messages from all flag status changes, from the first to the last flag change
{% enddocs %}

{% docs deel_payroll_qa_flags__change_log_message_created_at_list %}
List of the message creation date of all flag status changes, from the first to the last flag change
{% enddocs %}

{% docs deel_payroll_qa_flags__last_change_log_message_created_at %}
Date of creation of the message for the last change to the flag status
{% enddocs %}

# dim_deel_employment_employments

{% docs deel_employment__dim_deel_employment_employments__contract_status %}
Original status in the global_payroll contract
{% enddocs %}

{% docs deel_employment__dim_deel_employment_employments__actual_contract_status %}
Actual contract status depending on payroll events of the employment
{% enddocs %}

{% docs deel_employment__dim_deel_employment_employments__actual_contract_type %}
{% enddocs %}

{% docs deel_employment__dim_deel_employment_employments__eor_pay_day %}
Date (number, day of month) the EOR is paid 
{% enddocs %}

{% docs deel_employment__dim_deel_employment_employments__starter_cycle_start_date %}
Start date of employee's payroll cycle with starter label
{% enddocs %}

{% docs deel_employment__dim_deel_employment_employments__leaver_cycle_start_date %}
Start date of employee's first payroll cycle with leaver label
{% enddocs %}

{% docs deel_employment__dim_deel_employment_employments__first_cycle_generated_start_date %}
Start date of employee's first payroll cycle at deel
{% enddocs %}

{% docs deel_employment__dim_deel_employment_employments__last_cycle_generated_start_date %}
Start date of employee's last generated payroll cycle at deel, including one-off payments after termination
{% enddocs %}

{% docs deel_employment__dim_deel_employment_employments__last_payment_at %}
Last payment date for the contract
{% enddocs %}

{% docs deel_employment__dim_deel_employment_employments__eor_expected_pay_date %}
Expected pay date for eor entity. We take the min() end date from raw here in case there are multiple records
{% enddocs %}

{% docs deel_employment__dim_deel_employment_employments__registered_by_icp_date %}
Date of employee's registered in the ICP system. It can be used as a employee`s onboarding date
{% enddocs %}

{% docs deel_employment__dim_deel_employment_employments__is_registered_by_icp %}
Boolean flag to identify if employee is registered n ICP system
{% enddocs %}

{% docs deel_employment__dim_deel_employment_employments__is_onboarding_integrated_api %}
Boolean flag to identify if the onboarding integration between ICP system and payroll system was done by API/bot 
{% enddocs %}

# dim_deel_employment_entities

{% docs deel_employment__entities__payroll_legal_entity_id %}

{% enddocs %}

{% docs deel_employment__entities__icp_id %}

{% enddocs %}

{% docs deel_employment__entities__organization_id %}

{% enddocs %}

{% docs deel_employment__entities__cycle_type %}

{% enddocs %}

{% docs deel_employment__entities__legal_entity_name %}

{% enddocs %}

{% docs deel_employment__entities__country_code %}

{% enddocs %}

{% docs deel_employment__entities__payment_method %}

{% enddocs %}

{% docs deel_employment__entities__is_payroll_entity_setting_active %}

{% enddocs %}

{% docs deel_employment__entities__is_payroll_entity_active %}

{% enddocs %}

{% docs deel_employment__entities__switched_to_deel_payment_at %}

{% enddocs %}

{% docs deel_employment__entities__updated_at %}

{% enddocs %}

# payroll_settings_and_schedules

{% docs deel_employment__payroll_settings__payroll_settings_id %}
Primary key - unique ID of payroll setting record.
{% enddocs %}

{% docs deel_employment__payroll_settings__icp_id %}
Foreign key - ID of an ICP (in country partner).
{% enddocs %}

{% docs deel_employment__payroll_settings__payroll_legal_entity_id %}
Foreign key - ID of a legal entity responsible for payroll.
{% enddocs %}

{% docs deel_employment__payroll_settings__experience_type %}
Type of contract (i.e. EOR, GP, PEO).
{% enddocs %}

{% docs deel_employment__payroll_settings__cycle_type %}
Type of payment cycle (monthly, bimonthly, biweekly).
{% enddocs %}

{% docs deel_employment__payroll_settings__lock_days_in_month %}
List containing lock days within a month. For cycle types other than monthly, there will be more than one item.
{% enddocs %}

{% docs deel_employment__payroll_settings__pay_days_in_month %}
List containing pay days within a month. For cycle types other than monthly, there will be more than one item.
{% enddocs %}

{% docs deel_employment__payroll_settings__has_embedded_payroll_enabled %}
Flag (T/F) informing if entity has embedded payroll enabled. 
{% enddocs %}

{% docs deel_employment__payroll_settings__is_payroll_entity_setting_active %}
Flag (T/F) informing if given payroll setting is currently active.
{% enddocs %}

{% docs deel_employment__payroll_settings__created_at %}
Timestamp when payroll setting record was created.
{% enddocs %}

{% docs deel_employment__payroll_settings__updated_at %}
Timestamp when payroll setting record was updated.
{% enddocs %}

 # fact_pcc_tasks

{% docs fact_pcc_tasks__payroll_event_id %}
Payroll event id
{% enddocs %}

{% docs fact_pcc_tasks__cycle_end %}
Cycle end date
{% enddocs %}

{% docs fact_pcc_tasks__cycle_start %}
Cycle start date
{% enddocs %}

{% docs fact_pcc_tasks__task_template_id %}
Template id for task
{% enddocs %}

{% docs fact_pcc_tasks__assigned_to %}
User id of the Deel employee that task was assigned to
{% enddocs %}

{% docs fact_pcc_tasks__completed_by %}
User id of the Deel employee that completed the task
{% enddocs %}

{% docs fact_pcc_tasks__completed_by_name %}
Name of the Deel employee who completed the task
{% enddocs %}

{% docs fact_pcc_tasks__completed_by_title %}
Job title of the Deel employee who completed the task
{% enddocs %}

{% docs fact_pcc_tasks__department %}
Department of the Deel employee who completed the task
{% enddocs %}

{% docs fact_pcc_tasks__group_name %}
Group name of the task
{% enddocs %}

{% docs fact_pcc_tasks__phase_done %}
Boolean field indicates whether the phase is completed
{% enddocs %}

{% docs fact_pcc_tasks__phase_name %}
Name of the task's phase
{% enddocs %}

{% docs fact_pcc_tasks__phase_order %}
Order of the phase
{% enddocs %}

{% docs fact_pcc_tasks__phase_started %}
Phase started timestamp
{% enddocs %}

{% docs fact_pcc_tasks__task_name %}
Name of the task
{% enddocs %}

{% docs fact_pcc_tasks__task_order %}
Order of the task in payroll workflow
{% enddocs %}

{% docs fact_pcc_tasks__task_state %}
State of the task
{% enddocs %}

{% docs fact_pcc_tasks__task_created_at %}
Timestamp the task was created at
{% enddocs %}

{% docs fact_pcc_tasks__task_completed_at %}
Timestamp the task was completed at
{% enddocs %}

{% docs fact_pcc_tasks__task_due_at %}
Due date of the task
{% enddocs %}

{% docs fact_pcc_tasks__task_started_at %}
Timestamp the task was started at
{% enddocs %}

{% docs fact_pcc_tasks__action_source %}
Source of the action, should be PCC meaning Payroll Control Center
{% enddocs %}

{% docs fact_pcc_tasks__completed_by_email %}
Email of the user who completed the task
{% enddocs %}

{% docs fact_pcc_tasks__is_prm_active_now %}
Boolean indicates whether the prm is current active at Deel
{% enddocs %}


# dim_prm_cfm_countries

{% docs dim_prm_cfm_countries__unique_key %}
"Table PK. It is the concatenation of country code, manager type, deel work email and ingested date"
{% enddocs %}

{% docs dim_prm_cfm_countries__deel_profile_id %}
"Deel Profile ID"
{% enddocs %}

{% docs dim_prm_cfm_countries__country_code %}
"2 letter country code. It is the country the PRM and CFM are assigned to"
{% enddocs %}

{% docs dim_prm_cfm_countries__country_name %}
"Country name, string literal. It is the country the PRM and CFM are assigned to"
{% enddocs %}

{% docs dim_prm_cfm_countries__deel_work_email %}
"PRM and CFMs deel e-mail"
{% enddocs %}

{% docs dim_prm_cfm_countries__is_employee_active_now %}
"TRUE if the deel employee is active. To be active the employee should not have an end date record"
{% enddocs %}

{% docs dim_prm_cfm_countries__manager_type %}
"Identify if the deel employee is or it is working as PRM, PRM backup or CFM for the country"
{% enddocs %}

{% docs dim_prm_cfm_countries__name %}
"Deel employee name"
{% enddocs %}

{% docs dim_prm_cfm_countries__ingested_date %}
"Date when the data is ingested from the Gsheets datasource"
{% enddocs %}

{% docs dim_prm_cfm_countries__employee_end_date %}
"Deel employee end date"
{% enddocs %}

{% docs dim_prm_cfm_countries__employee_start_date %}
"Deel employee start date"
{% enddocs %}

# gross_to_net_payroll_reports

{% docs gross_to_net_payroll_reports__client_legal_entity_id %}
Legal Entity ID
{% enddocs %}

{% docs gross_to_net_payroll_reports__g2n_report_id %}
Reference to G2NReport parent
{% enddocs %}

{% docs gross_to_net_payroll_reports__icp_country_id %}
ICP Country ID
{% enddocs %}

{% docs gross_to_net_payroll_reports__payroll_event_external_id %}
ID of payroll cycle
{% enddocs %}

{% docs gross_to_net_payroll_reports__updater_id %}
G2N updater ID
{% enddocs %}

{% docs gross_to_net_payroll_reports__g2n_contracts_discrepancies %}
number of contracts with discrepancy comparing with payroll client report
{% enddocs %}

{% docs gross_to_net_payroll_reports__has_blocking_errors %}
whether it encountered blocking errors during the G2N report generation
{% enddocs %}

{% docs gross_to_net_payroll_reports__liabilities %}
g2n liability value
{% enddocs %}

{% docs gross_to_net_payroll_reports__net_salaries %}
g2n net salary value
{% enddocs %}

{% docs gross_to_net_payroll_reports__number_of_errors %}
count the number of errors that occurred during the G2N report generation
{% enddocs %}

{% docs gross_to_net_payroll_reports__number_of_validations %}
count the number of validation items that occurred during the G2N report generation
{% enddocs %}

{% docs gross_to_net_payroll_reports__employer_cost %}
g2n total cost
{% enddocs %}

{% docs gross_to_net_payroll_reports__g2n_total_employees %}
number of contracts in g2n report
{% enddocs %}

{% docs gross_to_net_payroll_reports__total_paid_through_deel %}
total value paid through deel
{% enddocs %}

{% docs gross_to_net_payroll_reports__work_cycle_end %}
payroll cycle end date
{% enddocs %}

{% docs gross_to_net_payroll_reports__work_cycle_start %}
payroll cycle start date
{% enddocs %}

{% docs gross_to_net_payroll_reports__g2n_created_at %}
creation date of the g2n validation record
{% enddocs %}

{% docs gross_to_net_payroll_reports__g2n_deleted_at %}
deleted timestamp for g2n report record
{% enddocs %}

{% docs gross_to_net_payroll_reports__pay_date %}
expected pay date from the calendar
{% enddocs %}

{% docs gross_to_net_payroll_reports__g2n_updated_at %}
last time when the g2n report record was updated
{% enddocs %}

# fact_employee_payroll_taxes

{% docs fact_employee_payroll_taxes__adjusted_payroll_id %}
Payroll event id of the original payroll cycle that the adjustment was made for, null if the tax paid wasn't an adjustment
{% enddocs %}

{% docs fact_employee_payroll_taxes__contract_oid %}
Contract oid of the employee who associate with the tax
{% enddocs %}

{% docs fact_employee_payroll_taxes__payroll_event_id %}
payroll event id of the cycle that tax was paid in
{% enddocs %}

{% docs fact_employee_payroll_taxes__payroll_legal_entity_id %}
Legal entity id of the employee
{% enddocs %}

{% docs fact_employee_payroll_taxes__employee_name %}
Name of the employee associated with the tax
{% enddocs %}

{% docs fact_employee_payroll_taxes__gross_wages %}
The gross wage of the employee
{% enddocs %}

{% docs fact_employee_payroll_taxes__subject_wages_without_limit %}
""
{% enddocs %}

{% docs fact_employee_payroll_taxes__tax_amount %}
Tax amount of the adjustment item
{% enddocs %}

{% docs fact_employee_payroll_taxes__tax_code %}
Code name of the tax
{% enddocs %}

{% docs fact_employee_payroll_taxes__tax_name %}
Name of the tax
{% enddocs %}

{% docs fact_employee_payroll_taxes__tax_type %}
Type of the tax (e.g, EE vs ER)
{% enddocs %}

{% docs fact_employee_payroll_taxes__taxable_wages %}
""
{% enddocs %}

{% docs fact_employee_payroll_taxes__tax_created_at %}
Tax created at timestamp
{% enddocs %}

{% docs fact_employee_payroll_taxes__tax_updated_at %}
Tax updated at timestamp
{% enddocs %}

{% docs fact_employee_payroll_taxes__unique_key %}
Unique key/primary key of the table
{% enddocs %}
# dim_third_parties

{% docs dim_third_parties__external_method_id %}
Payment method reference to payment service
{% enddocs %}

{% docs dim_third_parties__legal_entity_id %}
Entity ID with third party exception
{% enddocs %}

{% docs dim_third_parties__third_party_id %}
Third Party ID
{% enddocs %}

{% docs dim_third_parties__default_payer %}
""
{% enddocs %}

{% docs dim_third_parties__remittance_cadence %}
Remittance cadence of third party
{% enddocs %}

{% docs dim_third_parties__remittance_cadence_description %}
Description of remittance cadence when user choose the Other option
{% enddocs %}

{% docs dim_third_parties__third_party_country %}
Country of third party
{% enddocs %}

{% docs dim_third_parties__third_party_label %}
The client facing name of the third party
{% enddocs %}

{% docs dim_third_parties__third_party_name %}
Name of third party
{% enddocs %}

{% docs dim_third_parties__third_party_type %}
""
{% enddocs %}

{% docs dim_third_parties__unique_key %}
Table PK. It is the concat of third party id and entity id
{% enddocs %}

{% docs dim_third_parties__created_at %}
Creation date of the third party record
{% enddocs %}

{% docs dim_third_parties__updated_at %}
Last updated time for the third party record
{% enddocs %}

{% docs dim_third_parties__bank_country_code %}
Country code of the bank. It is registered as alpha2 country code.
{% enddocs %}

{% docs dim_third_parties__bank_name %}
Name of the bank.
{% enddocs %}

{% docs dim_third_parties__currency %}
Currency code of the transfer. It is registered in three letters format.
{% enddocs %}

{% docs dim_third_parties__swift_bic %}
Bank SWIFT BIC code.
{% enddocs %}

{% docs dim_third_parties__iban %}
Bank IBAN code.
{% enddocs %}

{% docs dim_third_parties__address_line_1 %}
First address line of entity the method belongs to
{% enddocs %}

{% docs dim_third_parties__address_line_2 %}
Second address line of entity the method belongs to
{% enddocs %}

{% docs dim_third_parties__city %}
City of entity the method belongs to
{% enddocs %}

{% docs dim_third_parties__country_code %}
Country code of lead. It is registered as alpha2 country code.
{% enddocs %}

{% docs dim_third_parties__full_name %}
Full name of entity the method belongs to
{% enddocs %}

{% docs dim_third_parties__original_name %}
Original name of entity the method belongs to
{% enddocs %}

{% docs dim_third_parties__postal_code %}
Postal code of entity the method belongs to
{% enddocs %}

{% docs dim_third_parties__province_state %}
Province state of entity the method belongs to
{% enddocs %}

# fact_prm_pcc_activity

{% docs fact_prm_pcc_activity__task_template_id %}
The id of the task, indicate which type of tasks is it
{% enddocs %}

{% docs fact_prm_pcc_activity__task_unique_id %}
The unique id of each task
{% enddocs %}

{% docs fact_prm_pcc_activity__action_source %}
The source of the action, e,g, PCC.
{% enddocs %}

{% docs fact_prm_pcc_activity__completed_by %}
The profile id of the PRM who completed the task
{% enddocs %}

{% docs fact_prm_pcc_activity__completed_by_email %}
The email of the PRM who completed the task
{% enddocs %}

{% docs fact_prm_pcc_activity__completed_by_name %}
The name of the PRM who completed the task
{% enddocs %}

{% docs fact_prm_pcc_activity__date %}
""
{% enddocs %}

{% docs fact_prm_pcc_activity__task_name %}
The name of the task
{% enddocs %}

{% docs fact_prm_pcc_activity__unique_key %}
The primary key/unique key of the table
{% enddocs %}

{% docs fact_prm_pcc_activity__task_completed_at %}
Task completed at timestamp
{% enddocs %}

{% docs fact_prm_pcc_activity__task_due_at %}
Task due date
{% enddocs %}

# fact_g2n_report_item_variances

{% docs fact_g2n_report_item_variances__contract_id %}
Contract ID of the g2n report items variance
{% enddocs %}

{% docs fact_g2n_report_item_variances__g2n_report_item_id %}
G2n report item id of the variance
{% enddocs %}

{% docs fact_g2n_report_item_variances__g2n_report_item_variance_id %}
The ID of the variance
{% enddocs %}

{% docs fact_g2n_report_item_variances__g2n_report_item_variance_reason_id %}
Id of the variance reason
{% enddocs %}

{% docs fact_g2n_report_item_variances__last_g2n_report_item_id %}
Last g2n report item id
{% enddocs %}

{% docs fact_g2n_report_item_variances__payroll_event_id %}
Payroll event id
{% enddocs %}

{% docs fact_g2n_report_item_variances__payroll_report_column_id %}
Payroll report column id
{% enddocs %}

{% docs fact_g2n_report_item_variances__has_custom_note %}
Boolean indicates whether the variance has custom note
{% enddocs %}

{% docs fact_g2n_report_item_variances__last_variance_value %}
Last variance value
{% enddocs %}

{% docs fact_g2n_report_item_variances__unique_key %}
PK of the table
{% enddocs %}

{% docs fact_g2n_report_item_variances__variance_category %}
Variance's category
{% enddocs %}

{% docs fact_g2n_report_item_variances__variance_difference %}
Variance difference in value between original and last value
{% enddocs %}

{% docs fact_g2n_report_item_variances__variance_label %}
Variance's label
{% enddocs %}

{% docs fact_g2n_report_item_variances__variance_percentual_difference %}
Variance percentual difference
{% enddocs %}

{% docs fact_g2n_report_item_variances__variance_reason_default_note %}
Variance reason default note
{% enddocs %}

{% docs fact_g2n_report_item_variances__is_variance_reason_active %}
Boolean indicates whether the variance reason is active
{% enddocs %}

{% docs fact_g2n_report_item_variances__variance_reason_title %}
Title of the variance's reason
{% enddocs %}

{% docs fact_g2n_report_item_variances__variance_status %}
Status of the variance
{% enddocs %}

{% docs fact_g2n_report_item_variances__variance_subcategory %}
Subcategory of the variance
{% enddocs %}

{% docs fact_g2n_report_item_variances__variance_value %}
Value of the variance
{% enddocs %}

{% docs fact_g2n_report_item_variances__variance_created_at %}
Variance created at timestamp
{% enddocs %}

{% docs fact_g2n_report_item_variances__variance_reason_created_at %}
Variance's reason created at timestamp
{% enddocs %}

{% docs fact_g2n_report_item_variances__variance_updated_at %}
Variance's updated at timestamp
{% enddocs %}

{% docs fact_g2n_report_item_variances__is_automated_explanation %}
Variance has been explained automatically
{% enddocs %}

{% docs fact_g2n_report_item_variances__confidence %}
Confidence of the model for automated explanations
{% enddocs %}

{% docs fact_g2n_report_item_variances__variance_automated_reason_created_at %}
Creation date of the automated explanation
{% enddocs %}

{% docs fact_g2n_report_item_variances__has_auto_prepopulated_reason %}
Auto explanation has been proposed for the variance
{% enddocs %}

{% docs fact_g2n_report_item_variances__variance_explanation_created_at %}
Explanation (non automated) creation date 
{% enddocs %}

# dim_payroll_entities

{% docs dim_payroll_entities__icp_id %}
FK for ICP database
{% enddocs %}

{% docs dim_payroll_entities__organization_id %}
FK for organization model
{% enddocs %}

{% docs dim_payroll_entities__payroll_legal_entity_id %}
Entity ID identification. Fk for entity model
{% enddocs %}

{% docs dim_payroll_entities__country_code %}
Entity country code, alpha-2 format
{% enddocs %}

{% docs dim_payroll_entities__cycle_type %}
The frequency with which payroll occurs. It could be WEEKLY, BIWEEKLY, MONTHLY, BIMONTHLY, etc
{% enddocs %}

{% docs dim_payroll_entities__is_gp_expenses_enabled %}
TRUE if gp expenses is enabled for gp entities
{% enddocs %}

{% docs dim_payroll_entities__is_payroll_entity_active %}
TRUE if the entity has a payroll cycle created
{% enddocs %}

{% docs dim_payroll_entities__is_payroll_entity_setting_active %}
TRUE if entity has a payroll settings active
{% enddocs %}

{% docs dim_payroll_entities__legal_entity_name %}
Entity name
{% enddocs %}

{% docs dim_payroll_entities__payment_method %}
Payment method for the entity last payroll cycle. The payment method can be changed with each payroll run 
{% enddocs %}

{% docs dim_payroll_entities__created_at %}
Entity creation timestamp
{% enddocs %}

{% docs dim_payroll_entities__switched_to_deel_payment_date %}
Date of payment switch from SELF to DEEL
{% enddocs %}

{% docs dim_payroll_entities__updated_at %}
Date on which the entity's information was last updated
{% enddocs %}

# fact_g2n_generation

{% docs fact_g2n_generation__async_task_id %}
Table PK. Identify the task to generate a Deel G2N
{% enddocs %}

{% docs fact_g2n_generation__payroll_event_id %}
Reference to payroll events
{% enddocs %}

{% docs fact_g2n_generation__g2n_generation_description %}
User friendly description of an individual attempt to generate a Deel G2N
{% enddocs %}

{% docs fact_g2n_generation__g2n_generation_status %}
The status of the attempt to generate the Deel G2N
{% enddocs %}

{% docs fact_g2n_generation__is_last_g2n_generation_in_cycle %}
TRUE if the attempt is the most recent for each payroll cycle
{% enddocs %}

{% docs fact_g2n_generation__g2n_generation_ended_at %}
The time the Deel G2N generation task started executing, can be used to track the time it took to complete the task
{% enddocs %}

{% docs fact_g2n_generation__g2n_generation_started_at %}
The time the Deel G2N generation task finished executing, can be used to track the time it took to complete the task
{% enddocs %}

# fact_payroll_features_adoption

{% docs fact_payroll_features_adoption__adoption_metric_name %}
Name of the metric shown in the adoption_rate column 
{% enddocs %}

{% docs fact_payroll_features_adoption__adoption_rate %}
Value of the adoption metric shown in adoption_metric_name column
{% enddocs %}

{% docs fact_payroll_features_adoption__adoption_rate_denominator %}
Denominator value used in adoption_rate calculation
{% enddocs %}

{% docs fact_payroll_features_adoption__adoption_rate_numerator %}
Numerator value used in adoption_rate calculation
{% enddocs %}

{% docs fact_payroll_features_adoption__count_active_gp_entities %}
Number of active gp entities per day. Active GP entities means the GP entity is running a global payroll cycle in the selected day.
Last day show the actual number of active GP entities.
{% enddocs %}

{% docs fact_payroll_features_adoption__cum_template_gp_entities %}
Cumulative number of gp entities with at least one payroll report template created. Feature name: Payroll report item template
{% enddocs %}

{% docs fact_payroll_features_adoption__date %}
The date value (calendar date)
{% enddocs %}

{% docs fact_payroll_features_adoption__feature_name %}
Name of the feature
{% enddocs %}

{% docs fact_payroll_features_adoption__feature_users %}
Users who are affected by the feature. They can be external users, e.g. customers, or internal users, e.g. PRMs
{% enddocs %}

{% docs fact_payroll_features_adoption__is_last_day_month %}
TRUE if the date is the last day of the respective month
{% enddocs %}

{% docs fact_payroll_features_adoption__is_last_day_quarter %}
TRUE if the date is the last day of the respective quarter
{% enddocs %}

{% docs fact_payroll_features_adoption__is_last_day_week %}
TRUE if the date is the last day of the respective week
{% enddocs %}

{% docs fact_payroll_features_adoption__is_last_day_year %}
TRUE if the date is the last day of the respective year
{% enddocs %}

{% docs fact_payroll_features_adoption__unique_key %}
Table PK. Concat of date and feature name
{% enddocs %}

# dim_payroll_report_columns

{% docs dim_payroll_report_columns__payroll_legal_entity_id %}
Reference to legal entity model
{% enddocs %}

{% docs dim_payroll_report_columns__payroll_report_column_id %}
Table PK
{% enddocs %}

{% docs dim_payroll_report_columns__appears_on_g2n %}
Whether this column can appear on G2N or not
{% enddocs %}

{% docs dim_payroll_report_columns__can_be_recurring %}
Indicates can item be recurring
{% enddocs %}

{% docs dim_payroll_report_columns__client_payroll_report_label %}
Will replace label on client report if provided
{% enddocs %}

{% docs dim_payroll_report_columns__countries %}
""
{% enddocs %}

{% docs dim_payroll_report_columns__description %}
Item description
{% enddocs %}

{% docs dim_payroll_report_columns__employer_cost_type %}
Embedded Payroll Funding Breakdown Employer Cost Type
{% enddocs %}

{% docs dim_payroll_report_columns__is_added_to_employer_cost %}
""
{% enddocs %}

{% docs dim_payroll_report_columns__is_adjustable %}
Whether this column is adjustable or not
{% enddocs %}

{% docs dim_payroll_report_columns__is_client_enabled %}
Specify if adjustment can be requested by client for off-cycle payment
{% enddocs %}

{% docs dim_payroll_report_columns__is_deel_enabled %}
Specify if adjustment can be enabled by deel-admin for off-cycle payment
{% enddocs %}

{% docs dim_payroll_report_columns__is_global %}
Whether this column is system generated or not
{% enddocs %}

{% docs dim_payroll_report_columns__is_included_in_g2n_report %}
Indicates if column should be included in the Deel G2N report file
{% enddocs %}

{% docs dim_payroll_report_columns__is_supported_in_payroll_report %}
""
{% enddocs %}

{% docs dim_payroll_report_columns__item_order %}
Item order in report hierarchy
{% enddocs %}

{% docs dim_payroll_report_columns__label %}
""
{% enddocs %}

{% docs dim_payroll_report_columns__system_name %}
""
{% enddocs %}

{% docs dim_payroll_report_columns__tooltip %}
""
{% enddocs %}

{% docs dim_payroll_report_columns__type %}
Report type
{% enddocs %}

{% docs dim_payroll_report_columns__unit_of_measure %}
Unit measure of the payroll report column
{% enddocs %}

{% docs dim_payroll_report_columns__created_at %}
Payroll report column creation date
{% enddocs %}

{% docs dim_payroll_report_columns__updated_at %}
Payroll report column last update date
{% enddocs %}

# fact_employee_us_saving_contributions

{% docs fact_employee_us_saving_contributions__unique_key %}
Primary key
{% enddocs %}

{% docs fact_employee_us_saving_contributions__employee_id %}
Employee id
{% enddocs %}

{% docs fact_employee_us_saving_contributions__employment_id %}
Employment id
{% enddocs %}

{% docs fact_employee_us_saving_contributions__employment_payroll_event_id %}
Employment payroll event id
{% enddocs %}

{% docs fact_employee_us_saving_contributions__legal_entity_id %}
Legal entity id
{% enddocs %}

{% docs fact_employee_us_saving_contributions__payroll_event_id %}
Payroll event id
{% enddocs %}

{% docs fact_employee_us_saving_contributions__employee_name %}
Employee name
{% enddocs %}

{% docs fact_employee_us_saving_contributions__input_value %}
Input value
{% enddocs %}

{% docs fact_employee_us_saving_contributions__item_type %}
Item template type
{% enddocs %}

{% docs fact_employee_us_saving_contributions__input_unit_of_measure %}
input unit of measure, e.g, currency or percentage
{% enddocs %}

{% docs fact_employee_us_saving_contributions__input_payroll_report_column_id %}
Input payroll report column id
{% enddocs %}

{% docs fact_employee_us_saving_contributions__label %}
Item label
{% enddocs %}

{% docs fact_employee_us_saving_contributions__output_value %}
Output value
{% enddocs %}
