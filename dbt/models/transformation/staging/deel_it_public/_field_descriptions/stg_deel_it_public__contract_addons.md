# stg_deel_it_public__contract_addons

{% docs stg_deel_it_public__contract_addons__id %}
TBD
{% enddocs %}

{% docs stg_deel_it_public__contract_addons__active_on %}
Date when the addon service becomes active and starts providing services. This marks the beginning of the addon service period. Can be null if the addon is not yet active.
{% enddocs %}

{% docs stg_deel_it_public__contract_addons__addon_id %}
TBD
{% enddocs %}

{% docs stg_deel_it_public__contract_addons__addon_type %}
TBD
{% enddocs %}

{% docs stg_deel_it_public__contract_addons__addon_name %}
Name of the addon service as configured in the addon master record. This is the human-readable name for the specific addon service being provided. This field was added to provide direct access to addon names without requiring joins to the addons table.
{% enddocs %}

{% docs stg_deel_it_public__contract_addons__addon_items %}
JSON array containing the specific items or services included in this addon. This field provides detailed information about what items are covered by the addon service, including quantities, specifications, or service details. Used for granular tracking of addon contents and billing calculations.
{% enddocs %}

{% docs stg_deel_it_public__contract_addons__is_premium %}
TBD
{% enddocs %}

{% docs stg_deel_it_public__contract_addons__rental_contract_id %}
TBD
{% enddocs %}

{% docs stg_deel_it_public__contract_addons__purchase_contract_id %}
TBD
{% enddocs %}

{% docs stg_deel_it_public__contract_addons__management_contract_id %}
TBD
{% enddocs %}

{% docs stg_deel_it_public__contract_addons__price_amount %}
TBD
{% enddocs %}

{% docs stg_deel_it_public__contract_addons__duration %}
TBD
{% enddocs %}

{% docs stg_deel_it_public__contract_addons__price_currency %}
TBD
{% enddocs %}

{% docs stg_deel_it_public__contract_addons__payment_schema %}
TBD
{% enddocs %}

{% docs stg_deel_it_public__contract_addons__unit_price_amount %}
Unit price amount for individual items or services within the addon. This represents the per-unit cost when the addon involves multiple items or services. This field was added to support granular pricing analysis for addon services.
{% enddocs %}

{% docs stg_deel_it_public__contract_addons__unit_price_currency %}
Currency code for the unit price. Examples: 'USD', 'EUR', 'GBP'. Follows ISO 4217 currency codes. Must match the currency used for unit-level billing. This field was added to support multi-currency unit pricing.
{% enddocs %}

{% docs stg_deel_it_public__contract_addons__end_at %}
Date when the addon service ends or expires. This marks the end of the addon service period and when billing stops. Can be null if the addon has no defined end date. This field was added to support addon lifecycle tracking and billing period calculations.
{% enddocs %}

{% docs stg_deel_it_public__contract_addons__discount %}
TBD
{% enddocs %} 