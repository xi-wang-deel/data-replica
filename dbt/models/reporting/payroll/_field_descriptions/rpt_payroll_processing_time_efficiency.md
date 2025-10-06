# rpt_payroll_processing_time_efficiency

{% docs rpt_payroll_processing_time_efficiency__unique_key %}
Primary key of the table
{% enddocs %}

{% docs rpt_payroll_processing_time_efficiency__assigned_user_id %}
Unique ID of the user linked to the admin profile
{% enddocs %}

{% docs rpt_payroll_processing_time_efficiency__payroll_event_id %}
Identify the payroll event (cycle)
{% enddocs %}

{% docs rpt_payroll_processing_time_efficiency__payroll_legal_entity_id %}
Identify the entity running the payroll event
{% enddocs %}

{% docs rpt_payroll_processing_time_efficiency__actual_time_to_process_payroll %}
Actualy time difference in days from the first payroll submission to the first payroll publishing
{% enddocs %}

{% docs rpt_payroll_processing_time_efficiency__assigned_email %}
Deel email of the admin profile
{% enddocs %}

{% docs rpt_payroll_processing_time_efficiency__assigned_full_name %}
Full name of the admin profile 
{% enddocs %}

{% docs rpt_payroll_processing_time_efficiency__assigned_role %}
Name of the assignment eg Payroll Regional Lead, Legal - MSA, Mobility Regional Lead
{% enddocs %}

{% docs rpt_payroll_processing_time_efficiency__count_payslips_published %}
Count distinct numbers of payslips published in that cycle
{% enddocs %}

{% docs rpt_payroll_processing_time_efficiency__count_prm_working %}
Count distinct numbers of PRM assigned to the entity by time the cycle ended
{% enddocs %}

{% docs rpt_payroll_processing_time_efficiency__cycle_type %}
Indicates the type of payroll event
{% enddocs %}

{% docs rpt_payroll_processing_time_efficiency__expected_time_to_process_payroll %}
Time difference in days from the first payroll submission to the expected payroll publishing date in the payroll calendar
{% enddocs %}

{% docs rpt_payroll_processing_time_efficiency__is_native_engine %}
TRUE if the payroll is processed using native engine ( vendor = 'PAYSPACE' )
{% enddocs %}

{% docs rpt_payroll_processing_time_efficiency__payroll_event_type %}
The payroll event type. E.g, REGULAR
{% enddocs %}

{% docs rpt_payroll_processing_time_efficiency__payslips_per_prm %}
The number of payslips per prm, calculated by number of published payslips/ count of PRM assigned
{% enddocs %}

{% docs rpt_payroll_processing_time_efficiency__cycle_end_date %}
Cycle end date
{% enddocs %}

{% docs rpt_payroll_processing_time_efficiency__cycle_start_date %}
Cycle start date
{% enddocs %}