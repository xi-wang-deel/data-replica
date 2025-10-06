{% docs stg_hofy_s3__purchase_contracts__contract_id %}
Foreign key for the contract that this purchase contract fulfils
{% enddocs %}

{% docs stg_hofy_s3__purchase_contracts__id %}
Primary key for this purchase contract
{% enddocs %}

{% docs stg_hofy_s3__purchase_contracts__variant_id %}
Variant ID for the item ordered by this contract
{% enddocs %}

{% docs stg_hofy_s3__purchase_contracts__country_multiplier %}
Country multiplier used to compute the price. We charge different amounts in different countries to account for the cost of sourcing items in that country.
{% enddocs %}

{% docs stg_hofy_s3__purchase_contracts__initial_service_addon_duration %}
If a service addon was bought with the contract then how long in months the service addon was for at time of purchase
{% enddocs %}

{% docs stg_hofy_s3__purchase_contracts__latest_service_addon_duration %}
If a service addon was bought with the contract then how long in months the service addon was for adjusted for later contract changes
{% enddocs %}

{% docs stg_hofy_s3__purchase_contracts__manufacturer_part_code %}
Custom field used by procurement to indicate if the item was custom order
{% enddocs %}

{% docs stg_hofy_s3__purchase_contracts__parent_product_category %}
Parent product category of the item ordered
{% enddocs %}

{% docs stg_hofy_s3__purchase_contracts__price_amount %}
Price charged for the purchase
{% enddocs %}

{% docs stg_hofy_s3__purchase_contracts__price_currency %}
Currency for price amount
{% enddocs %}

{% docs stg_hofy_s3__purchase_contracts__procurement_amount %}
How much Hofy paid to procure the item
{% enddocs %}

{% docs stg_hofy_s3__purchase_contracts__procurement_currency %}
Currency for procurement amount
{% enddocs %}

{% docs stg_hofy_s3__purchase_contracts__product_brand %}
Brand of the item purchased
{% enddocs %}

{% docs stg_hofy_s3__purchase_contracts__product_category %}
Product category of the item purchased
{% enddocs %}

{% docs stg_hofy_s3__purchase_contracts__product_name %}
Product name of the item purchased
{% enddocs %}

{% docs stg_hofy_s3__purchase_contracts__product_operating_system %}
Operating system of the item purchase, null if not relevant
{% enddocs %}

{% docs stg_hofy_s3__purchase_contracts__product_tier %}
Product tier of the item ordered high medium or low. 
{% enddocs %}

{% docs stg_hofy_s3__purchase_contracts__purchased_on %}
Date the item was purchased
{% enddocs %}

{% docs stg_hofy_s3__purchase_contracts__sku %}
SKU code of the item purchased
{% enddocs %}

{% docs stg_hofy_s3__purchase_contracts__status %}
Status of the purchase contract, can be pending or purchased
{% enddocs %}

{% docs stg_hofy_s3__purchase_contracts__storefront_fee %}
Storefront fee charged for the purchase as a percentage of the item price
{% enddocs %}

{% docs stg_hofy_s3__purchase_contracts__unit_price_amount %}
Unit price of the item ordered. This is base price x country multiplier
{% enddocs %}

{% docs stg_hofy_s3__purchase_contracts__variant_style %}
Style of the variant of the item ordered e.g. keyboard region country
{% enddocs %}
