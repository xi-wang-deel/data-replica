{% docs fact_deel_it_deliveries__assignment_id %}
Unique ID for each assignment
{% enddocs %}

{% docs fact_deel_it_deliveries__assignment_public_id %}
Public ID for the delivery assignment as shown on the admin panel
{% enddocs %}

{% docs fact_deel_it_deliveries__contract_id %}
UUID for the contract associated with this delivery
{% enddocs %}

{% docs fact_deel_it_deliveries__item_id %}
UUID for the physical item being delivered
{% enddocs %}

{% docs fact_deel_it_deliveries__order_id %}
UUID for the Order for this item
{% enddocs %}

{% docs fact_deel_it_deliveries__organization_id %}
The organization the user belongs to
{% enddocs %}

{% docs fact_deel_it_deliveries__partner_organization_id %}
If the user's organization was acquired through a partner, the id of that partner
{% enddocs %}

{% docs fact_deel_it_deliveries__product_id %}
Hofy id for the product
{% enddocs %}

{% docs fact_deel_it_deliveries__rental_contract_id %}
If a rental contract this links to `fct_rental_contracts.id`
{% enddocs %}

{% docs fact_deel_it_deliveries__shipment_id %}
Links to `fct_shipments.id`
{% enddocs %}

{% docs fact_deel_it_deliveries__shipment_public_id %}
Public ID for the shipment as shown on the admin panel
{% enddocs %}

{% docs fact_deel_it_deliveries__user_id %}
The user to whom the item was shipped
{% enddocs %}

{% docs fact_deel_it_deliveries__variant_id %}
The variant id for the item involved
{% enddocs %}

{% docs fact_deel_it_deliveries__warehouse_id %}
The id of the warehouse from which the delivery shipped
{% enddocs %}

{% docs fact_deel_it_deliveries__assignment_exception %}
"Reason why the something went wrong with the contract: item was lost in transit (lost_in_transit), item was stolend (stolen) etc. We use this field to exclude items that were lost in transit from OTD metrics."
{% enddocs %}

{% docs fact_deel_it_deliveries__assignment_notes %}
Freehand notes for the assignment from the CS team
{% enddocs %}

{% docs fact_deel_it_deliveries__assignment_status %}
Current status e.g. with_user
{% enddocs %}

{% docs fact_deel_it_deliveries__calendar_days_since_order %}
Number of calendar days sinze this order was placed
{% enddocs %}

{% docs fact_deel_it_deliveries__configuration_status %}
Configuration status of the device. Delivery can get held up if the item is awaiting configuration.
{% enddocs %}

{% docs fact_deel_it_deliveries__days_from_order_date_to_with_courier_on %}
Days from order till the courier picked it up (dispatch delay)
{% enddocs %}

{% docs fact_deel_it_deliveries__delivered_on %}
When it was delivered to the user
{% enddocs %}

{% docs fact_deel_it_deliveries__delivery_elapsed_working_days %}
How many working days elapsed between the order being placed and the item being delivered
{% enddocs %}

{% docs fact_deel_it_deliveries__express_delivery_requested %}
Whether the user requested express delivery
{% enddocs %}

{% docs fact_deel_it_deliveries__is_backorder %}
Whether this is a backorder. A back order is where we don't have the item in stock and we tell the customer we'd need to order it from a supplier, but they go for it anyway.
{% enddocs %}

{% docs fact_deel_it_deliveries__is_fully_stocked_line %}
Whether this delivery is for an item that our procurement team try to keep fully stocked.
{% enddocs %}

{% docs fact_deel_it_deliveries__is_loaner %}
Where this item is just a loan while we fix their main laptop
{% enddocs %}

{% docs fact_deel_it_deliveries__is_main_hofy_warehouse %}
Whether this delivery is from one of the three hofy run warehouses
{% enddocs %}

{% docs fact_deel_it_deliveries__is_redistribution %}
Whether we have redistributed this item. E.g. It was a rental for one user, but they left the customer org, so we've reassigned it to a new user.
{% enddocs %}

{% docs fact_deel_it_deliveries__is_replacement %}
Where this item was to replace a defective item
{% enddocs %}

{% docs fact_deel_it_deliveries__item_ownership %}
Who owns the item being delivered, hofy or organization
{% enddocs %}

{% docs fact_deel_it_deliveries__latest_delivery_on %}
Computed for the admin panel, this shows the latest date the delivery needs to arrive to meet our customer facing promise of 5 days in core 10 days in non core
{% enddocs %}

{% docs fact_deel_it_deliveries__manufacturer_part_code %}
The part code for the variant used to extract custom item information
{% enddocs %}

{% docs fact_deel_it_deliveries__organization_approved_order_sequence %}
For this organization, how many orders does this make? We keep an eye on first 5 orders per organization to make sure we delight them and dont drop the ball on the first impressions.
{% enddocs %}

{% docs fact_deel_it_deliveries__organization_name %}
The name of the organization the use belongs to
{% enddocs %}

{% docs fact_deel_it_deliveries__organization_user_first_order_sequence %}
For this user, how many orders does this make? Has this user had lots of orders or is it their first one?
{% enddocs %}

{% docs fact_deel_it_deliveries__product_category %}
Category of the product that we shipped
{% enddocs %}

{% docs fact_deel_it_deliveries__product_name %}
Hofy name for the variant - useful to understand exactly what it was we shipped
{% enddocs %}

{% docs fact_deel_it_deliveries__shipment_status %}
Current status of the shipment used to execute the delivery
{% enddocs %}

{% docs fact_deel_it_deliveries__shipment_type %}
Is the shipment a delivery from our warehouse or a dropship?
{% enddocs %}

{% docs fact_deel_it_deliveries__sku %}
The SKU code for the item involved
{% enddocs %}

{% docs fact_deel_it_deliveries__supplier_name %}
Name of the supplier we bought the item from
{% enddocs %}

{% docs fact_deel_it_deliveries__to_country %}
The ISO code for the country where the delivery was shipped to
{% enddocs %}

{% docs fact_deel_it_deliveries__to_country_is_core %}
Whether the country where the delivery was shipped to is considered Hofy Core
{% enddocs %}

{% docs fact_deel_it_deliveries__to_country_name %}
The name of the country where the delivery was shipped to
{% enddocs %}

{% docs fact_deel_it_deliveries__tracking_link %}
Courier tracking web link for the delivery
{% enddocs %}

{% docs fact_deel_it_deliveries__update_otd_reason %}
If something happened that invalidated our 5 day delivery guarantee capture it here. E.g. if the user requested a custom spec device.
{% enddocs %}

{% docs fact_deel_it_deliveries__user_approved_order_sequence %}
For this user, how many orders have they had approved
{% enddocs %}

{% docs fact_deel_it_deliveries__valuation_initial_cost_amount_gbp %}
How much this item was worth when we procured it
{% enddocs %}

{% docs fact_deel_it_deliveries__warehouse_country_code %}
Country code of the warehouse this item shipped from
{% enddocs %}

{% docs fact_deel_it_deliveries__was_advance_notice %}
Whether we got enough notice from the customer to ship this that we could reasonably expect it to get to the user before their start date. Used in calculating the On Time Delivery KPI.
{% enddocs %}

{% docs fact_deel_it_deliveries__was_customer_promise %}
Whether this delivery met the customer facing promise of 5 and 10
{% enddocs %}

{% docs fact_deel_it_deliveries__was_delivered_before_start %}
Whether the item reached the customer before their first day of work
{% enddocs %}

{% docs fact_deel_it_deliveries__was_new_starter_delivery %}
Whether this assignment was for the customer orgs new joiner (we have a different SLA in this case)
{% enddocs %}

{% docs fact_deel_it_deliveries__was_not_in_stock %}
Whether the item was in stock in our warehouse at the time the user ordered it
{% enddocs %}

{% docs fact_deel_it_deliveries__was_on_time_delivery %}
Whether the item arrived on time as defined by our internal On Time Delivery metric.
{% enddocs %}

{% docs fact_deel_it_deliveries__was_valid_otd_assignment %}
When computing the OTD metric we only consider some deliveries, this field tells us if this delivery counts
{% enddocs %}

{% docs fact_deel_it_deliveries__with_courier_on %}
Date the courier picked up the item
{% enddocs %}

{% docs fact_deel_it_deliveries__configured_at %}
Date we finished configuring the item ready for dispatch
{% enddocs %}

{% docs fact_deel_it_deliveries__delivery_pending_at %}
When the order was placed
{% enddocs %}

{% docs fact_deel_it_deliveries__employee_start_date %}
The expected first day at work of the user
{% enddocs %}

{% docs fact_deel_it_deliveries__order_date %}
When the user ordered the item
{% enddocs %}

{% docs fact_deel_it_deliveries__sla_target_date %}
The date by which we need to get this item to the customer to meet our internal OTD SLA
{% enddocs %}

