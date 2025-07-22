# int_account_country_enriched

{% docs int_account_country_enriched__account_id %}
Salesforce Account id
{% enddocs %}

{% docs int_account_country_enriched__country_iso_2 %}
Iso 2 code of the country
{% enddocs %}

{% docs int_account_country_enriched__country_source_list %}
List of sources that provide information about the country for that org
{% enddocs %}

{% docs int_account_country_enriched__country_name %}
Name of the country
{% enddocs %}

{% docs int_account_country_enriched__estimated_employee_count %}
number of employees from linkedin
{% enddocs %}

{% docs int_account_country_enriched__unique_key %}
unique key based on account and country combo
{% enddocs %}

{% docs int_account_country_enriched__last_2_months_revenue %}
Sum of the last 2 months of revenue in that country
{% enddocs %}

{% docs int_account_country_enriched__active_contracts %}
count unique of contracts in the last 2 months for that country
{% enddocs %}

{% docs int_account_country_enriched__contract_product_list %}
List of product with revenue in the last 2 months in the country
{% enddocs %}

{% docs int_account_country_enriched__organization_id %}
Organization ID
{% enddocs %}

{% docs int_account_country_enriched__last_country_enrichment_date %}
Last time the account was enriched. Follow the data priority of linkedin > cognism > contracts > revenue.
{% enddocs %}


