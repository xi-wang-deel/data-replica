# fact_deel_it_inventory_daily

{% docs fact_deel_it_inventory_daily__assigned_warehouse_id %}
UUID of the warehouse where the item is currently located
{% enddocs %}

{% docs fact_deel_it_inventory_daily__hofy_subsidiary_id %}
UUID of the hofy subsidiary that owns the item
{% enddocs %}

{% docs fact_deel_it_inventory_daily__item_id %}
UUID for the item id
{% enddocs %}

{% docs fact_deel_it_inventory_daily__product_id %}
ID for the product type
{% enddocs %}

{% docs fact_deel_it_inventory_daily__variant_id %}
ID for the variant type
{% enddocs %}

{% docs fact_deel_it_inventory_daily__current_value_amount %}
Estimated current value of the item
{% enddocs %}

{% docs fact_deel_it_inventory_daily__current_value_amount_gbp %}
Estimated current value of the item (GBP)
{% enddocs %}

{% docs fact_deel_it_inventory_daily__current_value_currency %}
Currency for current_value_amount
{% enddocs %}

{% docs fact_deel_it_inventory_daily__date_day %}
Date on which this item had this state in the inventory
{% enddocs %}

{% docs fact_deel_it_inventory_daily__hofy_subsidiary_name %}
Name of the hofy subsidiary that owns the item
{% enddocs %}

{% docs fact_deel_it_inventory_daily__hofy_warehouse_type %}
Whether the warehouse holding the item is managed by hofy or a partner
{% enddocs %}

{% docs fact_deel_it_inventory_daily__initial_cost_amount %}
How much it cost for hofy to procure this item
{% enddocs %}

{% docs fact_deel_it_inventory_daily__initial_cost_amount_gbp %}
How much it cost for hofy to procure this item (GBP)
{% enddocs %}

{% docs fact_deel_it_inventory_daily__initial_cost_currency %}
Currency for initial_cost_amount
{% enddocs %}

{% docs fact_deel_it_inventory_daily__is_last_day_of_month %}
Whether date_day is the last day of the calendar month, used in the visualisation layer
{% enddocs %}

{% docs fact_deel_it_inventory_daily__is_main_hofy_warehouse %}
Whether the warehouse where the item is located is hofy run and managed
{% enddocs %}

{% docs fact_deel_it_inventory_daily__item_event_type %}
Most recent item event type on this date. Think of this as the most recent thing to happen to this item from an inventory perspective. Examples include revaluation, delivery_shipped,fixed_asset_disposal.
{% enddocs %}

{% docs fact_deel_it_inventory_daily__item_status %}
Current item status. If all is well its active, but it can be damaged, under repair or waiting for clearance.
{% enddocs %}

{% docs fact_deel_it_inventory_daily__latest_item_grade_on_inspection %}
The grade quality of the item according to the latest inspection
{% enddocs %}

{% docs fact_deel_it_inventory_daily__location %}
Current location of the item - either at_warehouse or with_courier for inventory items
{% enddocs %}

{% docs fact_deel_it_inventory_daily__new_vs_used %}
Whether the item is still new or has been used at least once.
{% enddocs %}

{% docs fact_deel_it_inventory_daily__ownership %}
Who owns the item. Always Hofy for inventory.
{% enddocs %}

{% docs fact_deel_it_inventory_daily__parent_product_category %}
The items parent_product_category. Useful for asking How much inventory are we holding by category?
{% enddocs %}

{% docs fact_deel_it_inventory_daily__product_brand %}
Brand of the item
{% enddocs %}

{% docs fact_deel_it_inventory_daily__product_brand_top_20 %}
Brand of the item, filtered to top 20
{% enddocs %}

{% docs fact_deel_it_inventory_daily__status %}
Inventory record status used to understand if the inventory record has been posted.
{% enddocs %}

{% docs fact_deel_it_inventory_daily__warehouse_country_code %}
Country code for the warehouse where the item is stored
{% enddocs %}

{% docs fact_deel_it_inventory_daily__warehouse_country_name %}
Country name for the warehouse where the item is stored
{% enddocs %}

{% docs fact_deel_it_inventory_daily__warehouse_country_region %}
Country region for the warehouse where the item is stored
{% enddocs %}

{% docs fact_deel_it_inventory_daily__warehouse_name %}
Name of the warehouse where the item is stored
{% enddocs %}

{% docs fact_deel_it_inventory_daily__created_at %}
Date the inventory record was created by the system, not very meaning full. See date_day.
{% enddocs %}

{% docs fact_deel_it_inventory_daily__first_shipped_date %}
When the item was first shipped to a user. Null for new items.
{% enddocs %}

{% docs fact_deel_it_inventory_daily__sku %}
stock keeping unit identifier for the inventory item
{% enddocs %}

{% docs fact_deel_it_inventory_daily__variant_style %}
style or variation of the inventory product
{% enddocs %}

{% docs fact_deel_it_inventory_daily__availability %}
current availability status of the inventory item
{% enddocs %}

{% docs fact_deel_it_inventory_daily__product_name %}
name of the inventory product
{% enddocs %}

{% docs fact_deel_it_inventory_daily__product_category %}
category of the inventory product
{% enddocs %}

{% docs fact_deel_it_inventory_daily__manufacturer_part_code %}
manufacturer-specific part code for the product
{% enddocs %}

{% docs fact_deel_it_inventory_daily__recommended_retail_price_currency %}
currency used for the recommended retail price
{% enddocs %}

{% docs fact_deel_it_inventory_daily__recommended_retail_price_amount %}
amount of the recommended retail price
{% enddocs %}

{% docs fact_deel_it_inventory_daily__is_active %}
flag indicating whether the inventory item is currently active
{% enddocs %}
