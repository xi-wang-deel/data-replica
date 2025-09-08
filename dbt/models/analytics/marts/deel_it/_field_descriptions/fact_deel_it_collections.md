# fact_deel_it_collections

{% docs fact_deel_it_collections__assignment_id %}
UUID for the assignment for this item collection
{% enddocs %}

{% docs fact_deel_it_collections__assignment_public_id %}
Public ID for the assignment for this item collection
{% enddocs %}

{% docs fact_deel_it_collections__contract_id %}
Contract ID for the item in this collection
{% enddocs %}

{% docs fact_deel_it_collections__hofy_warehouse_id %}
Hofy warehouse UUID for the warehouse the collection is going to. Null if not a hofy warehouse.
{% enddocs %}

{% docs fact_deel_it_collections__item_id %}
The item that is being collected
{% enddocs %}

{% docs fact_deel_it_collections__organization_id %}
The organization of the user from whom the item is being collected
{% enddocs %}

{% docs fact_deel_it_collections__partner_organization_id %}
If the organization was acquired through a partner, which partner was it
{% enddocs %}

{% docs fact_deel_it_collections__rental_contract_id %}
If collect is from a rental contract, which contract was it
{% enddocs %}

{% docs fact_deel_it_collections__shipment_id %}
UUID for the shipment that collected this item
{% enddocs %}

{% docs fact_deel_it_collections__shipment_public_id %}
Public ID for the shipment that collected this item
{% enddocs %}

{% docs fact_deel_it_collections__warehouse_id %}
Warehouse UUID for the warehouse the collection is going to
{% enddocs %}

{% docs fact_deel_it_collections__warehouse_name %}
Name of the warehouse the collection is going to
{% enddocs %}

{% docs fact_deel_it_collections__assignment_exception %}
Text giving the exception reason
{% enddocs %}

{% docs fact_deel_it_collections__assignment_notes %}
Notes that fulfilment team members add to furnish greater information about the assignment. Occasionally, backorder details and dates and inspection dates and details of such miscellany are also added. 
{% enddocs %}

{% docs fact_deel_it_collections__assignment_status %}
Current status of the assignment for the item being collected
{% enddocs %}

{% docs fact_deel_it_collections__collection_reason %}
Reason why this item is being collected
{% enddocs %}

{% docs fact_deel_it_collections__courier %}
Name of the courier company that is collecting this item
{% enddocs %}

{% docs fact_deel_it_collections__courier_reference %}
Reference code from the courier company for the collection
{% enddocs %}

{% docs fact_deel_it_collections__current_warehouse_bin_identifier %}
If the collected item is now back in the warehouse, which bin is it in
{% enddocs %}

{% docs fact_deel_it_collections__from_country %}
Country code from which the item is being collected
{% enddocs %}

{% docs fact_deel_it_collections__from_country_is_core %}
Whether the country from which the item is being collected is a Core Country
{% enddocs %}

{% docs fact_deel_it_collections__from_country_name %}
Country name from which the item is being collected
{% enddocs %}

{% docs fact_deel_it_collections__from_country_region %}
Region name from which the item is being collected
{% enddocs %}

{% docs fact_deel_it_collections__hofy_warehouse_type %}
Type of warehouse (hofy or partner) the item is being returned to
{% enddocs %}

{% docs fact_deel_it_collections__inspection_grade %}
Grade of the item on inspection once returned to the warehouse
{% enddocs %}

{% docs fact_deel_it_collections__inspection_status %}
Status of the inspection that is due once the item returns to the warehouse
{% enddocs %}

{% docs fact_deel_it_collections__is_loaner %}
Whether the item being collected is a loaner
{% enddocs %}

{% docs fact_deel_it_collections__is_main_hofy_warehouse %}
Whether the collection is going to one of the three warehouses directly run by Hofy
{% enddocs %}

{% docs fact_deel_it_collections__is_redistribution %}
Whether this shipment is a redistribution (ie. were moving a device from one user to another)
{% enddocs %}

{% docs fact_deel_it_collections__is_replacement %}
Whether this item was originally to replace another item
{% enddocs %}

{% docs fact_deel_it_collections__is_store_and_reuse_collection %}
Whether this is a store and reuse collection. If yes, then we will store this item for the customer org and redistribute it later on.
{% enddocs %}

{% docs fact_deel_it_collections__is_user_offboarded %}
Whether the user we're collecting from has been offboarded
{% enddocs %}

{% docs fact_deel_it_collections__item_location %}
Current location of the item being collected
{% enddocs %}

{% docs fact_deel_it_collections__item_ownership %}
Who owns the item being collected, hofy or organizatoin
{% enddocs %}

{% docs fact_deel_it_collections__item_serial_number %}
Serial number of the item being collected
{% enddocs %}

{% docs fact_deel_it_collections__item_status %}
Current lifecycle status of the item being collected itself. E.g. active, cleared, binned and many more.
{% enddocs %}

{% docs fact_deel_it_collections__latest_item_grade_on_inspection %}
Item grading on latest inspection. E.g. A is ready to be redeployed, D is missing a charger.
{% enddocs %}

{% docs fact_deel_it_collections__manufacturer_part_code %}
Custom text string from procurement to indicate custom item characteristics.
{% enddocs %}

{% docs fact_deel_it_collections__organization_name %}
Name of the organiztion from which the item is being collected
{% enddocs %}

{% docs fact_deel_it_collections__partner_organization_name %}
If the item is being collected from an organization that was acquired through a partner, which one was it.
{% enddocs %}

{% docs fact_deel_it_collections__product_category %}
Category of the product being collected e.g. laptop, keyboard
{% enddocs %}

{% docs fact_deel_it_collections__product_name %}
Name of the product being collected
{% enddocs %}

{% docs fact_deel_it_collections__rental_contract_status %}
If item was on a rental contract, what is the current status of that contract
{% enddocs %}

{% docs fact_deel_it_collections__rental_contract_type %}
If item was on a rental contract, what type of rental contract was it (e.g. rental, rolling)
{% enddocs %}

{% docs fact_deel_it_collections__shipment_booked_on %}
Date the shipment was booked by CS
{% enddocs %}

{% docs fact_deel_it_collections__shipment_class %}
Class of shipment e.g. standard, express
{% enddocs %}

{% docs fact_deel_it_collections__shipment_completed_on %}
When the collection shipment was completed
{% enddocs %}

{% docs fact_deel_it_collections__shipment_created_on %}
When the collection shipment was originally created by the system, not very meainingful
{% enddocs %}

{% docs fact_deel_it_collections__shipment_status %}
Current status of the collection shipment
{% enddocs %}

{% docs fact_deel_it_collections__shipment_type %}
Type of shipment, always equal to collection
{% enddocs %}

{% docs fact_deel_it_collections__shipment_with_courier_on %}
When the courier picked up the item
{% enddocs %}

{% docs fact_deel_it_collections__sku %}
SKU code for the item being collected
{% enddocs %}

{% docs fact_deel_it_collections__inspection_completed_at %}
Date the item was inspected on its return to the warehouse
{% enddocs %}

{% docs fact_deel_it_collections__inspection_in_progress_at %}
Date the item inspection started on its return to the warehouse
{% enddocs %}

{% docs fact_deel_it_collections__inspection_pending_at %}
Date the item inspection was ready to start on its return to the warehouse
{% enddocs %}

{% docs fact_deel_it_collections__shipment_updated_date %}
Date of the latest update to the shipment info
{% enddocs %}

{% docs fact_deel_it_collections__user_offboarded_at %}
When the user was offboarded, null is not offboarded
{% enddocs %}

