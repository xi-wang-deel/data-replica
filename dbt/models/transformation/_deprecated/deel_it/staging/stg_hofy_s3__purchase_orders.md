{% docs stg_hofy_s3__purchase_orders__hofy_subsidiary_id %}
UUID for the hofy legal entity that is procuring the item
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__id %}
Primary key, UUID for the purchase order
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__supplier_id %}
Foreign key UUId the for supplier this item is being procured from
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__to_warehouse_id %}
Foreign key for the warehouse this item is being procured to
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__delivery_time %}
Number of days we expect till this order is delivered
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__estimated_receive_on %}
Date the supplier said we should receive the item
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__handling_cost_amount %}
Total cost to deliver the order
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__handling_cost_amount_gbp %}
Total cost to deliver the order in GBP
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__handling_cost_amount_usd %}
Total cost to deliver the order in USD
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__handling_cost_currency %}
Currency for handling_cost
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__has_at_least_one_device %}
Whether this order contains at least one device (e.g. laptop)
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__hofy_subsidiary_name %}
Name for the hofy legal entity that is procuring the item
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__is_dropship %}
Whether the item is being procured as drop ship, in which case it will go straight to the customer. Happens mostly in countries where we don't have a warehouse and only do small volumes.
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__is_main_hofy_warehouse %}
Whether this item is being procured to one of the 3 warehouses hofy runs directly
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__is_warehouse_in_core_country %}
Whether the warehouse being procured to is in a core country
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__ordered_on %}
Date we placed the order with the supplier
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__pending_receipt_on %}
Date when the supplier acknowledged receipt of the order
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__processing_time %}
Number of days we expect the supplier to take before they dispatch the order to us
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__purchase_order_reference %}
Free text reference for the order
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__shipment_booked_on %}
Date the shipment to bring the items to us was booked
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__shipment_completed_on %}
Date the order arrived at our warehouse (delivery) or the customer (dropship)
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__shipment_from_type %}
The shipment type of the supplier, should always be supplier or null
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__shipment_to_type %}
Shipment to type. Null if our warehouse, user if a dropship.
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__shipment_type %}
Whether the order is delivery (to our warehouse) or dropship (direct to customer)
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__shipment_with_courier_on %}
Date the courier picked up the shipment
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__status %}
Overall status of the order e.g. cancelled, completed
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__supplier_billing_country_code %}
Country code for the suppliers billing address
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__supplier_billing_country_name %}
Country name for the suppliers billing address
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__supplier_name %}
Name of the supplier
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__supplier_name_top_20 %}
Name of the supplier limited to top 20 for use in the visualisation layer
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__total_net_price_amount %}
Total net price of the order account for handling and tax
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__total_net_price_amount_gbp %}
Total net price of the order account for handling and tax in GBP
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__total_net_price_amount_usd %}
Total net price of the order account for handling and tax in USD
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__total_net_price_currency %}
Currency for total_net_price
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__warehouse_country_code %}
Country code of the warehouse the item is being procured to
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__warehouse_country_name %}
Country name of the warehouse the item is being procured to
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__warehouse_country_region %}
Region name of the warehouse the item is being procured to
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__warehouse_name %}
Name of the warehouse the item is being procured to
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__approved_at %}
Date the purchase order was approved by the hofy team
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__created_at %}
Date the purchase order was created in the system
{% enddocs %}

{% docs stg_hofy_s3__purchase_orders__declined_at %}
Date the purchase order was declined by the hofy team
{% enddocs %}


