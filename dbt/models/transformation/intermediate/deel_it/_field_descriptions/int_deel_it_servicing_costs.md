# int_deel_it_servicing_costs

{% docs int_deel_it_servicing_costs__rental_contract_id %}
Identifier for the rental contract that incurs servicing costs. Null for purchase-only contracts.
{% enddocs %}

{% docs int_deel_it_servicing_costs__purchase_contract_id %}
Identifier for the purchase contract that incurs servicing costs. Null for rental-only contracts.
{% enddocs %}

{% docs int_deel_it_servicing_costs__contract_addon_id %}
Identifier for the service addon contract that provides additional services.
{% enddocs %}

{% docs int_deel_it_servicing_costs__service_cost_type %}
Type of service cost calculation applied. Either 'bundled' (included in rental) or 'unbundled' (purchased separately).
{% enddocs %}

{% docs int_deel_it_servicing_costs__service_cost_usd %}
Calculated service cost in USD. For bundled services: based on failure rates, repair logistics, and hardware support.
For unbundled services: fixed cost plus percentage of procurement amount converted to USD.
{% enddocs %}
