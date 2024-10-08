# fact_offcycle_payroll_requests

{% docs fact_offcycle_payroll_requests__client_team_id %}
Client team identification
{% enddocs %}

{% docs fact_offcycle_payroll_requests__contract_oid %}
Contract public ID
{% enddocs %}

{% docs fact_offcycle_payroll_requests__employment_id %}
Reference to employment database
{% enddocs %}

{% docs fact_offcycle_payroll_requests__employment_payroll_event_id %}
Reference to employment payroll event database
{% enddocs %}

{% docs fact_offcycle_payroll_requests__gp_contract_id %}
External ID of employment contract, in case employment refers to GP employee
{% enddocs %}

{% docs fact_offcycle_payroll_requests__icp_id %}
Reference to ICP database
{% enddocs %}

{% docs fact_offcycle_payroll_requests__payment_request_id %}
Reference to payment request database
{% enddocs %}

{% docs fact_offcycle_payroll_requests__payroll_event_id %}
Reference to payroll cycle
{% enddocs %}

{% docs fact_offcycle_payroll_requests__payroll_legal_entity_id %}
Reference to entity database
{% enddocs %}

{% docs fact_offcycle_payroll_requests__cycle_action_state %}
The state of payroll event that is reflected clients
{% enddocs %}

{% docs fact_offcycle_payroll_requests__cycle_state %}
The state of payroll. It could be OPEN, LOCKED or CLOSED
{% enddocs %}

{% docs fact_offcycle_payroll_requests__employee_status %}
active - An employee who is currently employed and actively working. No termination or leave status applied
leaver - An employee who has left the company, marked with an end date in the payroll report and no longer included in future payroll cycles
terminated - An employee whose employment has been officially ended by the company. Similar to a leaver but often used to denote a formal termination process and May involve specific procedures and documentation
on_leave - An employee who is temporarily not working due to approved leave. May include various types of leave such as medical, parental, or unpaid leave.
amended - An employee whose payroll details have been modified or corrected. Changes may include salary adjustments, corrections to personal details, etc.
starter - A new employee who has recently joined the company
{% enddocs %}

{% docs fact_offcycle_payroll_requests__experience_type %}
Identifies the type of experience these settings refer to
{% enddocs %}

{% docs fact_offcycle_payroll_requests__hours_open_payment %}
Difference, in hours and excluding weekends, between when the payment request was created and when it was completed
{% enddocs %}

{% docs fact_offcycle_payroll_requests__hours_open_prm_calculation %}
Difference, in hours and excluding weekends, between when client upload the payroll report and when the PRM publish the payroll package
{% enddocs %}

{% docs fact_offcycle_payroll_requests__hours_open_prm_processing %}
Difference, in hours and excluding weekends, between when the PRM publish the payroll package and when the client approve it
{% enddocs %}

{% docs fact_offcycle_payroll_requests__hours_open_total %}
Difference, in hours and excluding weekends, between when the client upload the payroll report and when the payment request is completed
{% enddocs %}

{% docs fact_offcycle_payroll_requests__is_created_by_admin %}
TRUE when the payroll event was created by an admin, and FALSE on all other cases. It can be uses to distinguish whether an off-cycle was created by an admin or the client
{% enddocs %}

{% docs fact_offcycle_payroll_requests__is_payment_completed %}
TRUE if the payment request was completed
{% enddocs %}

{% docs fact_offcycle_payroll_requests__is_payroll_cycle_closed %}
TRUE if the payroll cycle was CLOSED
{% enddocs %}

{% docs fact_offcycle_payroll_requests__payment_request_status %}
Status of the payment request
{% enddocs %}

{% docs fact_offcycle_payroll_requests__payroll_cycle_reference %}
Payroll cycle name. It consists by the year and the type of payroll: weekly, bi-weekly, monthly, etc
{% enddocs %}

{% docs fact_offcycle_payroll_requests__unique_key %}
Table UK
{% enddocs %}

{% docs fact_offcycle_payroll_requests__approved_at %}
Timestamp of when the client approve the payroll package uploaded by PRM
{% enddocs %}

{% docs fact_offcycle_payroll_requests__cycle_closed_at %}
Date when the cycle is closed
{% enddocs %}

{% docs fact_offcycle_payroll_requests__cycle_end_date %}
Cycle end date. It represents the payroll cycle last day of work to consider for liabilities calculations (salary, wages and other liabilities)
{% enddocs %}

{% docs fact_offcycle_payroll_requests__cycle_start_date %}
Cycle start date. It represents the payroll cycle first day of work to consider for liabilities calculations (salary, wages and other liabilities)
{% enddocs %}

{% docs fact_offcycle_payroll_requests__payment_completed_at %}
Timestamp of when the payment was completed
{% enddocs %}

{% docs fact_offcycle_payroll_requests__payment_created_at %}
Timestamp of when the payment was created
{% enddocs %}

{% docs fact_offcycle_payroll_requests__published_at %}
Timestamp of when the payroll package was published by PRM
{% enddocs %}

{% docs fact_offcycle_payroll_requests__report_submitted_at %}
Timestamp of when the payroll report was uploaded by client
{% enddocs %}
