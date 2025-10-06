# int_deel_it_clearance_costs

{% docs int_deel_it_clearance_costs__rental_contract_id %}
Unique identifier for the rental contract that requires clearance costs. Links to the source rental contract record.
{% enddocs %}

{% docs int_deel_it_clearance_costs__clearance_cost_usd %}
Calculated clearance cost in USD for end-of-rental collection. The formula applies:
- Base collection cost from seed data
- Fixed overhead of 32.76 USD
- Recovery rate multiplier based on product category (devices vs non-devices)
- Different recovery rate calculations for devices based on rental length
{% enddocs %}
