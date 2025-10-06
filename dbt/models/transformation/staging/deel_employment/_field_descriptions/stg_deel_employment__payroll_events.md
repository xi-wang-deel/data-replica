# stg_deel_employment__payroll_events

{% docs stg_deel_employment__payroll_events__payroll_calendar_id %}
FK for payroll calendar database
{% enddocs %}

{% docs stg_deel_employment__payroll_events__payroll_event_id %}
Table PK. Identify the payroll cycle for each entity
{% enddocs %}

{% docs stg_deel_employment__payroll_events__payroll_schedule_id %}
FK for payroll schedule database
{% enddocs %}

{% docs stg_deel_employment__payroll_events__payroll_settings_id %}
FK for payroll settings database
{% enddocs %}

{% docs stg_deel_employment__payroll_events__action_state %}
The state of payroll event that is reflected to GP clients
{% enddocs %}

{% docs stg_deel_employment__payroll_events__is_created_by_admin %}
TRUE when the payroll event was created by an admin, and FALSE on all other cases. 
Valid for GP and PEO off cycles and RECONCILIATION cycles
{% enddocs %}

{% docs stg_deel_employment__payroll_events__payroll_cycle_reference %}
Payroll cycle name. It consists by the year and the type of payroll: weekly, bi-weekly, monthly, etc 
{% enddocs %}

{% docs stg_deel_employment__payroll_events__payroll_event_type %}
Indicates the type of payroll event
{% enddocs %}

{% docs stg_deel_employment__payroll_events__state %}
The state of payroll. It could be OPEN, LOCKED or CLOSED
{% enddocs %}

{% docs stg_deel_employment__payroll_events__created_at %}
Date field to identify when the payroll event was created
{% enddocs %}

{% docs stg_deel_employment__payroll_events__cycle_end_date %}
Cycle end date
{% enddocs %}

{% docs stg_deel_employment__payroll_events__cycle_lock_at %}
Payroll event lock date
{% enddocs %}

{% docs stg_deel_employment__payroll_events__cycle_start_date %}
Cycle start date
{% enddocs %}

{% docs stg_deel_employment__payroll_events__updated_at %}
Timestamp to identify when a payroll event dimension has changed 
{% enddocs %}

{% docs stg_deel_employment__payroll_events___payroll_current_version %}
Current version of the same payroll cycle
{% enddocs %}

{% docs stg_deel_employment__payroll_events___global_ledger_log_id %}
Global Ledger Log ID
{% enddocs %}

{% docs stg_deel_employment__payroll_events___payroll_payment_method %}
The entity responsible for paying the payroll, DEEL or the client themselves (SELF)
{% enddocs %}

{% docs stg_deel_employment__payroll_events___metadata %}
Semi-structured data with various information, including exchange rates and currencies for cycles with payment in a currency other than the local currency
{% enddocs %}

{% docs stg_deel_employment__payroll_events___is_eligible_for_pts_report %}
Indicates whether the client funds their payroll and the funds are available in PayPro
{% enddocs %}