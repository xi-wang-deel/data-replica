
# dim_prm_cfm_countries

{% docs dim_prm_cfm_countries__unique_key %}
"Table PK. It is the concatenation of country code, manager type, deel work email and ingested date"
{% enddocs %}

{% docs dim_prm_cfm_countries__deel_profile_id %}
"Deel Profile ID"
{% enddocs %}

{% docs dim_prm_cfm_countries__country_code %}
"2 letter country code. It is the country the PRM and CFM are assigned to"
{% enddocs %}

{% docs dim_prm_cfm_countries__country_name %}
"Country name, string literal. It is the country the PRM and CFM are assigned to"
{% enddocs %}

{% docs dim_prm_cfm_countries__deel_work_email %}
"PRM and CFMs deel e-mail"
{% enddocs %}

{% docs dim_prm_cfm_countries__is_employee_active_now %}
"TRUE if the deel employee is active. To be active the employee should not have an end date record"
{% enddocs %}

{% docs dim_prm_cfm_countries__manager_type %}
"Identify if the deel employee is or it is working as PRM, PRM backup or CFM for the country"
{% enddocs %}

{% docs dim_prm_cfm_countries__name %}
"Deel employee name"
{% enddocs %}

{% docs dim_prm_cfm_countries__ingested_date %}
"Date when the data is ingested from the Gsheets datasource"
{% enddocs %}

{% docs dim_prm_cfm_countries__employee_end_date %}
"Deel employee end date"
{% enddocs %}

{% docs dim_prm_cfm_countries__employee_start_date %}
"Deel employee start date"
{% enddocs %}
