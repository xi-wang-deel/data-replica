# int_worker_product_monthly

{% docs int_worker_product_monthly__unique_key %}
Distinct join key, that is unique per row
{% enddocs %}

{% docs int_worker_product_monthly__reporting_month %}
Month that the hris profile's activity occurred
{% enddocs %}

{% docs int_worker_product_monthly__hris_profile_id %}
FK to the hris_profiles table. An HRIS profile represents a worker in an Organization
{% enddocs %}

{% docs int_worker_product_monthly__organization_id %}
FK to the Organization table.
{% enddocs %}

{% docs int_worker_product_monthly__has_contracts_payable_monthly %}
Returns TRUE for hris profiles that have at least one contract with an issued/payable invoice in a given month. 
{% enddocs %}

{% docs int_worker_product_monthly__has_contract_active %}
Returns TRUE for hris profiles that have at least one active contract in a given month.
{% enddocs %}

{% docs int_worker_product_monthly__is_revenue_generating %}
Returns TRUE for hris profiles that have any revenue from ALL revenue streams in a given month.
{% enddocs %}

{% docs int_worker_product_monthly__is_saas_revenue_generating %}
Returns TRUE for hris profiles that have SAAS subscription revenue from any SAAS revenue stream in a given month.
{% enddocs %}

{% docs int_worker_product_monthly__is_services_revenue_generating %}
Returns TRUE for hris profiles that have Services revenue from any Services revenue stream in a given month.
{% enddocs %}

{% docs int_worker_product_monthly__contracts_generating_saas_revenue %}
Number of contracts that the hris profile has generating saas revenue in a given month.
{% enddocs %}
