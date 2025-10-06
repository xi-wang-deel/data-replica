# int_payroll_events

{% docs int_payroll_events__global_ledger_log_id %}
Global Ledger Log ID
{% enddocs %}

{% docs int_payroll_events__gl_report_id_list %}
LIst of all Global Ledger report IDs for each payroll cycle
{% enddocs %}

{% docs int_payroll_events__icp_id %}
Reference to ICP database
{% enddocs %}

{% docs int_payroll_events__payroll_organization_id %}
The organization ID of the entity running the payroll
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

{% docs int_payroll_events__payroll_legal_entity_country_code %}
Payroll legal entity country code in alpha-2 format 
{% enddocs %}

{% docs int_payroll_events__payroll_legal_entity_name %}
Payroll legal entity name
{% enddocs %}

{% docs int_payroll_events__payroll_payment_method %}
The entity responsible for paying the payroll, DEEL or the client themselves (SELF)
{% enddocs %}

{% docs int_payroll_events__state %}
The state of payroll. It could be OPEN, LOCKED or CLOSED
{% enddocs %}

{% docs int_payroll_events__cycle_end_date %}
Cycle end date. It represents the payroll cycle last day of work to consider for liabilities calculations (salary, wages and other liabilities) 
{% enddocs %}

{% docs int_payroll_events__cycle_lock_at %}
Payroll event lock date. Once the lock date is reached, no further adjustments or changes can be made to the data for that specific payroll cycle.
{% enddocs %}

{% docs int_payroll_events__cycle_start_date %}
Cycle start date. It represents the payroll cycle first day of work to consider for liabilities calculations (salary, wages and other liabilities)
{% enddocs %}

{% docs int_payroll_events__payroll_event_created_at %}
Date when the payroll cycle was created
{% enddocs %}

{% docs int_payroll_events__payroll_setting_deactivated_at %}
Date when the payroll settings was deactivated. Each payroll cycle has a payroll settings and multiples cycles could have the same payroll settings
{% enddocs %}

{% docs int_payroll_events__payroll_is_created_by_admin %}
TRUE when the payroll event was created by an admin, and FALSE on all other cases. 
Valid for GP and PEO off cycles and RECONCILIATION cycles
{% enddocs %}

{% docs int_payroll_events__payroll_cycle_closed_at %}
Date when the cycle was closed
{% enddocs %}

{% docs int_payroll_events__payroll_cycle_prm %}
List of PRM user emails that executed at least ony action (payroll step) for each payroll cycle.
The roles considered as PRM are: PRM, PRM Backup, PRM PEO, PYG PRM
{% enddocs %}

{% docs int_payroll_events__payroll_cycle_pim %}
List of PIM user emails that executed at least ony action (payroll step) for each payroll cycle.
The roles considered as PIM are: PIM, PIM Backup and PIM Team Lead
{% enddocs %}

{% docs int_payroll_events__payroll_last_step_state %}
Last payroll cycle step coming from public.payroll_event_steps data source. Only applies to PEO and GP cycles
{% enddocs %}

{% docs int_payroll_events__fx_destination_currency %}
The currency to which the rate is converted. 
Cycles with payment in a currency other than the local currency will proceed with a currency conversion 
{% enddocs %}

{% docs int_payroll_events__fx_source_currency %}
The currency from which the conversion starts.
Cycles with payment in a currency other than the local currency will proceed with a currency conversion
{% enddocs %}

{% docs int_payroll_events__fx_rate %}
FX rate used for conversion.
Cycles with payment in a currency other than the local currency will proceed with a currency conversion
{% enddocs %}

{% docs int_payroll_events__fx_conversion_date %}
The date of the fx conversion.
Cycles with payment in a currency other than the local currency will proceed with a currency conversion
{% enddocs %}

{% docs int_payroll_events__off_cycle_type %}
The type of the cycle when it is Offcycle. E.g, ESTIMATED
{% enddocs %}

{% docs int_payroll_events___has_payroll_vendor_integration %}
TRUE when the payroll cycle was created for an entity with payroll vendor integrated
{% enddocs %}

{% docs int_payroll_events__is_rtp_automated %}
TRUE for payroll cycles with all sync attempts with Deel Local (PAYSPACE) payroll software successful.
There are cycles with syncing errors and PRMs need to manually input data on Native Engine aka Payspace
{% enddocs %}

{% docs int_payroll_events__has_deel_local_enabled %}
TRUE for payroll cycles running for an entity in a country with Deel Local enabled and PAYSPACE vendor
{% enddocs %}

{% docs int_payroll_events__is_entity_country_deel_enabled %}
Useful to identify the entity of the payroll cycle has Deel Local enabled. An entity can have DL activated,
but some cycles do not have the service enabled at the time the cycle is taking place
{% enddocs %}
