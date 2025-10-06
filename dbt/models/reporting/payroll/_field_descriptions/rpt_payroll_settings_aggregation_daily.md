# rpt_payroll_settings_aggregation_daily

{% docs rpt_payroll_settings_aggregation_daily__calendar_date %}
Calendar date. It is the model's date spine
{% enddocs %}

{% docs rpt_payroll_settings_aggregation_daily__active_payroll_settings %}
Number of active payroll settings, at daily basis
{% enddocs %}

{% docs rpt_payroll_settings_aggregation_daily__deactivated_payroll_settings %}
Number of deactivated payroll settings, at daily basis
{% enddocs %}

{% docs rpt_payroll_settings_aggregation_daily__new_payroll_settings %}
Number of new payroll settings created, at daily basis
{% enddocs %}

{% docs rpt_payroll_settings_aggregation_daily__temporary_payroll_settings %}
Number of payroll settings created and deactivated in the same period, at daily basis
{% enddocs %}

{% docs rpt_payroll_settings_aggregation_daily__retention %}
Retention at daily basis. Calculated as: 
the number of active IDs in the start of the period (last number) - the IDs deactivated + the IDs created and deactivated in the same period
{% enddocs %}

{% docs rpt_payroll_settings_aggregation_daily__active_payroll_settings_monthly %}
Number of active payroll settings, at monthly basis. 
{% enddocs %}

{% docs rpt_payroll_settings_aggregation_daily__temporary_payroll_settings_monthly %}
Number of active payroll settings created and deactivated in the same period, at monthly basis 
{% enddocs %}

{% docs rpt_payroll_settings_aggregation_daily__retention_monthly %}
Retention at monthly basis. Calculated as: 
the number of active IDs in the start of the period (last number) - the IDs deactivated + the IDs created and deactivated in the same period
{% enddocs %}

{% docs rpt_payroll_settings_aggregation_daily__new_payroll_settings_monthly %}
Number of new payroll settings created, at monthly basis
{% enddocs %}

{% docs rpt_payroll_settings_aggregation_daily__deactivated_payroll_settings_monthly %}
Number of deactivated payroll settings, at monthly basis
{% enddocs %}