# int_payroll_events

{% docs int_payroll_events__global_ledger_log_id %}
Global Ledger Log ID
{% enddocs %}

{% docs int_payroll_events__global_ledger_report_id %}
Global Ledger report ID
{% enddocs %}

{% docs int_payroll_events__icp_id %}
Reference to ICP database
{% enddocs %}

{% docs int_payroll_events__payroll_calendar_id %}
Referece to payroll calendar database
{% enddocs %}

{% docs int_payroll_events__payroll_event_id %}
Primary key. ID of payroll cycle
{% enddocs %}

{% docs int_payroll_events__payroll_legal_entity_id %}
Reference to entity database
{% enddocs %}

{% docs int_payroll_events__payroll_schedule_id %}
Reference to payroll schedule database
{% enddocs %}

{% docs int_payroll_events__payroll_settings_id %}
Reference to payroll settings database
{% enddocs %}

{% docs int_payroll_events__action_state %}
The state of payroll event that is reflected to GP clients
{% enddocs %}

{% docs int_payroll_events__cycle_type %}
The frequency with which payroll occurs. It could be WEEKLY, BIWEEKLY, MONTHLY, BIMONTHLY, etc
{% enddocs %}

{% docs int_payroll_events__experience_type %}
Identifies the type of experience (GP or EOR) these settings refer to
{% enddocs %}

{% docs int_payroll_events__has_embedded_payroll_enabled %}
Boolean flag to identify if the payroll setting has embedded payroll enabled. Embedded payroll is an internal term for US Payroll. More information: https://wiki.deel.network/en/internal/pkb/Embedded-payroll/us-embedded-payroll
{% enddocs %}

{% docs int_payroll_events__has_gl_generation_error %}
Boolean flag to identify whether the attempt to generate the general ledger report has failed 
{% enddocs %}

{% docs int_payroll_events__is_payroll_entity_setting_active %}
Indicates is payroll settings active or not
{% enddocs %}

{% docs int_payroll_events__is_soft_gp_enabled %}
Indicates that an entity payroll is processed by a third party
{% enddocs %}

{% docs int_payroll_events__payroll_current_version %}
Current version of the same payroll cycle
{% enddocs %}

{% docs int_payroll_events__payroll_cycle_reference %}
Payroll cycle name. It consists by the year and the type of payroll: weekly, bi-weekly, monthly, etc
{% enddocs %}

{% docs int_payroll_events__payroll_event_type %}
Indicates the type of payroll event
{% enddocs %}

{% docs int_payroll_events__state %}
The state of payroll. It could be OPEN, LOCKED or CLOSED
{% enddocs %}

{% docs int_payroll_events__cycle_end_date %}
Cycle end date
{% enddocs %}

{% docs int_payroll_events__cycle_lock_at %}
Payroll event lock date
{% enddocs %}

{% docs int_payroll_events__cycle_start_date %}
Cycle start date
{% enddocs %}

{% docs int_payroll_events__payroll_event_created_at %}
Date when the payroll cycle was created
{% enddocs %}

{% docs int_payroll_events__payroll_setting_deactivated_at %}
Date when the payroll settings was deactivated. Each payroll cycle has a payroll settings and multiples cycles could have the same payroll settings
{% enddocs %}
