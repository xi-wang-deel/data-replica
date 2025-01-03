# fact_payroll_settings_monthly

{% docs fact_payroll_settings_monthly__payroll_legal_entity_id %}
Reference to legal entity 
{% enddocs %}

{% docs fact_payroll_settings_monthly__payroll_settings_id %}
Reference to payroll settings
{% enddocs %}

{% docs fact_payroll_settings_monthly__is_first_active_month %}
TRUE for payroll settings created in the record's month
{% enddocs %}

{% docs fact_payroll_settings_monthly__is_last_active_month %}
TRUE for payroll settings deactivated in the record's month
{% enddocs %}

{% docs fact_payroll_settings_monthly__calendar_month %}
Calendar month. It is the model's date spine 
{% enddocs %}

{% docs fact_payroll_settings_monthly__has_entity_several_active_settings %}
TRUE for entities with two or more payroll settings not deactivated in the calendar month
{% enddocs %}
