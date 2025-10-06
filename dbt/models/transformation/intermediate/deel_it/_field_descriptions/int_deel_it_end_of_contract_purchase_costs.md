# int_deel_it_end_of_contract_purchase_costs

{% docs int_deel_it_end_of_contract_purchase_costs__rental_contract_id %}
Unique identifier for the rental contract that has end-of-contract purchase. Links to the source rental contract record.
{% enddocs %}

{% docs int_deel_it_end_of_contract_purchase_costs__contract_id %}
Identifier for the parent contract associated with the rental contract.
{% enddocs %}

{% docs int_deel_it_end_of_contract_purchase_costs__ended_on %}
Date when the rental contract ended and purchase option was exercised.
{% enddocs %}

{% docs int_deel_it_end_of_contract_purchase_costs__procurement_amount %}
Original procurement amount in the source currency when the item was first acquired.
{% enddocs %}

{% docs int_deel_it_end_of_contract_purchase_costs__procurement_currency %}
Original currency of the procurement amount.
{% enddocs %}

{% docs int_deel_it_end_of_contract_purchase_costs__residual_value_pct %}
Percentage of original value that represents the expected residual value at end of contract.
{% enddocs %}

{% docs int_deel_it_end_of_contract_purchase_costs__fx_rate_to_usd %}
Foreign exchange rate used to convert procurement currency to USD on the contract end date.
{% enddocs %}

{% docs int_deel_it_end_of_contract_purchase_costs__end_of_contract_purchase_cost_usd %}
Calculated end-of-contract purchase cost in USD. Only applies to devices and is calculated as:
procurement_amount * residual_value_pct * fx_rate_to_usd
{% enddocs %}
