# dim_gp_countries

{% docs dim_gp_countries__alpha_2 %}
2 letter country code
{% enddocs %}

{% docs dim_gp_countries__country_name %}
Name of country
{% enddocs %}

{% docs dim_gp_countries__gp_country_status %}
The status of GP enablement at country level
{% enddocs %}

{% docs dim_gp_countries__gp_enabled_at %}
Timestamp when the GP was enabled. Null for countries without GP
{% enddocs %}

{% docs dim_gp_countries__is_payspace_actived %}
Country has at least one payroll cycle with payspace payroll engine
{% enddocs %}

{% docs dim_gp_countries__first_payspace_cycle_start_date %}
Start date of the first cycle with payspace payroll engine
{% enddocs %}

{% docs dim_gp_countries__last_payspace_cycle_start_date %}
Start date of the last cycle with payspace payroll engine
{% enddocs %}

{% docs dim_gp_countries__count_payspace_payroll_cycles %}
Number of payroll cycles in the country with payspace payroll engine
{% enddocs %}

{% docs dim_gp_countries__has_payspace_presence %}
Payspace has operation in the country, even if it's not integrated with deel platform
{% enddocs %}
