# int_deel_it_misc_service_costs

{% docs int_deel_it_misc_service_costs__invoice_entry_id %}
Unique identifier for the invoice entry that contains non-Hofy device charges. Links to the source invoice entry record.
{% enddocs %}

{% docs int_deel_it_misc_service_costs__non_hofy_device_charge_cost_usd %}
Calculated cost in USD for managing non-Hofy devices. The calculation applies a 50% cost rate to the invoice amount (price_amount * quantity * 0.5) and converts to USD using the applicable exchange rate for the invoice date and currency.
{% enddocs %}
