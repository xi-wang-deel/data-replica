# fact_payslips

{% docs fact_payslips__contract_id %}
"Reference to contract table"
{% enddocs %}

{% docs fact_payslips__contract_oid %}
"Hashed ID for the contract, used on Deel Platform"
{% enddocs %}

{% docs fact_payslips__employee_profile_id %}
"Link to profile table for the profile of the employee"
{% enddocs %}

{% docs fact_payslips__eor_contract_id %}
"Reference to eor contract table"
{% enddocs %}

{% docs fact_payslips__global_payroll_details_id %}
""
{% enddocs %}

{% docs fact_payslips__payroll_event_external_id %}
"Referece to payroll event table"
{% enddocs %}

{% docs fact_payslips__payroll_package_id %}
"Reference to payroll package table"
{% enddocs %}

{% docs fact_payslips__payslip_id %}
"Table PK"
{% enddocs %}

{% docs fact_payslips__publisher_user_id %}
"ID of the user who published payslips"
{% enddocs %}

{% docs fact_payslips__rejected_by_user_id %}
"ID of the user who rejected payslips"
{% enddocs %}

{% docs fact_payslips__uploader_user_id %}
"ID of the user who uploaded payslips"
{% enddocs %}

{% docs fact_payslips__contract_type_main %}
"Main contract type:
1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
2. EOR
3. GP
4. HRIS
5. PEO
6. CMOD"
{% enddocs %}

{% docs fact_payslips__count_payslip_approver %}
"Number of approver per payslip"
{% enddocs %}

{% docs fact_payslips__days_till_expected_payslip_publishing %}
"Number of days left until payslip is published"
{% enddocs %}

{% docs fact_payslips__filename %}
"Name of payslip file in admin"
{% enddocs %}

{% docs fact_payslips__is_api_integration %}
"Identifies whether the integration of payslips between payroll platforms was done via API"
{% enddocs %}

{% docs fact_payslips__list_approver_user_email %}
"List of emails from users who have approved the payslip"
{% enddocs %}

{% docs fact_payslips__net_pay %}
"Net pay is the amount of money an employee takes home after all deductions have been made from the gross pay. 
This includes taxes, social security contributions, and other withholdings."
{% enddocs %}

{% docs fact_payslips__payroll_event_type %}
"Indicates the type of payroll event"
{% enddocs %}

{% docs fact_payslips__payslip_publishing_datediff %}
"Number of days between the expected publishing date of the payslip and the actual publishing date.
A positive result means that the payslip was published ahead of schedule"
{% enddocs %}

{% docs fact_payslips__payslip_publishing_status %}
"The payslip publishing status can be:
1. missing_calendar: there is no due date for the publication of the payslip in the calendar uploaded for the payroll cycle
2. due_today: the payslip has not been published and the deadline is the current date
3. overdue: the payslip has not been published and the deadline has not been met
4. due_later: the payslip has not been published and the deadline is ahead of the current date
5. on_time: the payslip was published on the expected date
6. early: the payslip was published before the expected date
7. late: the payslip was published after the expected date"
{% enddocs %}

{% docs fact_payslips__payslip_status %}
"Payslip status. It could be: skipped, pending_approval, approved, published, rejected"
{% enddocs %}

{% docs fact_payslips__publisher_user_email %}
"E-mail of the person who published the payslip in admin"
{% enddocs %}

{% docs fact_payslips__rejected_reason %}
"The reason for rejecting payslip"
{% enddocs %}

{% docs fact_payslips__rejector_user_email %}
"E-mail of the person who rejected the payslip"
{% enddocs %}

{% docs fact_payslips__uploader_user_email %}
"E-mail of the person who uploaded the payslip"
{% enddocs %}

{% docs fact_payslips__cycle_end_date %}
"Cycle end date. It represents the payroll cycle last day of work to consider for liabilities calculations (salary, wages and other liabilities)"
{% enddocs %}

{% docs fact_payslips__cycle_start_date %}
"Cycle start date. It represents the payroll cycle first day of work to consider for liabilities calculations (salary, wages and other liabilities)"
{% enddocs %}

{% docs fact_payslips__expected_payslips_published_date %}
"Date in the calendar date uploaded. Expected date to publish the payslips to worker"
{% enddocs %}

{% docs fact_payslips__first_bot_approval_at %}
"Time stamp of first payslip approval made by a bot/automatically"
{% enddocs %}

{% docs fact_payslips__first_manual_approval_at %}
"Time stamp of first payslip approval made manually"
{% enddocs %}

{% docs fact_payslips__last_bot_approval_at %}
"Time stamp of last payslip approval made by a bot/automatically"
{% enddocs %}

{% docs fact_payslips__last_manual_approval_at %}
"Time stamp of last payslip approval made manually"
{% enddocs %}

{% docs fact_payslips__payslip_created_at %}
"Payslip created date. It is usually the same value as the uploaded_at field"
{% enddocs %}

{% docs fact_payslips__payslip_published_at %}
"Date of publication of payslip. When null comes directly from the database, the updated date is taken into account when the status is published"
{% enddocs %}

{% docs fact_payslips__payslip_rejected_at %}
"Payslip rejection date"
{% enddocs %}

{% docs fact_payslips__payslip_updated_at %}
"Date on which the payslip record in the data source was last updated"
{% enddocs %}

{% docs fact_payslips__payslip_uploaded_at %}
"Payslip uploaded date. It is usually the same value as the created_at field"
{% enddocs %}

