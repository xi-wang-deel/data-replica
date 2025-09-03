# int_payslip_enriched

{% docs int_payslip_enriched__contract_id %}
Reference to contract table
{% enddocs %}

{% docs int_payslip_enriched__contract_oid %}
Hashed ID for the contract, used on Deel Platform
{% enddocs %}

{% docs int_payslip_enriched__employee_profile_id %}
Link to profile table for the profile of the employee
{% enddocs %}

{% docs int_payslip_enriched__eor_contract_id %}
Reference to eor contract table
{% enddocs %}

{% docs int_payslip_enriched__global_payroll_details_id %}

{% enddocs %}

{% docs int_payslip_enriched__payroll_event_external_id %}
Referece to payroll event table
{% enddocs %}

{% docs int_payslip_enriched__payroll_package_id %}
Reference to payroll package table
{% enddocs %}

{% docs int_payslip_enriched__payslip_id %}
Table PK
{% enddocs %}

{% docs int_payslip_enriched__publisher_user_id %}
ID of the user who published payslips
{% enddocs %}

{% docs int_payslip_enriched__rejected_by_user_id %}
ID of the user who rejected payslips
{% enddocs %}

{% docs int_payslip_enriched__uploader_user_id %}
ID of the user who uploaded payslips
{% enddocs %}

{% docs int_payslip_enriched__contract_type_main %}
Main contract type:
1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
2. EOR
3. GP
4. HRIS
5. PEO
6. CMOD
{% enddocs %}

{% docs int_payslip_enriched__count_payslip_approver %}
Number of approver per payslip
{% enddocs %}

{% docs int_payslip_enriched__days_till_expected_payslip_publishing %}
Number of days left until payslip is published
{% enddocs %}

{% docs int_payslip_enriched__filename %}
Name of payslip file in admin
{% enddocs %}

{% docs int_payslip_enriched__is_api_integration %}
Identifies whether the integration of payslips between payroll platforms was done via API 
{% enddocs %}

{% docs int_payslip_enriched__list_approver_user_email %}
List of emails from users who have approved the payslip
{% enddocs %}

{% docs int_payslip_enriched__net_pay %}
Net pay is the amount of money an employee takes home after all deductions have been made from the gross pay. 
This includes taxes, social security contributions, and other withholdings.
{% enddocs %}

{% docs int_payslip_enriched__payroll_event_type %}
Indicates the type of payroll event
{% enddocs %}

{% docs int_payslip_enriched__payslip_publishing_datediff %}
Number of days between the expected publishing date of the payslip and the actual publishing date.
A positive result means that the payslip was published ahead of schedule
{% enddocs %}

{% docs int_payslip_enriched__payslip_publishing_status %}
The payslip publishing status can be:
1. missing_calendar: there is no due date for the publication of the payslip in the calendar uploaded for the payroll cycle
2. due_today: the payslip has not been published and the deadline is the current date
3. overdue: the payslip has not been published and the deadline has not been met
4. due_later: the payslip has not been published and the deadline is ahead of the current date
5. on_time: the payslip was published on the expected date
6. early: the payslip was published before the expected date
7. late: the payslip was published after the expected date
{% enddocs %}

{% docs int_payslip_enriched__payslip_status %}
Payslip status. It could be: skipped, pending_approval, approved, published, rejected
{% enddocs %}

{% docs int_payslip_enriched__publisher_user_email %}
E-mail of the person who published the payslip in admin
{% enddocs %}

{% docs int_payslip_enriched__rejected_reason %}
The reason for rejecting payslip
{% enddocs %}

{% docs int_payslip_enriched__rejector_user_email %}
E-mail of the person who rejected the payslip
{% enddocs %}

{% docs int_payslip_enriched__uploader_user_email %}
E-mail of the person who uploaded the payslip
{% enddocs %}

{% docs int_payslip_enriched__cycle_end_date %}
Cycle end date. It represents the payroll cycle last day of work to consider for liabilities calculations (salary, wages and other liabilities)
{% enddocs %}

{% docs int_payslip_enriched__cycle_start_date %}
Cycle start date. It represents the payroll cycle first day of work to consider for liabilities calculations (salary, wages and other liabilities)
{% enddocs %}

{% docs int_payslip_enriched__expected_payslips_published_date %}
Date in the calendar date uploaded. Expected date to publish the payslips to worker 
{% enddocs %}

{% docs int_payslip_enriched__first_bot_approval_at %}
Time stamp of first payslip approval made by a bot/automatically
{% enddocs %}

{% docs int_payslip_enriched__first_manual_approval_at %}
Time stamp of first payslip approval made manually
{% enddocs %}

{% docs int_payslip_enriched__last_bot_approval_at %}
Time stamp of last payslip approval made by a bot/automatically
{% enddocs %}

{% docs int_payslip_enriched__last_manual_approval_at %}
Time stamp of last payslip approval made manually
{% enddocs %}

{% docs int_payslip_enriched__payslip_created_at %}
Payslip created date. It is usually the same value as the uploaded_at field
{% enddocs %}

{% docs int_payslip_enriched__payslip_published_at %}
Date of publication of payslip. When null comes directly from the database, the updated date is taken into account when the status is published
{% enddocs %}

{% docs int_payslip_enriched__payslip_rejected_at %}
Payslip rejection date
{% enddocs %}

{% docs int_payslip_enriched__payslip_updated_at %}
Date on which the payslip record in the data source was last updated
{% enddocs %}

{% docs int_payslip_enriched__payslip_uploaded_at %}
Payslip uploaded date. It is usually the same value as the created_at field
{% enddocs %}

{% docs int_payslip_enriched__is_gross_amount_matched %}
TRUE if the payslip passed gross amount matching in AI approval
{% enddocs %}

{% docs int_payslip_enriched__is_net_payment_matched %}
TRUE if the payslip passed net payment matching in AI approval
{% enddocs %}

{% docs int_payslip_enriched__is_pay_cycle_matched %}
TRUE if the payslip passed pay cycle matching in AI approval
{% enddocs %}

{% docs int_payslip_enriched__first_approver_user_id %}
User ID of the first payslip approver
{% enddocs %}

{% docs int_payslip_enriched__last_approver_user_id %}
User ID of the last payslip approver
{% enddocs %}

{% docs int_payslip_enriched__first_approver_user_email %}
User email of the first payslip approver
{% enddocs %}

{% docs int_payslip_enriched__last_approver_user_email %}
User email of the last payslip approver
{% enddocs %}

{% docs int_payslip_enriched__first_approval_at %}
Time when the payslip was first approved
{% enddocs %}

{% docs int_payslip_enriched__last_approval_at %}
Time when the payslip was last approved
{% enddocs %}

{% docs int_payslip_enriched__client_to_manual_approval_hourdiff %}
The hours difference between client approval and manual approval payslips for a specific payroll version 
{% enddocs %}

{% docs int_payslip_enriched__upload_to_manual_approval_hourdiff %}
The hours difference between payslip upload time and manual approval payslips for a specific payroll version
{% enddocs %}

{% docs int_payslip_enriched__manual_approval_payslip_hours %}
The hours taken to approve manually the payslips following the logic below:
- GP payslips: it is the hours between client approval and manual approval if the first one is not null. If the time diff is negative, it takes the payslip upload time and manual approval time difference
- EOR and PEO payslips: it is the hours between payslip upload time and manual approval time
{% enddocs %}

{% docs int_payslip_enriched__manual_approval_sla_start_at %}
The timestamp when the manual approval for payslips SLA starts. This follows the same logic as the manual_approval_payslip_hours
- GP payslips: If the time diff between client approval and manual approval is negative, it takes the payslip upload time, otherwise it is is the client approval time.
{% enddocs %}

{% docs int_payslip_enriched__payslip_publish_mode %}
Null if the payslip wasn't published
AUTO_PUBLISH if the payslip was published on auto mode
MANUAL if the payslip was published manually
{% enddocs %}