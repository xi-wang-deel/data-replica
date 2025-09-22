# rpt_payroll_country_complexity_score

{% docs rpt_payroll_country_complexity_score__country_code %}
Country code for where entity is based
{% enddocs %}

{% docs rpt_payroll_country_complexity_score__country_scale_complexity %}
Country complexity scale based on the number of entities run in it, from 1 to 5, being 5 the more complex.
If the country has less or equal to 5 active entities then its complexity scale is 3.
{% enddocs %}

{% docs rpt_payroll_country_complexity_score__country_tenure %}
Country complexity scale based on how many month how we beeen operating in it.
The tenure on a country is calculated in months from the moment of the first ever approved payroll in that country.
The scale goes from 1 to 5, being 5 the more complex.
{% enddocs %}

{% docs rpt_payroll_country_complexity_score__n_entities_ranking %}
In which percentile is the country in based on the number of active entities.
{% enddocs %}

{% docs rpt_payroll_country_complexity_score__number_of_entities %}
Number of active entities in a country.
{% enddocs %}

{% docs rpt_payroll_country_complexity_score__tenure_in_month %}
Number of months since the first ever approved payroll in that country.
{% enddocs %}

{% docs rpt_payroll_country_complexity_score__tenure_month_ranking %}
In which percentile is the country in based on the number of months it has been operating in it.
{% enddocs %}