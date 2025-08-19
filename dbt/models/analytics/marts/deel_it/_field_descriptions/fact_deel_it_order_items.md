# fact_deel_it_order_items

{% docs fact_deel_it_order_items__assignment_id %}
UUID for the assignment that fulfils this order
{% enddocs %}

{% docs fact_deel_it_order_items__contract_id %}
UUID for the contract that fulfils this order
{% enddocs %}

{% docs fact_deel_it_order_items__delivery_address_id %}
UUID for the address this order was to be delivered to
{% enddocs %}

{% docs fact_deel_it_order_items__id %}
Primary key for the order item
{% enddocs %}

{% docs fact_deel_it_order_items__item_id %}
UUID for the item assigned to this order item
{% enddocs %}

{% docs fact_deel_it_order_items__order_id %}
UUID for the order of which this order item is a member
{% enddocs %}

{% docs fact_deel_it_order_items__organization_id %}
UUID of the organization being invoiced
{% enddocs %}

{% docs fact_deel_it_order_items__service_bundle_id %}
UUID for the service bundle for which we are invoicing, null if not a service bundle
{% enddocs %}

{% docs fact_deel_it_order_items__user_id %}
UUID for the user that the order it for
{% enddocs %}

{% docs fact_deel_it_order_items__variant_id %}
UUID for the variant of the item being ordered
{% enddocs %}

{% docs fact_deel_it_order_items__warehouse_id %}
UUID for the warehouse from which the ordered item is dispatched
{% enddocs %}

{% docs fact_deel_it_order_items__warranty_bundle_id %}
UUID for the warranty bundle for which we are invoicing, null if not a service bundle
{% enddocs %}

{% docs fact_deel_it_order_items__budget_amount %}
Budget used to make this order
{% enddocs %}

{% docs fact_deel_it_order_items__budget_amount_gbp %}
Budget used to make this order in GBP
{% enddocs %}

{% docs fact_deel_it_order_items__budget_currency %}
Currency for budget_amount
{% enddocs %}

{% docs fact_deel_it_order_items__custom_sourcing_fee_gbp %}
If it was a custom sourced item this gives how much we charged for customer sourcing in GBP
{% enddocs %}

{% docs fact_deel_it_order_items__delivered_on %}
Date the item was delivered to the user
{% enddocs %}

{% docs fact_deel_it_order_items__express_delivery_requested %}
Whether the user requested express delivery
{% enddocs %}

{% docs fact_deel_it_order_items__is_approved %}
Whether this item was approved. Always true in order_items. For non approved items see request_items table.
{% enddocs %}

{% docs fact_deel_it_order_items__is_main_hofy_warehouse %}
Whether the warehouse from which this item was dispatched was a hofy managed warehouse
{% enddocs %}

{% docs fact_deel_it_order_items__is_warehouse_in_core_country %}
Whether the warehouse from which this item was dispatched is in a core country
{% enddocs %}

{% docs fact_deel_it_order_items__order_item_status %}
Current status of this order item
{% enddocs %}

{% docs fact_deel_it_order_items__order_status %}
Current status of the overall order
{% enddocs %}

{% docs fact_deel_it_order_items__organization_approved_order_sequence %}
Integer sequence giving the number of orders placed by this organization up till this order, e.g. if this was the orgs Nth order.
{% enddocs %}

{% docs fact_deel_it_order_items__organization_name %}
Name of the organization making the order
{% enddocs %}

{% docs fact_deel_it_order_items__organization_user_first_order_sequence %}
Integer sequence giving the number of orders placed by this user up till this order including both approved and unapproved orders, e.g. if this was the users Nth order.
{% enddocs %}

{% docs fact_deel_it_order_items__parent_product_category %}
Parent product category of the item ordered
{% enddocs %}

{% docs fact_deel_it_order_items__payment_schema %}
Payment schema used for this item e.g. upfront, annual, monthly
{% enddocs %}

{% docs fact_deel_it_order_items__product_brand %}
Brand of the item ordered
{% enddocs %}

{% docs fact_deel_it_order_items__product_category %}
Category of the item ordered
{% enddocs %}

{% docs fact_deel_it_order_items__product_name %}
Name of the product ordered
{% enddocs %}

{% docs fact_deel_it_order_items__sku %}
SKU of the item ordered
{% enddocs %}

{% docs fact_deel_it_order_items__tcv_gbp %}
TCV booked for this order item in GBP
{% enddocs %}

{% docs fact_deel_it_order_items__to_country_code %}
Country code for the address this item was ordered to
{% enddocs %}

{% docs fact_deel_it_order_items__to_country_is_core %}
Whether the country this item was ordered to was a core country
{% enddocs %}

{% docs fact_deel_it_order_items__to_country_name %}
Country name for the address this item was ordered to
{% enddocs %}

{% docs fact_deel_it_order_items__to_country_region %}
Region name for the address this item was ordered to
{% enddocs %}

{% docs fact_deel_it_order_items__user_approved_order_sequence %}
Integer sequence giving the number of orders placed by this user up till this order only including approved orders, e.g. if this was the users Nth order.
{% enddocs %}

{% docs fact_deel_it_order_items__warehouse_country_name %}
Country name of the warehouse from which the item was dispatched
{% enddocs %}

{% docs fact_deel_it_order_items__warehouse_country_region %}
Region name of the warehouse from which the item was dispatched
{% enddocs %}

{% docs fact_deel_it_order_items__warehouse_name %}
Name of the warehouse from which the item was dispatched
{% enddocs %}

{% docs fact_deel_it_order_items__was_custom_sourced %}
Whether this item had to be custom sourced
{% enddocs %}

{% docs fact_deel_it_order_items__with_courier_on %}
Date the item was picked up by the courier for delivery
{% enddocs %}

{% docs fact_deel_it_order_items__created_at %}
Where the system created this entry, same as order date
{% enddocs %}

{% docs fact_deel_it_order_items__decision_at %}
Date the order was approved, either automatically (if configured by the org) or manually by a manager
{% enddocs %}

