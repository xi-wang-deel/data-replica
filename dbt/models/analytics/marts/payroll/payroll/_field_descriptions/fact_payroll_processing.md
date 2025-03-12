# fact_payroll_processing

{% docs fact_payroll_processing__unique_key %}
Table UK. It is the concatenation of contract OID and payroll event ID
{% enddocs %}

{% docs fact_payroll_processing__contract_id %}
Numerical contract ID from Deel platform
{% enddocs %}

{% docs fact_payroll_processing__contract_oid %}
Hashed ID for the contract, used on Deel Platform
{% enddocs %}

{% docs fact_payroll_processing__employment_id %}
Reference to employment database
{% enddocs %}

{% docs fact_payroll_processing__employment_payroll_event_id %}
Primary key
{% enddocs %}

{% docs fact_payroll_processing__g2n_report_id %}
Reference to G2N database
{% enddocs %}

{% docs fact_payroll_processing__payroll_organization_id %}
The organization ID of the entity running the payroll
{% enddocs %}

{% docs fact_payroll_processing__payout_package_id %}
Reference to payout package database
{% enddocs %}

{% docs fact_payroll_processing__payout_request_id %}
Reference to payout request database
{% enddocs %}

{% docs fact_payroll_processing__payroll_event_id %}
Reference to payroll event database
{% enddocs %}

{% docs fact_payroll_processing__payroll_legal_entity_id %}
Reference to entity database
{% enddocs %}

{% docs fact_payroll_processing__payroll_package_id %}
Reference to payroll package database
{% enddocs %}

{% docs fact_payroll_processing__payslip_id %}
Reference to payslips database
{% enddocs %}

{% docs fact_payroll_processing__third_party_id %}
Third party table reference
{% enddocs %}

{% docs fact_payroll_processing__worker_profile_id %}
This is the profile id that corresponds to the contractor_profile_id of the relevant contract.
For eor contracts, this shows the contractor_profile_id of the corresponding employee contract
{% enddocs %}

{% docs fact_payroll_processing__worker_user_id %}
The id associated with one of the users' profiles which can only be associated 
with a single user_id. This id is only used in the back-end of the app
{% enddocs %}

{% docs fact_payroll_processing__base_salary %}
The base salary is the fixed amount of money that an employee earns before any additional compensation, such as bonuses, allowances, or overtime pay, is added
{% enddocs %}

{% docs fact_payroll_processing__contract_type_main %}
Main contract type:
1. IC: Pay as you go or Fixed-term or Milestone (shielded contracts are also included)
2. EOR
3. GP
4. HRIS
5. PEO
6. CMOD
{% enddocs %}

{% docs fact_payroll_processing__cycle_action_state %}
The state of payroll event that is reflected to GP clients
{% enddocs %}

{% docs fact_payroll_processing__cycle_state %}
The state of payroll. It could be OPEN, LOCKED or CLOSED
{% enddocs %}

{% docs fact_payroll_processing__employee_status %}
active - An employee who is currently employed and actively working. No termination or leave status applied
leaver - An employee who has left the company, marked with an end date in the payroll report and no longer included in future payroll cycles
terminated - An employee whose employment has been officially ended by the company. Similar to a leaver but often used to denote a formal termination process and May involve specific procedures and documentation
on_leave - An employee who is temporarily not working due to approved leave. May include various types of leave such as medical, parental, or unpaid leave.
amended - An employee whose payroll details have been modified or corrected. Changes may include salary adjustments, corrections to personal details, etc.
starter - A new employee who has recently joined the company
{% enddocs %}

{% docs fact_payroll_processing__employer_cost %}
Employer total cost is the total expense incurred by the employer for an employee, including the gross salary, employer contributions, and any other additional costs such as bonuses or allowances.
{% enddocs %}

{% docs fact_payroll_processing__experience_type %}
Identifies the type of experience (GP or EOR) these settings refer to
{% enddocs %}

{% docs fact_payroll_processing__funding_amount %}
Funding amount refers to the total sum collected from clients to ensure that Deel can pay employees and cover liabilities on behalf of the client. This is particularly relevant for entities that are Pay through Deel"
{% enddocs %}

{% docs fact_payroll_processing__gross_pay %}
Gross pay is the total amount of money an employee earns in a pay period before any deductions are made. It includes the base salary plus any additional earnings such as bonuses, allowances, and other forms of compensation 
{% enddocs %}

{% docs fact_payroll_processing__has_embedded_payroll_enabled %}
"Boolean flag to identify if the payroll setting has embedded payroll enabled. Embedded payroll is an internal term for US Payroll. More information: https://wiki.deel.network/en/internal/pkb/Embedded-payroll/us-embedded-payroll"
{% enddocs %}

{% docs fact_payroll_processing__has_g2n_blocking_errors %}
TRUE if the g2n report has at least one blocking error
{% enddocs %}

{% docs fact_payroll_processing__is_payslip_published_on_time %}
TRUE if the payslip on time (in the expected day) or early (before the expected day)
{% enddocs %}

{% docs fact_payroll_processing__is_soft_gp_enabled %}
Indicates that an entity payroll is processed by a third party
{% enddocs %}

{% docs fact_payroll_processing__last_payslip_status %}
A contract could have multiples payslip for the same cycle, usually multiples rejected and one published payslip. 
This field identify the status of the last payslip for a specific payroll cycle
{% enddocs %}

{% docs fact_payroll_processing__net_pay %}
Net pay, also known as take-home pay, is the amount of money an employee receives after all deductions have been made from the gross pay. These deductions can include taxes, social security contributions, health insurance premiums, and other statutory or voluntary deductions
{% enddocs %}

{% docs fact_payroll_processing__not_paid_through_deel %}
""
{% enddocs %}

{% docs fact_payroll_processing__payroll_organization_name %}
Name of organization of the entity running the payroll
{% enddocs %}

{% docs fact_payroll_processing__paid_through_deel %}
Amount paid through Deel, whe Deel owns the workers payment
{% enddocs %}

{% docs fact_payroll_processing__payout_request_amount %}
The payout request amount in local currency
{% enddocs %}

{% docs fact_payroll_processing__payout_request_payment_timeliness %}
'on_time' - when last payment date is the due date
'late' - when the last payment is after the due date
'early' - when the last payment is before the due date
'due_today' - there is no payment date and the due date is today
'overdue' - there is no payment date and the due date is overdue
'due_later' - there is no payment date and the due date is in the future
'missing_due_date_and_not_paid' - there is no payment date and no due date
'missing_due_date_and_paid' - there is a payment date, but no due date
{% enddocs %}

{% docs fact_payroll_processing__payout_request_status %}
The status of the contract payout request
{% enddocs %}

{% docs fact_payroll_processing__payroll_current_version %}
Current version of the same payroll cycle
{% enddocs %}

{% docs fact_payroll_processing__payroll_cycle_reference %}
Payroll cycle name. It consists by the year and the type of payroll: weekly, bi-weekly, monthly, etc
{% enddocs %}

{% docs fact_payroll_processing__payroll_event_type %}
Indicates the type of payroll event
{% enddocs %}

{% docs fact_payroll_processing__payroll_legal_entity_country_code %}
Payroll legal entity country code in alpha-2 format
{% enddocs %}

{% docs fact_payroll_processing__payroll_legal_entity_name %}
Payroll legal entity name
{% enddocs %}

{% docs fact_payroll_processing__payroll_payment_method %}
The entity responsible for paying the payroll, DEEL or the client themselves (SELF)
{% enddocs %}

{% docs fact_payroll_processing__cycle_end_date %}
Cycle end date. It represents the payroll cycle last day of work to consider for liabilities calculations (salary, wages and other liabilities)
{% enddocs %}

{% docs fact_payroll_processing__cycle_lock_at %}
Payroll event lock date. Once the lock date is reached, no further adjustments or changes can be made to the data for that specific payroll cycle.
{% enddocs %}

{% docs fact_payroll_processing__cycle_start_date %}
Cycle start date. It represents the payroll cycle first day of work to consider for liabilities calculations (salary, wages and other liabilities)
{% enddocs %}

{% docs fact_payroll_processing__expected_payslips_published_date %}
Deadline for PRM to publish employee payslips
{% enddocs %}

{% docs fact_payroll_processing__last_payslip_created_at %}
A contract could have multiples payslip for the same cycle, usually multiples rejected and one published payslip.
This field shows the payslip creation date for the last payslip for a specific contract and payroll cycle
{% enddocs %}

{% docs fact_payroll_processing__last_payslip_published_at %}
A contract could have multiples payslip for the same cycle, usually multiples rejected and one published payslip.
This field shows the payslip publishing date for the last payslip for a specific contract and payroll cycle
{% enddocs %}

{% docs fact_payroll_processing__last_request_approved_at %}
Last date when the payout request was approved
{% enddocs %}

{% docs fact_payroll_processing__last_request_created_at %}
Last date when the payout request was created. The same payout request can be create multiples times by manual processes
{% enddocs %}

{% docs fact_payroll_processing__last_request_payment_done_at %}
Last date when the payout request was considered concluded.
{% enddocs %}

{% docs fact_payroll_processing__payout_request_due_date %}
Expected date to pay the payout request
{% enddocs %}

{% docs fact_payroll_processing__payroll_event_created_at %}
Date when the payroll cycle was created
{% enddocs %}

{% docs fact_payroll_processing__g2n_validation_category %}
Type of cycle G2N validation at contract level information. Only applies to GP and PEO payroll cycles and 
it will be null for contracts without discrepancies between client payroll report and deel g2n report
{% enddocs %}

{% docs fact_payroll_processing__is_cycle_missing_payroll_package %}
TRUE value means the contract cycle doesn't have a payroll package
{% enddocs %}

{% docs fact_payroll_processing__is_cycle_missing_payroll_step %}
TRUE value means the contract cycle doesn't have a payroll at least one step
{% enddocs %}

{% docs fact_payroll_processing__is_contract_in_client_payroll_report %}
TRUE value means the contract is in client payroll report. 
Only relevant for GP and PEO, for EOR all records show FALSE value 
{% enddocs %}

{% docs fact_payroll_processing__is_cycle_missing_g2n_report %}
TRUE value means the contract cycle doesn't have a Deel G2N report generated
{% enddocs %}

{% docs fact_payroll_processing__has_cycle_g2n_blocking_errors %}
TRUE value means the contract cycle has a Deel G2N report generated but with blocking errors
{% enddocs %}

{% docs fact_payroll_processing__payout_request_currency_code %}
Payout request currency alpha_2 code. The source of the dimension is deel.employment.payout_packages.currency
{% enddocs %}

{% docs fact_payroll_processing__client_organization_id %}
This is the organization ID of legal entity that the worker is doing the work for.
Always shows the client LE entity that the contract is associated with for all contract types.
{% enddocs %}

{% docs fact_payroll_processing__client_organization_name %}
Name of the organization of the legal entity that the worker is doing the work for.
Always shows the client LE entity that the contract is associated with for all contract types.
{% enddocs %}
