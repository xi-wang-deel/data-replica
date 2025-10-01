# rpt_payroll_entities_complexity_score

{% docs rpt_payroll_entities_complexity_score__unique_key %}
PK of the table
{% enddocs %}

{% docs rpt_payroll_entities_complexity_score__legal_entity_id %}
Unique ID of the legal entity that is linked to the assignment
{% enddocs %}

{% docs rpt_payroll_entities_complexity_score__average_of_total_employees %}
The average number of employee per entity for the last three completed months.
{% enddocs %}

{% docs rpt_payroll_entities_complexity_score__country_code %}
Entity country code, alpha-2 format
{% enddocs %}

{% docs rpt_payroll_entities_complexity_score__cycle_type %}
The frequency with which payroll occurs. It could be WEEKLY, BIWEEKLY, MONTHLY, BIMONTHLY, etc
{% enddocs %}

{% docs rpt_payroll_entities_complexity_score__experience_type %}
"Identifies the type of experience (GP or EOR) these settings refer to"
{% enddocs %}

{% docs rpt_payroll_entities_complexity_score__entity_complexity_score %}
The complexity score of each entity. this is calculated based on the frequency_size.
{% enddocs %}

{% docs rpt_payroll_entities_complexity_score__entity_name %}
Name of legal entity.
{% enddocs %}

{% docs rpt_payroll_entities_complexity_score__frequency_factor %}
The frequency factor multiplier based on the cycle_type:
    - if cycle_type is MONTHLY = 1
    - if cycle_type is WEEKLY = 1.5
    - if cycle_type is BIMONTHLY or BIWEEKLY = 1.25
{% enddocs %}

{% docs rpt_payroll_entities_complexity_score__frequency_size %}
the size factor for the entity, based on the average number of number of employee in the last three completed months, multiply by the frequency_factor
{% enddocs %}

{% docs rpt_payroll_entities_complexity_score__count_payslips_per_prm %}
The count of payslips per PRM of that legal entity in the month
{% enddocs %}

{% docs rpt_payroll_entities_complexity_score__count_published_payslips %}
The count of payslips in the month
{% enddocs %}

{% docs rpt_payroll_entities_complexity_score__payroll_month %}
Month of the payroll cycle
{% enddocs %}
