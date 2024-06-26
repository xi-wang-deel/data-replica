# int_deel_employment_payroll_events_joined

{% docs int_deel_employment_payroll_events_joined__client_team_id %}
Client team identification
{% enddocs %}

{% docs int_deel_employment_payroll_events_joined__contract_oid %}
Contract public ID
{% enddocs %}

{% docs int_deel_employment_payroll_events_joined__employment_id %}
Reference to employment database
{% enddocs %}

{% docs int_deel_employment_payroll_events_joined__employment_payroll_event_id %}
Primary key
{% enddocs %}

{% docs int_deel_employment_payroll_events_joined__gp_contract_id %}
External ID of employment contract, in case employment refers to GP employee
{% enddocs %}

{% docs int_deel_employment_payroll_events_joined__icp_id %}
Reference to ICP database
{% enddocs %}

{% docs int_deel_employment_payroll_events_joined__payroll_event_id %}
Reference to payroll database
{% enddocs %}

{% docs int_deel_employment_payroll_events_joined__payroll_legal_entity_id %}
Reference to entity database
{% enddocs %}

{% docs int_deel_employment_payroll_events_joined__payroll_settings_id %}
Reference to payroll settings database
{% enddocs %}

{% docs int_deel_employment_payroll_events_joined__cycle_action_state %}
The state of payroll event that is reflected to GP clients
{% enddocs %}

{% docs int_deel_employment_payroll_events_joined__cycle_state %}
The state of payroll. It could be OPEN, LOCKED or CLOSED
{% enddocs %}

{% docs int_deel_employment_payroll_events_joined__employee_status %}
active - An employee who is currently employed and actively working. No termination or leave status applied
leaver - An employee who has left the company, marked with an end date in the payroll report and no longer included in future payroll cycles
terminated - An employee whose employment has been officially ended by the company. Similar to a leaver but often used to denote a formal termination process and May involve specific procedures and documentation
on_leave - An employee who is temporarily not working due to approved leave. May include various types of leave such as medical, parental, or unpaid leave.
amended - An employee whose payroll details have been modified or corrected. Changes may include salary adjustments, corrections to personal details, etc.
starter - A new employee who has recently joined the company
{% enddocs %}

{% docs int_deel_employment_payroll_events_joined__experience_type %}
Identifies the type of experience (GP or EOR) these settings refer to
{% enddocs %}

{% docs int_deel_employment_payroll_events_joined__is_created_by_admin %}
TRUE when the payroll event was created by an admin, and FALSE on all other cases. It can be uses to distinguish whether an off-cycle was created by an admin or the client
{% enddocs %}

{% docs int_deel_employment_payroll_events_joined__is_migrated_from_previous_payroll_provider %}
""
{% enddocs %}

{% docs int_deel_employment_payroll_events_joined__payroll_cycle_reference %}
Payroll cycle name. It consists by the year and the type of payroll: weekly, bi-weekly, monthly, etc
{% enddocs %}

{% docs int_deel_employment_payroll_events_joined__payroll_event_type %}
Indicates the type of payroll event
{% enddocs %}

{% docs int_deel_employment_payroll_events_joined__cycle_end_date %}
Cycle end date. It represents the payroll cycle last day of work to consider for liabilities calculations (salary, wages and other liabilities)
{% enddocs %}

{% docs int_deel_employment_payroll_events_joined__cycle_lock_at %}
Payroll event lock date. Once the lock date is reached, no further adjustments or changes can be made to the data for that specific payroll cycle.
{% enddocs %}

{% docs int_deel_employment_payroll_events_joined__cycle_start_date %}
Cycle start date. It represents the payroll cycle first day of work to consider for liabilities calculations (salary, wages and other liabilities)
{% enddocs %}

{% docs int_deel_employment_payroll_events_joined__payroll_event_created_at %}
Date when the payroll cycle was created
{% enddocs %}

{% docs int_deel_employment_payroll_events_joined__cycle_closed_at %}
Date when the cycle is closed
{% enddocs %}
