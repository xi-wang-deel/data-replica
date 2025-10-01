# int_deel_it_contract_addons_base

{% docs int_deel_it_contract_addons_base__contract_addon_id %}
Unique identifier for the contract addon. Primary key for addon-specific data.
{% enddocs %}

{% docs int_deel_it_contract_addons_base__addon_id %}
Addon master identifier. Links to addon master data (name, premium status).
{% enddocs %}

{% docs int_deel_it_contract_addons_base__rental_contract_id %}
Rental contract identifier this addon is associated with. Null for non-rental addons.
{% enddocs %}

{% docs int_deel_it_contract_addons_base__management_contract_id %}
Management contract identifier this addon is associated with. Null for non-management addons.
{% enddocs %}

{% docs int_deel_it_contract_addons_base__purchase_contract_id %}
Purchase contract identifier this addon is associated with. Null for non-purchase addons.
{% enddocs %}

{% docs int_deel_it_contract_addons_base__addon_type %}
Type of addon service or product. Categorizes the addon functionality.
{% enddocs %}

{% docs int_deel_it_contract_addons_base__addon_items %}
Items associated with this addon. May contain multiple item identifiers.
{% enddocs %}

{% docs int_deel_it_contract_addons_base__addon_name %}
Name of the addon as configured for this specific contract.
{% enddocs %}

{% docs int_deel_it_contract_addons_base__is_premium %}
Boolean flag indicating if this addon is considered premium. Affects pricing and availability.
{% enddocs %}

{% docs int_deel_it_contract_addons_base__payment_schema %}
Payment structure for this addon. Defines how the addon is billed.
{% enddocs %}

{% docs int_deel_it_contract_addons_base__duration %}
Duration of the addon service in months or other time units.
{% enddocs %}

{% docs int_deel_it_contract_addons_base__price_amount %}
Total price amount for this addon.
{% enddocs %}

{% docs int_deel_it_contract_addons_base__price_currency %}
Currency code for the price amount (e.g., 'EUR', 'USD').
{% enddocs %}

{% docs int_deel_it_contract_addons_base__unit_price_amount %}
Price per unit for this addon.
{% enddocs %}

{% docs int_deel_it_contract_addons_base__unit_price_currency %}
Currency code for the unit price amount.
{% enddocs %}

{% docs int_deel_it_contract_addons_base__addon_active_at %}
Date when this addon becomes active.
{% enddocs %}

{% docs int_deel_it_contract_addons_base__addon_end_at %}
Date when this addon ends or expires.
{% enddocs %}

{% docs int_deel_it_contract_addons_base__addon_master_name %}
Name of the addon from the master addon table.
{% enddocs %}

{% docs int_deel_it_contract_addons_base__addon_master_is_premium %}
Premium status flag from the master addon table.
{% enddocs %}
