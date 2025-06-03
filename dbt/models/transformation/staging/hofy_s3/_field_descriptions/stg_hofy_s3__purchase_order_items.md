# stg_hofy_s3__purchase_order_items

{% docs stg_hofy_s3__purchase_order_items__hofy_subsidiary_id %}
UUID for the hofy legal entity that is procuring the item
{% enddocs %}

{% docs stg_hofy_s3__purchase_order_items__id %}
Primary Key, identifier for the procurement event for this line item
{% enddocs %}

{% docs stg_hofy_s3__purchase_order_items__purchase_order_id %}
Foreign key for the purchase order of which this line item is a member
{% enddocs %}

{% docs stg_hofy_s3__purchase_order_items__supplier_id %}
Foreign key UUId the for supplier this item is being procured from
{% enddocs %}

{% docs stg_hofy_s3__purchase_order_items__variant_id %}
Foreign key to identify which variant is being procured
{% enddocs %}

{% docs stg_hofy_s3__purchase_order_items__warehouse_id %}
Foreign key for the warehouse this item is being procured to
{% enddocs %}

{% docs stg_hofy_s3__purchase_order_items__estimated_receive_on %}
Date the supplier said we should receive the item
{% enddocs %}

{% docs stg_hofy_s3__purchase_order_items__hofy_subsidiary_name %}
Name for the hofy legal entity that is procuring the item
{% enddocs %}

{% docs stg_hofy_s3__purchase_order_items__is_dropship %}
Whether the item is being procured as drop ship, in which case it will go straight to the customer. Happens mostly in countries where we don't have a warehouse and only do small volumes.
{% enddocs %}

{% docs stg_hofy_s3__purchase_order_items__is_main_hofy_warehouse %}
Whether this item is being procured to one of the 3 warehouses hofy runs directly
{% enddocs %}

{% docs stg_hofy_s3__purchase_order_items__is_warehouse_in_core_country %}
Whether the warehouse being procured to is in a core country
{% enddocs %}

{% docs stg_hofy_s3__purchase_order_items__ordered_on %}
Date we placed the order with the supplier
{% enddocs %}

{% docs stg_hofy_s3__purchase_order_items__parent_product_category %}
Parent product category for the item
{% enddocs %}

{% docs stg_hofy_s3__purchase_order_items__price_amount %}
Total price of buying this line item exc tax. If quantity is more than 1 then price_amount = unit_price_amount * quantity
{% enddocs %}

{% docs stg_hofy_s3__purchase_order_items__price_amount_usd %}
Total price of buying this line item exc tax. Likewise, if quantity is more than 1 then price_amount = unit_price_amount * quantity. This is just that but in USD. 
{% enddocs %}

{% docs stg_hofy_s3__purchase_order_items__product_brand %}
Brand of the item being purchased
{% enddocs %}

{% docs stg_hofy_s3__purchase_order_items__product_category %}
Category of the item being purchased
{% enddocs %}

{% docs stg_hofy_s3__purchase_order_items__product_name %}
Name of the item being purchased
{% enddocs %}

{% docs stg_hofy_s3__purchase_order_items__purchase_order_currency %}
Currency in which the purchase is being made
{% enddocs %}

{% docs stg_hofy_s3__purchase_order_items__purchase_order_reference %}
Free text field to describe the order
{% enddocs %}

{% docs stg_hofy_s3__purchase_order_items__quantity %}
Quantity of items being procured
{% enddocs %}

{% docs stg_hofy_s3__purchase_order_items__received_quantity %}
Actual number of items received. Different from quantity e.g. when the supplier had insufficient stock or sent the wrong number in error.
{% enddocs %}

{% docs stg_hofy_s3__purchase_order_items__sku %}
SKU of the item being procured
{% enddocs %}

{% docs stg_hofy_s3__purchase_order_items__status %}
Status of the item being ordered e.g. whether received yet or not
{% enddocs %}

{% docs stg_hofy_s3__purchase_order_items__supplier_billing_country_code %}
Country code for the suppliers billing address
{% enddocs %}

{% docs stg_hofy_s3__purchase_order_items__supplier_billing_country_name %}
Country name for the suppliers billing address
{% enddocs %}

{% docs stg_hofy_s3__purchase_order_items__supplier_name %}
Name of the supplier
{% enddocs %}

{% docs stg_hofy_s3__purchase_order_items__supplier_name_top_20 %}
Name of the supplier limited to top 20 for use in the visualisation layer
{% enddocs %}

{% docs stg_hofy_s3__purchase_order_items__unit_price_amount %}
Unit price of the item, per unit
{% enddocs %}

{% docs stg_hofy_s3__purchase_order_items__unit_price_amount_usd %}
Unit price of the item, per unit, but in USD. 
{% enddocs %}

{% docs stg_hofy_s3__purchase_order_items__variant_style %}
Style of the variant, explains how it is different from the product type. E.g. with laptops it might be a keyboard variant. 
{% enddocs %}

{% docs stg_hofy_s3__purchase_order_items__warehouse_country_code %}
Country code of the warehouse the item is being procured to
{% enddocs %}

{% docs stg_hofy_s3__purchase_order_items__warehouse_country_name %}
Country name of the warehouse the item is being procured to
{% enddocs %}

{% docs stg_hofy_s3__purchase_order_items__warehouse_country_region %}
Region name of the warehouse the item is being procured to
{% enddocs %}

{% docs stg_hofy_s3__purchase_order_items__warehouse_name %}
Name of the warehouse the item is being procured to
{% enddocs %}

{% docs stg_hofy_s3__purchase_order_items__warranty %}
Warranty status of the items being procured
{% enddocs %}
