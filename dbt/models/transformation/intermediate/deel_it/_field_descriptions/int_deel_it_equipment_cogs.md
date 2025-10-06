# int_deel_it_equipment_cogs

{% docs int_deel_it_equipment_cogs__contract_id %}
Unique identifier for the contract that this COGS record represents.
{% enddocs %}

{% docs int_deel_it_equipment_cogs__item_id %}
Unique identifier for the equipment item that this COGS record represents.
{% enddocs %}

{% docs int_deel_it_equipment_cogs__cogs_contract_type %}
Type of contract for COGS calculation: 'rental' for rental contracts or 'purchase' for purchase contracts.
{% enddocs %}

{% docs int_deel_it_equipment_cogs__service_cost_type %}
Type of service cost if applicable (e.g., 'setup', 'maintenance', 'support').
{% enddocs %}

{% docs int_deel_it_equipment_cogs__rental_contract_id %}
For rental contracts, the ID of the rental contract. Null for purchase contracts.
{% enddocs %}

{% docs int_deel_it_equipment_cogs__fx_rate %}
Foreign exchange rate used to convert procurement currency to USD.
{% enddocs %}

{% docs int_deel_it_equipment_cogs__purchase_contract_id %}
For purchase contracts, the ID of the purchase contract. Null for rental contracts.
{% enddocs %}

{% docs int_deel_it_equipment_cogs__contract_addon_id %}
ID of the contract addon if this COGS record is associated with a service addon.
{% enddocs %}

{% docs int_deel_it_equipment_cogs__invoice_entry_id %}
ID of the invoice entry associated with this COGS record for billing purposes.
{% enddocs %}

{% docs int_deel_it_equipment_cogs__procurement_amount_usd %}
Cost of procuring the equipment item, converted to USD using the applicable exchange rate.
{% enddocs %}

{% docs int_deel_it_equipment_cogs__expected_residual_value_usd %}
Expected residual value of the equipment at end of contract, converted to USD.
{% enddocs %}

{% docs int_deel_it_equipment_cogs__npv_residual_value_usd %}
Net Present Value of the residual value, converted to USD.
{% enddocs %}

{% docs int_deel_it_equipment_cogs__end_of_contract_purchase_cost_usd %}
Cost associated with end-of-contract purchase transactions in USD.
{% enddocs %}

{% docs int_deel_it_equipment_cogs__avg_other_cost_usd %}
Average other costs for the product category, standardized across contracts.
{% enddocs %}

{% docs int_deel_it_equipment_cogs__clearance_cost_usd %}
Cost of clearing and disposing of equipment at the end of rental contracts in USD.
{% enddocs %}

{% docs int_deel_it_equipment_cogs__financing_cost_usd %}
Cost of providing financing for rental contracts in USD.
{% enddocs %}

{% docs int_deel_it_equipment_cogs__service_cost_usd %}
Cost of providing service addons in USD.
{% enddocs %}

{% docs int_deel_it_equipment_cogs__warranty_cost_usd %}
Cost of providing warranty addons in USD.
{% enddocs %}

{% docs int_deel_it_equipment_cogs__laptop_config_cost_usd %}
Cost of configuring laptops before delivery in USD.
{% enddocs %}

{% docs int_deel_it_equipment_cogs__other_cost_usd %}
Other miscellaneous costs not categorized elsewhere in USD.
{% enddocs %}

{% docs int_deel_it_equipment_cogs__custom_shipping_cost_usd %}
Cost of custom shipping arrangements in USD.
{% enddocs %}

{% docs int_deel_it_equipment_cogs__custom_sourcing_cost_usd %}
Cost of custom sourcing items for customers in USD.
{% enddocs %}

{% docs int_deel_it_equipment_cogs__express_shipping_cost_usd %}
Cost of express shipping services in USD.
{% enddocs %}

{% docs int_deel_it_equipment_cogs__redistribution_fee_cost_usd %}
Cost of redistributing equipment between users in USD.
{% enddocs %}

{% docs int_deel_it_equipment_cogs__repair_cost_usd %}
Cost of repairing equipment, estimated on a global rate in USD.
{% enddocs %}

{% docs int_deel_it_equipment_cogs__replacement_cost_usd %}
Cost of replacing equipment, estimated on a global rate in USD.
{% enddocs %}
