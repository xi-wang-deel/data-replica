# outbound_salesforce_account_countries

{% docs outbound_salesforce_account_countries__salesforce_account_country_id %}
Salesforce Id of the object Account Country Inisghts. Will be null when its a new country in the account.
{% enddocs %}

{% docs outbound_salesforce_account_countries__account_id %}
Salesforce Id of the object Account.
{% enddocs %}

{% docs outbound_salesforce_account_countries__active_contracts %}
Number of active contracts in the country.
{% enddocs %}

{% docs outbound_salesforce_account_countries__contract_product_list %}
Product list based on the active contracts in the country
{% enddocs %}

{% docs outbound_salesforce_account_countries__country_name %}
Country name where the org is present.
{% enddocs %}

{% docs outbound_salesforce_account_countries__estimated_employee_count %}
Estimated number of employees based on linkedin and cognism.
{% enddocs %}

{% docs outbound_salesforce_account_countries__last_2_months_revenue %}
Last 2 months of Revenue in the country.
{% enddocs %}

{% docs outbound_salesforce_account_countries__account_country_key %}
Account country key for uniqueness. Combination of account id and country name.
{% enddocs %}

{% docs outbound_salesforce_account_countries__updated_at %}
Date the record was last updated.
{% enddocs %}
