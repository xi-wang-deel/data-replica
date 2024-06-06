
# fact_payroll_features_adoption

{% docs fact_payroll_features_adoption__adoption_metric_name %}
Name of the metric shown in the adoption_rate column 
{% enddocs %}

{% docs fact_payroll_features_adoption__adoption_rate %}
Value of the adoption metric shown in adoption_metric_name column
{% enddocs %}

{% docs fact_payroll_features_adoption__adoption_rate_denominator %}
Denominator value used in adoption_rate calculation
{% enddocs %}

{% docs fact_payroll_features_adoption__adoption_rate_numerator %}
Numerator value used in adoption_rate calculation
{% enddocs %}

{% docs fact_payroll_features_adoption__count_active_gp_entities %}
Number of active gp entities per day. Active GP entities means the GP entity is running a global payroll cycle in the selected day.
Last day show the actual number of active GP entities.
{% enddocs %}

{% docs fact_payroll_features_adoption__cum_template_gp_entities %}
Cumulative number of gp entities with at least one payroll report template created. Feature name: Payroll report item template
{% enddocs %}

{% docs fact_payroll_features_adoption__date %}
The date value (calendar date)
{% enddocs %}

{% docs fact_payroll_features_adoption__feature_name %}
Name of the feature
{% enddocs %}

{% docs fact_payroll_features_adoption__feature_users %}
Users who are affected by the feature. They can be external users, e.g. customers, or internal users, e.g. PRMs
{% enddocs %}

{% docs fact_payroll_features_adoption__is_last_day_month %}
TRUE if the date is the last day of the respective month
{% enddocs %}

{% docs fact_payroll_features_adoption__is_last_day_quarter %}
TRUE if the date is the last day of the respective quarter
{% enddocs %}

{% docs fact_payroll_features_adoption__is_last_day_week %}
TRUE if the date is the last day of the respective week
{% enddocs %}

{% docs fact_payroll_features_adoption__is_last_day_year %}
TRUE if the date is the last day of the respective year
{% enddocs %}

{% docs fact_payroll_features_adoption__unique_key %}
Table PK. Concat of date and feature name
{% enddocs %}

{% docs fact_payroll_features_adoption__gtm_epic %}
GTM epic key
{% enddocs %}

{% docs fact_payroll_features_adoption__gtm_data_task %}
GTM data task key
{% enddocs %}
