# stg_hofy_s3__assignments

{% docs stg_hofy_s3__assignments__collection_shipment_public_id %}
Public id for the collection shipment as shown on the admin panel.
{% enddocs %}

{% docs stg_hofy_s3__assignments__contract_id %}
Contract ID for which this was an assignment. Include all contract types (rental, purchase, management).
{% enddocs %}

{% docs stg_hofy_s3__assignments__delivery_address_id %}
UUID ID for the address to which this assignment is being delivered. Can be a user or a warehouse address.
{% enddocs %}

{% docs stg_hofy_s3__assignments__delivery_shipment_id %}
UUID ID for the shipment that delivered this item
{% enddocs %}

{% docs stg_hofy_s3__assignments__delivery_shipment_public_id %}
Public ID for the shipment that delivered this item
{% enddocs %}

{% docs stg_hofy_s3__assignments__id %}
Primary Key for all assignments
{% enddocs %}

{% docs stg_hofy_s3__assignments__item_id %}
ID for the item in this assignment.
{% enddocs %}

{% docs stg_hofy_s3__assignments__organization_id %}
Organization ID for the user to which this assignment applies.
{% enddocs %}

{% docs stg_hofy_s3__assignments__original_rental_contract_id %}
ID for the rental contract for the FIRST rental in the contract chain.
{% enddocs %}

{% docs stg_hofy_s3__assignments__public_id %}
Public ID for the assignment as shown on admin.
{% enddocs %}

{% docs stg_hofy_s3__assignments__public_item_id %}
Public ID for the item assigned as shown on admin.
{% enddocs %}

{% docs stg_hofy_s3__assignments__rental_contract_id %}
ID for the rental contract for this assignment. Where there are multiple rental contracts under one contract this is the current entrys ID.
{% enddocs %}

{% docs stg_hofy_s3__assignments__user_id %}
User to which the item was assigned.
{% enddocs %}

{% docs stg_hofy_s3__assignments__variant_id %}
Variant ID of the assigned item
{% enddocs %}

{% docs stg_hofy_s3__assignments__assigned_user_country_code %}
Country code for the users registered address
{% enddocs %}

{% docs stg_hofy_s3__assignments__assigned_user_country_is_core %}
Whether the country for the users registered address is in a Core Region
{% enddocs %}

{% docs stg_hofy_s3__assignments__assigned_user_country_name %}
Country name for the users registered address
{% enddocs %}

{% docs stg_hofy_s3__assignments__assigned_user_region %}
Region name for the users registered address
{% enddocs %}

{% docs stg_hofy_s3__assignments__assignment_exception %}
Any exception messages attached to the assignment
{% enddocs %}

{% docs stg_hofy_s3__assignments__assignment_notes %}
Free hand notes left by our fulfilment team on the assignment. Allows us to remember what happened.
{% enddocs %}

{% docs stg_hofy_s3__assignments__collection_shipment_booked_on %}
Date the collection shipment was booked, if this assigned is for a collection, null otherwise
{% enddocs %}

{% docs stg_hofy_s3__assignments__collection_shipment_completed_on %}
When the collection shipment completed ie when it arrived back at the warehouse. Null if not a collection assignment.
{% enddocs %}

{% docs stg_hofy_s3__assignments__collection_shipment_scheduled_on %}
When the item was scheduled to be picked up fromp the user. Null if not a collection assignment.

{% enddocs %}

{% docs stg_hofy_s3__assignments__collection_shipment_status %}
Status for the shipment if a collection assignment, created / booked / with_courier / completed.
{% enddocs %}

{% docs stg_hofy_s3__assignments__collection_shipment_type %}
Whether the collection was a collection (user to warehouse) or a transfer (user to user)
{% enddocs %}

{% docs stg_hofy_s3__assignments__collection_shipment_warehouse_country_in_core_country %}
Whether the warehouse the item was being collection to is in a Core Region.
{% enddocs %}

{% docs stg_hofy_s3__assignments__collection_shipment_warehouse_country_name %}
Country name the item was being collected to
{% enddocs %}

{% docs stg_hofy_s3__assignments__collection_shipment_warehouse_country_region %}
Regoin name the item was being collected to
{% enddocs %}

{% docs stg_hofy_s3__assignments__collection_shipment_warehouse_name %}
Name of the warehouse to which the item is being collected
{% enddocs %}

{% docs stg_hofy_s3__assignments__collection_shipment_with_courier_on %}
Date the collected item was picked up by the courier
{% enddocs %}

{% docs stg_hofy_s3__assignments__configuration_status %}
Current configuration status of pending, configured or completed
{% enddocs %}

{% docs stg_hofy_s3__assignments__delivered_on %}
When the item was delivered, if this was a delivery assignment
{% enddocs %}

{% docs stg_hofy_s3__assignments__delivery_shipment_booked_on %}
When the delivery was booked by our fulfilment team
{% enddocs %}

{% docs stg_hofy_s3__assignments__delivery_shipment_completed_on %}
When the delivery arrived at the customers address
{% enddocs %}

{% docs stg_hofy_s3__assignments__delivery_shipment_scheduled_on %}
When the delivery was scheduled to arrive with the user
{% enddocs %}

{% docs stg_hofy_s3__assignments__delivery_shipment_status %}
Current status of the delivery shipment
{% enddocs %}

{% docs stg_hofy_s3__assignments__delivery_shipment_to_country_is_core %}
Whether the country to which the item is being delivered is in a core region
{% enddocs %}

{% docs stg_hofy_s3__assignments__delivery_shipment_type %}
Whether its a delivery from our warehouse or a drop ship
{% enddocs %}

{% docs stg_hofy_s3__assignments__delivery_shipment_warehouse_country_in_core_country %}
Whether the warehouse from which the item is being delivered is in a core country
{% enddocs %}

{% docs stg_hofy_s3__assignments__delivery_shipment_warehouse_country_name %}
Country name for the warehouse from which the item is being delivered
{% enddocs %}

{% docs stg_hofy_s3__assignments__delivery_shipment_warehouse_country_region %}
Country region for the warehouse from which the item is being delivered
{% enddocs %}

{% docs stg_hofy_s3__assignments__delivery_shipment_warehouse_name %}
Name of the warehouse from which the item is being delivered
{% enddocs %}

{% docs stg_hofy_s3__assignments__delivery_shipment_with_courier_on %}
When the item was picked up by the courier
{% enddocs %}

{% docs stg_hofy_s3__assignments__express_delivery_requested %}
Whether the customer requested express delivery
{% enddocs %}

{% docs stg_hofy_s3__assignments__is_loaner %}
Whether this is a loaner assignment. These happen when a users machine breaks and they have bought the loaner add on. In these cases we ship a temporary loaner laptop to them to use until we can fix and return their usual machine.
{% enddocs %}

{% docs stg_hofy_s3__assignments__is_redistribution %}
Whether this is an item being redistributed. This means the device has been with a different user on a prior assignment, so its a used device.
{% enddocs %}

{% docs stg_hofy_s3__assignments__is_refurbished %}
Whether this item has been refurbished by our warehouse team at any point.
{% enddocs %}

{% docs stg_hofy_s3__assignments__is_replacement %}
Whether the item being delivered is to replace a previous item, e.g. if it was defective
{% enddocs %}

{% docs stg_hofy_s3__assignments__is_store_and_reuse %}
Whether this is a store and reuse assignment - includes both collections and deliveries for store and reuse
{% enddocs %}

{% docs stg_hofy_s3__assignments__is_store_and_reuse_collection %}
Whether this is a store and reuse collection. This means we are picking up the device from a user to store in our warehouse for later distribution to a different warehouse.
{% enddocs %}

{% docs stg_hofy_s3__assignments__is_store_and_reuse_delivery %}
Whether this is a store and reuse delivery. This means we are picking up the device from a warehouse and delivering it to its new user.
{% enddocs %}

{% docs stg_hofy_s3__assignments__is_substitution %}
Whether this item is a substitution. This means its not the exact product ordered.
{% enddocs %}

{% docs stg_hofy_s3__assignments__item_assignment_sequence %}
If more than one assignment has been used for one contract this is the time ordered sequence counter for each subsequent assignment.
{% enddocs %}

{% docs stg_hofy_s3__assignments__item_ownership %}
Who owns the item, hofy or organization
{% enddocs %}

{% docs stg_hofy_s3__assignments__latest_delivery_on %}
Date that fulfilment team aim to deliver the item by
{% enddocs %}

{% docs stg_hofy_s3__assignments__manufacturer_part_code %}
Custom text string added by procurement to indicate custom device configuration
{% enddocs %}

{% docs stg_hofy_s3__assignments__organization_name %}
Name of the organization of the user to which the item is assigned
{% enddocs %}

{% docs stg_hofy_s3__assignments__parent_product_category %}
Parent product category for the item e.g. devices
{% enddocs %}

{% docs stg_hofy_s3__assignments__product_brand %}
Brand for the item
{% enddocs %}

{% docs stg_hofy_s3__assignments__product_category %}
Category for the item e.g. laptop
{% enddocs %}

{% docs stg_hofy_s3__assignments__product_name %}
Name of the product of which this item is an instance
{% enddocs %}

{% docs stg_hofy_s3__assignments__serial_number %}
Item serial number if it exists
{% enddocs %}

{% docs stg_hofy_s3__assignments__sku %}
SKU code for the variant for this item
{% enddocs %}

{% docs stg_hofy_s3__assignments__status %}
Current overall status of whether this assignment is with_user, collected or in flight
{% enddocs %}

{% docs stg_hofy_s3__assignments__supplier_name %}
Name of the supplier from whom deel IT bought the device
{% enddocs %}

{% docs stg_hofy_s3__assignments__update_otd_reason %}
If the target delivery date was updated this gives the reason code
{% enddocs %}

{% docs stg_hofy_s3__assignments__was_new_starter_delivery %}
Whether this delivery was for a new starter. We let organizations order items before new joiners start and they tell us the new joiners start date so we can ensure that their equipment arrives before their first day.
{% enddocs %}

{% docs stg_hofy_s3__assignments__collection_shipment_created_at %}
If this is a collection assignment, when was the shipment created by the system. Use as a proxy for when we first knew we had to collect the item.
{% enddocs %}

{% docs stg_hofy_s3__assignments__configured_at %}
When the item was configured ready for use
{% enddocs %}

{% docs stg_hofy_s3__assignments__created_at %}
When the system created the assignment. Used for understanding sequence of assignments across contracts or items.
{% enddocs %}

{% docs stg_hofy_s3__assignments__delivery_pending_at %}
When the clock starts on the delivery. Same as order timestamp.
{% enddocs %}

{% docs stg_hofy_s3__assignments__delivery_shipment_created_at %}
If this is a delivery assignment, when was the shipment created by the system. Use as a proxy for when we first knew we had to deliver the item.
{% enddocs %}

{% docs stg_hofy_s3__assignments__employee_start_date %}
Employee start date if we know it. Used to make sure new joiners get their items before they start.
{% enddocs %}

{% docs stg_hofy_s3__assignments__status_updated_at %}
When the assignment status was last updated
{% enddocs %}

{% docs stg_hofy_s3__assignments__is_on_hold %}
Boolean that indicates item is on hold: an item can be on hold when the self serve customer hasn't paid for the item yet
{% enddocs %}

{% docs stg_hofy_s3__assignments__collection_reason %}
Reason for collection, if applicable to the item 
{% enddocs %}

{% docs stg_hofy_s3__assignments__user_name %}
The user name that the assignment/item is assigned to. 
{% enddocs %}
