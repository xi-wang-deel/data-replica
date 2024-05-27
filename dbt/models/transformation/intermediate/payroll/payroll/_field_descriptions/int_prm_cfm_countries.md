

# int_prm_cfm_countries

{% docs int_prm_cfm_countries__country_code %}
2 letter country code. It is the country the PRM and CFM are assigned to
{% enddocs %}

{% docs int_prm_cfm_countries__country_name %}
Country name, string literal. It is the country the PRM and CFM are assigned to
{% enddocs %}

{% docs int_prm_cfm_countries__deel_work_email %}
PRM and CFMs deel e-mail
{% enddocs %}

{% docs int_prm_cfm_countries__manager_type %}
Identify if the deel employee is or it is working as PRM, PRM backup or CFM for the country
{% enddocs %}

{% docs int_prm_cfm_countries__unique_key %}
Table PK. It is the concatenation of country code, manager type, deel work email and ingested date
{% enddocs %}

{% docs int_prm_cfm_countries__ingested_date %}
Date when the data is ingested from the Gsheets datasource
{% enddocs %}

{% docs int_prm_cfm_countries__is_current_data %}
TRUE to indicate that the row has the most up-to-date PRM, backup PRM and CFM per country
{% enddocs %}

{% docs int_prm_cfm_countries__date_month %}
Date in format "YYYY-MM-01" to represent the PRM, CFMs and backup PRMs for every month 
{% enddocs %}
