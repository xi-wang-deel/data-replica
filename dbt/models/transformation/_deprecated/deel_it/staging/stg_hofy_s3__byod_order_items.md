# stg_hofy_s3__byod_order_items 
{% docs stg_hofy_s3__byod_order_items_byod_order_item_id %}
Unique ID for each set of items. 
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_byod_order_id %}
Identifier linking this line item to the Bring Your Own Device (BYOD) order.
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_storage_fee_amount %}
The calculated amount charged for storing the device.
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_storage_fee_currency %}
The currency code (e.g., USD, EUR) for the storage_fee_amount.
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_unit_purchase_price_amount %}
The purchase price amount for a single unit of the item.
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_unit_purchase_price_currency %}
The currency code (e.g., USD, EUR) for the unit_purchase_price_amount.
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_grace_period_in_months %}
The duration (in months) after receipt before storage fees apply.
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_expected_quantity %}
The total quantity of this item type originally expected in the order.
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_received_quantity %}
The quantity of this item type that has been physically received so far.
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_outstanding_quantity %}
The quantity of this item type still pending receipt (Expected - Received).
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_order_reference %}
A customer-facing or external reference identifier for the order.
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_status %}
The current status of this specific order set (completed, cancelled, with courier)
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_created_at %}
Timestamp indicating when this order set was created.
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_completed_at %}
Timestamp indicating when this order set was fully received or fulfilled.
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_cancelled_at %}
Timestamp indicating when this order set was cancelled.
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_updated_at %}
Timestamp indicating the last time this record was modified.
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_estimated_receive_on %}
The estimated date when the item(s) are expected to be received at the warehouse.
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_partially_received_at %}
Timestamp indicating when the first part of the quantity for this set was received (if applicable).
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_with_courier_at %}
Timestamp indicating when the shipment containing this item was handed over to the courier.
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_courier_reference %}
The tracking number or reference code provided by the courier service.
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_tracking_link %}
A URL link to track the shipment's progress with the courier.
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_variant_id %}
Unique identifier for the specific product variant
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_os %}
Operating system for the product variant
{% enddocs %}


{% docs stg_hofy_s3__byod_order_items_sku %}
Stock Keeping Unit (SKU) identifier for the product variant.
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_variant_style %}
Description of the specific style attributes of the variant
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_product_name %}
The general name of the product.
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_product_brand %}
Brand of the product — Apple, Lenovo etc. 
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_product_category %}
The category the product belongs to (e.g., Laptop, Keyboard etc).
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_warehouse_id %}
Unique identifier for the warehouse associated with this item/order line.
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_warehouse_name %}
The human-readable name of the warehouse.
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_is_warehouse_in_core_country %}
Boolean flag indicating if the warehouse is located in one of the company's core operational countries.
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_is_main_hofy_warehouse %}
Boolean flag indicating if this warehouse is a primary, Hofy-operated facility.
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_warehouse_country_code %}
The 2 letter country code (e.g., US, GB, DE) of the country where the warehouse is located.
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_warehouse_country_name %}
The full country name (e.g., United States, United Kingdom, Germany) of the country where the warehouse is located.
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_warehouse_country_region %}
The geographical or administrative region (e.g., Europe, North America, APAC) where the warehouse is located.
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_organization_id %}
Unique identifier for the customer organization associated with the order.
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_organization_name %}
The name of the customer organization.
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_deel_uuid %}
Unique identifier linking this record to a corresponding entity for Deel IT migrated organizations. To be used with is_deel_it_ready if retrieving only fully migrated and synced organizations. 
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_is_deel_it_ready %}
Boolean flag or status indicating Deel IT configuration and sync status. 
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_deel_last_updated_at %}
Timestamp indicating the last time synced across Deel IT and Hofy.
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_organization_type %}
The classification or type of the customer organization associated with the order.
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_organization_status %}
The current contractual status of the customer organization (e.g., Active, Trial etc.).
{% enddocs %}

{% docs stg_hofy_s3__byod_order_items_byod_order_public_id %}
Public ID for the BYOD order
{% enddocs %}