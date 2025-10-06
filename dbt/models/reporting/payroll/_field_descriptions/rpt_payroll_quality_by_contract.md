# rpt_payroll_quality_by_contract

{% docs rpt_payroll_quality_by_contract__unique_key %}
Primary key
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__contract_id %}
Numerical contract ID from Deel platform
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__contract_oid %}
Hashed ID for the contract, used on Deel Platform
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__employment_id %}
Reference to employment database
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__employment_payroll_event_id %}
Employment payroll event id
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__g2n_report_id %}
Reference to G2N database
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__payroll_organization_id %}
The organization ID of the entity running the payroll
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__payout_package_id %}
Reference to payout package database
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__payout_request_id %}
Reference to payout request database
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__payroll_event_id %}
Reference to payroll event database
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__payroll_legal_entity_id %}
Reference to entity database
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__payroll_package_id %}
Reference to payroll package database
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__payslip_id %}
Reference to payslips database
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__third_party_id %}
Third party table reference
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__worker_profile_id %}
This is the profile id that corresponds to the contractor_profile_id of the relevant contract.
For eor contracts, this shows the contractor_profile_id of the corresponding employee contract
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__worker_user_id %}
The id associated with one of the users' profiles which can only be associated 
with a single user_id. This id is only used in the back-end of the app
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__base_salary %}
The base salary is the fixed amount of money that an employee earns before any additional compensation, such as bonuses, allowances, or overtime pay, is added
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__contract_payroll_quality %}
The payroll quality by contract
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__contract_type_main %}
Main contract type:
1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
2. EOR
3. GP
4. HRIS
5. PEO
6. CMOD
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__count_deleted_g2n %}
Count number of deleted G2N
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__count_g2n %}
Count number of total G2N
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__count_g2n_after_payroll_published %}
Count number of G2N generated after payroll has been published
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__count_payslips_deleted_after_publishing %}
Count payslips deleted after publishing
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__count_rejected_by_client %}
Count rejections by client
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__count_rejection %}
Count overall rejections
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__cycle_action_state %}
The state of payroll event that is reflected to GP clients
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__cycle_state %}
The state of payroll. It could be OPEN, LOCKED or CLOSED
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__employee_status %}
active - An employee who is currently employed and actively working. No termination or leave status applied
leaver - An employee who has left the company, marked with an end date in the payroll report and no longer included in future payroll cycles
terminated - An employee whose employment has been officially ended by the company. Similar to a leaver but often used to denote a formal termination process and May involve specific procedures and documentation
on_leave - An employee who is temporarily not working due to approved leave. May include various types of leave such as medical, parental, or unpaid leave.
amended - An employee whose payroll details have been modified or corrected. Changes may include salary adjustments, corrections to personal details, etc.
starter - A new employee who has recently joined the company
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__employer_cost %}
Employer total cost is the total expense incurred by the employer for an employee, including the gross salary, employer contributions, and any other additional costs such as bonuses or allowances.
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__experience_type %}
Identifies the type of experience (GP or EOR) these settings refer to
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__funding_amount %}
Funding amount refers to the total sum collected from clients to ensure that Deel can pay employees and cover liabilities on behalf of the client. This is particularly relevant for entities that are Pay through Deel
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__gross_pay %}
Gross pay is the total amount of money an employee earns in a pay period before any deductions are made. It includes the base salary plus any additional earnings such as bonuses, allowances, and other forms of compensation
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__has_customer_contact %}
Boolean field indicates whether the client sent messages about this contract
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__has_embedded_payroll_enabled %}
Boolean flag to identify if the payroll setting has embedded payroll enabled. Embedded payroll is an internal term for US Payroll. More information: https://wiki.deel.network/en/internal/pkb/Embedded-payroll/us-embedded-payroll
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__has_payslip_published_ontime %}
Boolean flag indicates if the contract has payslips published ontime
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__is_soft_gp_enabled %}
Indicates that an entity payroll is processed by a third party
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__last_payslip_status %}
A contract could have multiples payslip for the same cycle, usually multiples rejected and one published payslip. 
This field identify the status of the last payslip for a specific payroll cycle
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__net_pay %}
Net pay, also known as take-home pay, is the amount of money an employee receives after all deductions have been made from the gross pay. These deductions can include taxes, social security contributions, health insurance premiums, and other statutory or voluntary deductions
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__not_paid_through_deel %}
The amount of money an employee receives that is not paid through Deel
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__payroll_organization_name %}
Name of organization of the entity running the payroll
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__paid_through_deel %}
Amount paid through Deel, whe Deel owns the workers payment
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__payment_request_status %}
Payment request status
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__payout_request_amount %}
The payout request amount in local currency
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__payout_request_payment_timeliness %}
'on_time' - when last payment date is the due date
'late' - when the last payment is after the due date
'early' - when the last payment is before the due date
'due_today' - there is no payment date and the due date is today
'overdue' - there is no payment date and the due date is overdue
'due_later' - there is no payment date and the due date is in the future
'missing_due_date_and_not_paid' - there is no payment date and no due date
'missing_due_date_and_paid' - there is a payment date, but no due date
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__payout_request_status %}
The status of the contract payout request
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__payroll_approval_status %}
Payroll approval status
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__payroll_current_version %}
Current version of the same payroll cycle
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__payroll_cycle_reference %}
Payroll cycle name. It consists by the year and the type of payroll: weekly, bi-weekly, monthly, etc
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__payroll_event_type %}
Indicates the type of payroll event
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__payroll_legal_entity_country_code %}
Payroll legal entity country code in alpha-2 format
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__payroll_legal_entity_name %}
Payroll legal entity name
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__payroll_payment_method %}
The entity responsible for paying the payroll, DEEL or the client themselves (SELF)
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__payroll_publishing_status %}
Payroll publishing statue
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__payroll_submission_status %}
Payroll submission status
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__payslip_publishing_status %}
The payslip publishing status can be:
1. missing_calendar: there is no due date for the publication of the payslip in the calendar uploaded for the payroll cycle
2. due_today: the payslip has not been published and the deadline is the current date
3. overdue: the payslip has not been published and the deadline has not been met
4. due_later: the payslip has not been published and the deadline is ahead of the current date
5. on_time: the payslip was published on the expected date
6. early: the payslip was published before the expected date
7. late: the payslip was published after the expected date
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__was_payment_ontime %}
Boolean flag indicates if the contract gets their payment ontime
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__was_rejected %}
Whether the payroll cycle was rejected
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__cycle_end_date %}
Cycle end date. It represents the payroll cycle last day of work to consider for liabilities calculations (salary, wages and other liabilities)
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__cycle_lock_at %}
Payroll event lock date. Once the lock date is reached, no further adjustments or changes can be made to the data for that specific payroll cycle.
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__cycle_start_date %}
Cycle start date. It represents the payroll cycle first day of work to consider for liabilities calculations (salary, wages and other liabilities)
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__expected_pay_date %}
Contract's expected pay date
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__expected_payslips_published_date %}
Deadline for PRM to publish employee payslips
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__last_payslip_created_at %}
A contract could have multiples payslip for the same cycle, usually multiples rejected and one published payslip.
This field shows the payslip creation date for the last payslip for a specific contract and payroll cycle
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__last_payslip_published_at %}
A contract could have multiples payslip for the same cycle, usually multiples rejected and one published payslip.
This field shows the payslip publishing date for the last payslip for a specific contract and payroll cycle
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__last_request_approved_at %}
Last date when the payout request was approved
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__last_request_created_at %}
Last date when the payout request was created. The same payout request can be create multiples times by manual processes
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__last_request_payment_done_at %}
Last date when the payout request was considered concluded.
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__payout_request_due_date %}
Expected date to pay the payout request
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__payroll_event_created_at %}
Date when the payroll cycle was created
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__contract_payroll_quality_v2 %}
This is a work in progress of payroll quality by contract, will replace the current payroll quality framework once it is finalized
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__payroll_accuracy %}
This describe the payroll accuracy of the cycle which is a part of v2 payroll quality by contract
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__payroll_external_timeliness %}
This describe the payroll external timeliness which is a part of v2 payroll quality by contract
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__was_rejected_by_client %}
TRUE if the cycle has any rejection from a client user
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__was_payroll_submission_late_more_than_2days %}
TRUE if the client payroll submission was later than 2 days compared to the expected submission date on the calendar
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__was_payroll_reverted %}
TRUE if the cycle has any payroll revert timestamp
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__has_payslip_reuploaded_after_publishing_date %}
TRUE if the contract in that cycle has any payslip reuploaded after the expected publishing date
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__has_payslip_deleted %}
TRUE if the contract in that cycle has any payslip deleted
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__has_single_liability_uploaded %}
TRUE if the cycle only has one liability report uploaded
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__has_single_g2n_uploaded %}
TRUE if the cycle only has one g2n report uploaded
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__was_payroll_submission_late %}
TRUE if the cycle was submitted after the expected submission date
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__payroll_submission_datediff %}
Date difference from last client submission date to expected submission date
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__payslip_publishing_datediff %}
Date difference from last payslip published date to expected payslip published date
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__ticket_last_solved_or_closed_at %}
The last timestamp of when the support ticket was solved or closed
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__count_liability %}
The distinct count of liability reports uploaded
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__count_liability_packages %}
The distinct count of payroll packages for liability reports uploaded
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__g2n_regen_over_2 %}
TRUE if the cycle has more than two g2n version regenerated
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__has_support_ticket_closed_after_publish %}
TRUE if the employee in cycle has a Zendesk support ticket closed after payslip is already published
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__count_liabilities_content_changed %}
Count the number of liability reports with content changes compared to the previous report.
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__liability_content_changed_2plus %}
TRUE if the count of liabilities reports with content changes is more than 2
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__count_payslips_uploaded_after_publishing_date %}
Count the number of payslips that were uploaded after expected payslip publishing date
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__count_packages_rejected %}
Count the number of payslips packages that were rejected of a specific payroll cycle
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__has_package_rejected %}
TRUE if the count of payslip rejected > 0
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__has_g2n_content_changed_2plus %}
TRUE if the count of g2n content changes > 2
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__count_g2n_content_changed %}
Count number of G2N content changed by looking at employees count, net salaries and liabilities
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__has_termination_completed_ontime %}
TRUE if termination process task in PCC is completed before first payroll published timestamp
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__has_timeoff_completed_ontime %}
TRUE if the timeoff process task in PCC is completed before first payroll published timestamp
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__has_datachange_completed_ontime %}
TRUE if the data changes task in PCC is completed before first payroll published timestamp
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__was_rejected_by_client_2plus %}
TRUE if the payroll cycle was rejected by client >= 2 times
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__has_no_qa_flags_before_publish %}
TRUE if the payroll cycle has no QA flags created before payroll publishing
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__was_payroll_published_ontime %}
TRUE if the payroll cycle last published at is on or before expected payroll published in payroll calendar
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__was_payroll_not_published %}
TRUE if the payroll cycle has no published at timestamp but has at least one submitted cycle before
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__was_payroll_published_late_1day_plus %}
TRUE if the payroll cycle is at least 1 day later than expected payroll published date, and the entity has at least one submitted cycle before
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__last_payroll_published_at %}
Timestamp of the last payroll published of the cycle
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__entity_first_submitted_at %}
Timestamp of the first payroll submission of the entity
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__count_variances_post_approval %}
Count the number of G2N variances on Net Pay that were created post the first payroll approval
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__has_net_pay_variance_post_approval %}
TRUE if the contract has Net Pay G2N variance post the first payroll approval
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__prm_assigned_email %}
The aggregated list of all assigned PRM's emails
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__prm_assigned_name %}
The aggregated list of all assigned PRM's names
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__count_rejection_events %}
Count the nunber of rejection events from payroll event steps
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__was_payroll_cycle_approved %}
TRUE if there is a payroll cycle approval timestamp, FALSE if cycle was never approved
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__cycle_rerun_driver %}
The rerun driver of the entire cycle, if the cycle has a balance split between Client and Deel rerun it will be marked as Neutral
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__was_payroll_published_ontime_check%}
The actual payroll published ontime flag with conditions for final quality evaluation.
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__has_payroll_component_enabled%}
The boolean flagged if the cycle has payroll component enabled or not
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__first_payroll_component_enabled_at%}
The timestamp of the first time the entity is mapped to a payroll component
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__is_sgp_insource_org %}
TRUE to identify metrics related to organization with SGP Insource tag name in admin
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__is_paygroup_org %}
TRUE to identify metrics related to organization with Pay Group tags in admin
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__was_cycle_accurate %}
TRUE if the cycle was accurate in processing:
        no items adjusted on payroll report
        no payslips deleted after publishing
        no rejection by clients
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__count_reruns %}
Count the total number of reruns per cycle
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__rerun_driver %}
The reason why the rerun was excecuted per cycle: Deel, Client or Both.
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__count_items_adjusted_on_payroll_report %}
Count the number of items that were adjusted on the payroll report of the cycle
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__was_payroll_approved_late %}
TRUE if the cycle was approved after the expected approved date
{% enddocs %}

{% docs rpt_payroll_quality_by_contract__has_payslip_published_ontime_justified %}
If the cycle was approved late then the payslips is justified to be ontime even if it was late
{% enddocs %}