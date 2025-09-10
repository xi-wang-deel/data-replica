# int_deel_it_mdm_costs

{% docs int_deel_it_mdm_costs__invoice_entry_id %}
Unique identifier for the invoice entry that contains MDM services. Links to the source invoice entry record.
{% enddocs %}

{% docs int_deel_it_mdm_costs__mdm_cost_usd %}
Calculated MDM cost in USD based on quantity thresholds. The formula applies different cost structures:
- Base cost: minimum of 27 USD or calculated tiered cost
- Tiered calculation: ((quantity - 50) / 200) * 25 + 25 for quantities over 50
- Additional monthly cost: ((quantity - 50) / 200) * 50 + 50, divided by 12
- Per-unit cost: quantity * 3 USD
{% enddocs %}
