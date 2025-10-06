# int_deel_it_financing_costs

{% docs int_deel_it_financing_costs__rental_contract_id %}
Unique identifier for the rental contract that incurs financing costs. Links to the source rental contract record.
{% enddocs %}

{% docs int_deel_it_financing_costs__financing_cost_usd %}
Calculated financing cost in USD based on TCV and financing cost uplift. The formula applies:
- Equipment TCV converted to USD using FX rates
- Financing cost uplift percentage based on payment schema and rental length
- Product of TCV USD and financing cost uplift
{% enddocs %}
