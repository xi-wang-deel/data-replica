# int_deel_it_warranty_costs

{% docs int_deel_it_warranty_costs__contract_id %}
Unique identifier for the contract that has warranty coverage. Links to the source contract record.
{% enddocs %}

{% docs int_deel_it_warranty_costs__rental_contract_id %}
Identifier for the rental contract that has warranty coverage. Null for purchase-only contracts.
{% enddocs %}

{% docs int_deel_it_warranty_costs__purchase_contract_id %}
Identifier for the purchase contract that has warranty coverage. Null for rental-only contracts.
{% enddocs %}

{% docs int_deel_it_warranty_costs__procurement_amount %}
Original procurement amount in the source currency when the item was first acquired.
{% enddocs %}

{% docs int_deel_it_warranty_costs__country_multiplier %}
Geographic multiplier applied to warranty costs based on country-specific factors.
{% enddocs %}

{% docs int_deel_it_warranty_costs__warranty_price %}
Price of the warranty addon if purchased separately. Null for bundled warranties.
{% enddocs %}

{% docs int_deel_it_warranty_costs__service_cost_prc_of_purchase %}
Percentage of procurement amount used to calculate unbundled warranty service costs.
{% enddocs %}

{% docs int_deel_it_warranty_costs__fx_rate_to_usd %}
Foreign exchange rate used to convert procurement currency to USD on the contract creation date.
{% enddocs %}

{% docs int_deel_it_warranty_costs__rental_length %}
Length of the rental contract in months. Null for purchase contracts.
{% enddocs %}

{% docs int_deel_it_warranty_costs__warranty_months %}
Duration of warranty coverage in months based on product category.
{% enddocs %}

{% docs int_deel_it_warranty_costs__warranty_failure_severity %}
Multiplier for warranty failure costs based on product category and device type.
{% enddocs %}

{% docs int_deel_it_warranty_costs__failure_rate %}
Expected failure rate for the product category and rental length combination.
{% enddocs %}

{% docs int_deel_it_warranty_costs__has_purchased_unbundled_warranty %}
Boolean flag indicating whether the contract has a purchased unbundled warranty addon.
{% enddocs %}

{% docs int_deel_it_warranty_costs__unbundled_warranty_cost_usd %}
Calculated cost for purchased warranty addons in USD. Formula: service_cost_prc_of_purchase * procurement_amount * fx_rate_to_usd * country_multiplier.
{% enddocs %}

{% docs int_deel_it_warranty_costs__bundled_warranty_cost_usd %}
Calculated cost for bundled warranties in USD. Only applies when rental_length >= warranty_months.
Formula: failure_rate * warranty_failure_severity * procurement_amount * fx_rate_to_usd.
{% enddocs %}

{% docs int_deel_it_warranty_costs__warranty_cost_usd %}
Final warranty cost in USD. Uses unbundled cost if purchased, otherwise bundled cost.
{% enddocs %}
