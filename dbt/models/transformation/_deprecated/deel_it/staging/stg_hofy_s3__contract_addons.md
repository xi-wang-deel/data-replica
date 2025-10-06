{% docs stg_hofy_s3__contract_addons__addon_id %}
Foreign Key for the addons table. Contract addons are the bought instances of addons, while the addons type lists the addon types (the dimension)
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__billing_entity_id %}
UUID for the billing entity buying the contract addon
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__contract_id %}
Foreign key for the contract for which this addon was bought. Addons can only be bought for contracts, they cannot be stand alone.
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__hofy_subsidiary_id %}
UUID for the hofy subsidiary from which the addon was bought.
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__id %}
Primary Key. Each row is one contract addon bought by one user for one contract.
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__organization_id %}
Organization buying the addon
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__purchase_contract_id %}
If addon was for a purchase contract, give its UUID
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__rental_contract_id %}
If addon was for a rental contract, give its UUID
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__active_on %}
Date the addon became active i.e. the coverage started
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__addon_name %}
Name of the addon e.g. Service 1 Year
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__addon_type %}
Type of addon, can be service or warranty
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__billing_entity_name %}
Name for the billing entity buying the contract addon
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__country_code %}
Country code of the user buying the addon
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__country_name %}
Country name of the user buying the addon
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__custom_discount %}
Percentage discount given to the customer when buying this addon
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__custom_discount_value_amount %}
Currency amount of discount given to the customer when buying this addon
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__duration %}
Duration of the addon in months today (can be updated post purchase)
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__hofy_subsidiary_name %}
Name of the hofy subsidiary from which the addon was bought
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__initial_duration %}
Duration of the addon in months at point of purchase (can be updated by later contractual changes)
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__is_core %}
Whether the customer buying the addon is in a Core Country
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__is_loaner_addon %}
Whether this addon includes the loaner service
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__is_premium %}
Whether the addon qualifies as premium
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__list_price %}
List price for the addon before any discounts
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__monthly_price_amount %}
Monthly price we'll charge for this addon
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__organization_name %}
Name of the organization buying this addon
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__payment_schema %}
How the customer will pay for the addon (upfront, annual, monthly)
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__payment_schema_discount %}
Percentage discount given to the customer in return for favourable payment schema. We give biggest discount if they pay upfront.
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__price_currency %}
Current in which the price is stored
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__region %}
Region of the user buying the addon
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__status %}
Current addon status (active, cancelled)
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__tcv %}
Booked TCV for the addon. This is the total revenue we expect to earn over its lifetime.
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__total_contract_current_value_amount %}
Current value for total revenue we expect to earn from this addon (same as TCV)
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__total_contract_current_value_currency %}
Currency code for total_contract_current_value_amount
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__total_contract_current_value_gbp %}
Current value in GBP for total revenue we expect to earn from this addon (not same as TCV)
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__total_contract_current_value_usd %}
Current value in USD for total revenue we expect to earn from this addon (same as TCV)
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__total_contract_initial_value_amount %}
Initial value for total revenue we expect to earn from this addon before any contract changes (same as TCV)
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__total_contract_initial_value_currency %}
Currency value for total_contract_initial_value_amount
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__total_contract_initial_value_gbp %}
Initial value in GBP for total revenue we expect to earn from this addon before any contract changes (same as TCV)
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__total_contract_initial_value_usd %}
Initial value in USD for total revenue we expect to earn from this addon before any contract changes (same as TCV)
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__total_discount %}
Total discount in currency of price_currency give for this addon
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__billing_end_date %}
The date we'll stop billing for this addon
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__billing_start_date %}
The date we'll start billing for this addon
{% enddocs %}

{% docs stg_hofy_s3__contract_addons__created_date %}
System date for when the record was first created
{% enddocs %}


