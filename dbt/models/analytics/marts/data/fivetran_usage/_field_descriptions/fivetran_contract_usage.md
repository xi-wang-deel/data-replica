# fivetran_contract_usage

{% docs fivetran_contract_usage__consumption_period %}
A data value that refers to the contract usage period, this field is always placed
on the first day of the reference month, once it's built based on a date_trunc function.
{% enddocs %}

{% docs fivetran_contract_usage__contract_period_usage_usd %}
The Fivetran contract usage in USD for the given period.
{% enddocs %}

{% docs fivetran_contract_usage__contract_period_usage_accumulated_usd %}
The accumulated Fivetran contract usage in USD until the given period.
{% enddocs %}

{% docs fivetran_contract_usage__available_commitment_usd %}
The available Fivetran commitment/budget at the given period.
{% enddocs %}
