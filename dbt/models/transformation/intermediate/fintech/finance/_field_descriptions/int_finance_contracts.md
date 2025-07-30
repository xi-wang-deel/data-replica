## int_finance_contracts

{% docs int_finance_contracts__contract_aggregation %}
Definition from contract_type_main enriched with shielded ("cor"), negative contract_ids ("fee") etc
{% enddocs %}

{% docs int_finance_contracts__is_contract_ic %}
Boolean, True if contract_aggregation is 'ic' or 'cor' (shield)
{% enddocs %}

{% docs int_finance_contracts__is_contract_deleted %}
Boolean, True if deleted_at in raw contract record is not null
{% enddocs %}