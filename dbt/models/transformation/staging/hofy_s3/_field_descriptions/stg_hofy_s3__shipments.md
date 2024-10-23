{% docs stg_hofy_s3__shipments__from_address_id %}
Foreign key for the address where this shipment is being picked up. Includes warehouse addresses.
{% enddocs %}

{% docs stg_hofy_s3__shipments__from_user_id %}
Foreign key for the user this is being collected from. Null if not being collected from a user.
{% enddocs %}

{% docs stg_hofy_s3__shipments__from_warehouse_id %}
Foreign key for the warehouse this is being collected from. Null if not being collected from a warehouse.
{% enddocs %}

{% docs stg_hofy_s3__shipments__id %}
Primary key for this shipment
{% enddocs %}

{% docs stg_hofy_s3__shipments__public_id %}
Public ID for this shipment as shown in admin
{% enddocs %}

{% docs stg_hofy_s3__shipments__shipment_tracking_external_id %}
External system ID provided by courier company where available 
{% enddocs %}

{% docs stg_hofy_s3__shipments__to_address_id %}
Foreign key for the address where this shipment is being delivered to. Includes warehouse addresses.
{% enddocs %}

{% docs stg_hofy_s3__shipments__to_user_id %}
Foreign key for the user this is being delivered to. Null if not being delivered to a user.
{% enddocs %}

{% docs stg_hofy_s3__shipments__to_warehouse_id %}
Foreign key for the warehouse this is being delivered to. Null if not being delivered to a warehouse.
{% enddocs %}

{% docs stg_hofy_s3__shipments__warehouse_id %}
If a warehouse is either the origin or destination of this shipment (which is only not true in a user to user transfer) what was the ID of that warehouse.
{% enddocs %}

{% docs stg_hofy_s3__shipments__backorder_on %}
Date backorder was placed. This happened when someone orders something we dont have in stock and we need to wait till it arrives at our warehouse before we can ship it. Its included here for end to end process analysis.
{% enddocs %}

{% docs stg_hofy_s3__shipments__booked_on %}
Date the shipment was booked. This is NOT the date the pickup is happening, for that see scheduled_on
{% enddocs %}

{% docs stg_hofy_s3__shipments__completed_on %}
When the shipment was completed
{% enddocs %}

{% docs stg_hofy_s3__shipments__courier %}
Name of the courier company
{% enddocs %}

{% docs stg_hofy_s3__shipments__courier_reference %}
Text reference string for the shipment provided by the courier
{% enddocs %}

{% docs stg_hofy_s3__shipments__estimate_end_on %}
When we expect the shipment to be delivered
{% enddocs %}

{% docs stg_hofy_s3__shipments__estimate_start_on %}
When we expect the shipment to be picked up
{% enddocs %}

{% docs stg_hofy_s3__shipments__estimated_availability_end_on %}
If the item was a backorder this gives the end of the time window when we believed we should be able to get the item in stock
{% enddocs %}

{% docs stg_hofy_s3__shipments__estimated_availability_start_on %}
If the item was a backorder this gives the start of the time window when we believed we should be able to get the item in stock
{% enddocs %}

{% docs stg_hofy_s3__shipments__from_country %}
Country code where the shipment is being picked up
{% enddocs %}

{% docs stg_hofy_s3__shipments__from_country_is_core %}
Whether the country of pickup is a core country
{% enddocs %}

{% docs stg_hofy_s3__shipments__from_country_name %}
Country name where the shipment is being picked up
{% enddocs %}

{% docs stg_hofy_s3__shipments__from_country_region %}
Region name where the shipment is being picked up
{% enddocs %}

{% docs stg_hofy_s3__shipments__from_type %}
Whether pickup is from a user or a warehouse
{% enddocs %}

{% docs stg_hofy_s3__shipments__hofy_warehouse_type %}
Warehouse type either main hofy warehouse or partner
{% enddocs %}

{% docs stg_hofy_s3__shipments__is_hofy_warehouse %}
Whether the warehouse is operated by hofy or operated on behalf of hofy by another company
{% enddocs %}

{% docs stg_hofy_s3__shipments__is_main_hofy_warehouse %}
Whether the warehouse is operated by hofy
{% enddocs %}

{% docs stg_hofy_s3__shipments__is_warehouse_in_core_country %}
Whether the warehouse is in a core country
{% enddocs %}

{% docs stg_hofy_s3__shipments__last_shipment_tracking_update_estimated_date_of_arrival %}
Latest update for estimated date of arrival
{% enddocs %}

{% docs stg_hofy_s3__shipments__last_shipment_tracking_update_is_late %}
Latest update for whether this shipment is running late
{% enddocs %}

{% docs stg_hofy_s3__shipments__last_shipment_tracking_update_location %}
Latest update on the shipments location
{% enddocs %}

{% docs stg_hofy_s3__shipments__last_shipment_tracking_update_message %}
Free text message from latest shipment update
{% enddocs %}

{% docs stg_hofy_s3__shipments__last_shipment_tracking_update_status %}
Latest update on the shipment status
{% enddocs %}

{% docs stg_hofy_s3__shipments__latest_with_courier_on %}
Latest updated on when the courier picked up the shipment
{% enddocs %}

{% docs stg_hofy_s3__shipments__scheduled_on %}
Latest update for when the shipment should be picked up. Different from latest_wth_courier on if the courier is late.
{% enddocs %}

{% docs stg_hofy_s3__shipments__shipment_class %}
Shipment class standard or express
{% enddocs %}

{% docs stg_hofy_s3__shipments__shipment_tracking_provider %}
Provider name for the shipment tracking
{% enddocs %}

{% docs stg_hofy_s3__shipments__shipment_type %}
Type of shipment. Can be delivery, dropshipping, collection, transfer.
{% enddocs %}

{% docs stg_hofy_s3__shipments__status %}
Current status for the shipment e.g. completed.
{% enddocs %}

{% docs stg_hofy_s3__shipments__to_country %}
Country code the shipment is being delivered to
{% enddocs %}

{% docs stg_hofy_s3__shipments__to_country_is_core %}
Whether the shipment is going to a core country
{% enddocs %}

{% docs stg_hofy_s3__shipments__to_country_name %}
Country name the shipment is being delivered to
{% enddocs %}

{% docs stg_hofy_s3__shipments__to_country_region %}
Region name the shipment is being delivered to
{% enddocs %}

{% docs stg_hofy_s3__shipments__to_type %}
Type of receipient. Either warehouse or user.
{% enddocs %}

{% docs stg_hofy_s3__shipments__tracking_link %}
Link to the couriers shipment status web page.
{% enddocs %}

{% docs stg_hofy_s3__shipments__warehouse_country_name %}
Country name of the warehouse. Null if no warehouse involved (transfer user to user).
{% enddocs %}

{% docs stg_hofy_s3__shipments__warehouse_country_region %}
Region name of the warehouse. Null if no warehouse involved (transfer user to user).
{% enddocs %}

{% docs stg_hofy_s3__shipments__warehouse_name %}
Name of the warehouse. Null if no warehouse involved (transfer user to user).
{% enddocs %}

{% docs stg_hofy_s3__shipments__with_courier_on %}
When the courier picked up the shipment.
{% enddocs %}

{% docs stg_hofy_s3__shipments__created_at %}
When the system created the shipment record in the database.
{% enddocs %}

{% docs stg_hofy_s3__shipments__shipment_tracking_created_at %}
When the shipment tracking was created
{% enddocs %}

{% docs stg_hofy_s3__shipments__shipment_tracking_updated_at %}
When the shipment tracking data was last updated
{% enddocs %}

{% docs stg_hofy_s3__shipments__updated_date %}
When the shipment was most recently updated by the system, not necessarly because a person did something.
{% enddocs %}
