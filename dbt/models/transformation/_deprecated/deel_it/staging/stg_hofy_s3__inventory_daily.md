{% docs stg_hofy_s3__inventory_daily__assigned_warehouse_id %}
UUID of the warehouse where the item is currently located
{% enddocs %}

{% docs stg_hofy_s3__inventory_daily__hofy_subsidiary_id %}
UUID of the hofy subsidiary that owns the item
{% enddocs %}

{% docs stg_hofy_s3__inventory_daily__item_id %}
UUID for the item id
{% enddocs %}

{% docs stg_hofy_s3__inventory_daily__product_id %}
ID for the product type 
{% enddocs %}

{% docs stg_hofy_s3__inventory_daily__variant_id %}
ID for the variant type
{% enddocs %}

{% docs stg_hofy_s3__inventory_daily__current_value_amount %}
Estimated current value of the item
{% enddocs %}

{% docs stg_hofy_s3__inventory_daily__current_value_amount_gbp %}
Estimated current value of the item (GBP)
{% enddocs %}

{% docs stg_hofy_s3__inventory_daily__current_value_currency %}
Currency for current_value_amount
{% enddocs %}

{% docs stg_hofy_s3__inventory_daily__date_day %}
Date on which this item had this state in the inventory
{% enddocs %}

{% docs stg_hofy_s3__inventory_daily__hofy_subsidiary_name %}
Name of the hofy subsidiary that owns the item
{% enddocs %}

{% docs stg_hofy_s3__inventory_daily__hofy_warehouse_type %}
Whether the warehouse holding the item is managed by hofy or a partner
{% enddocs %}

{% docs stg_hofy_s3__inventory_daily__initial_cost_amount %}
How much it cost for hofy to procure this item
{% enddocs %}

{% docs stg_hofy_s3__inventory_daily__initial_cost_amount_gbp %}
How much it cost for hofy to procure this item (GBP)
{% enddocs %}

{% docs stg_hofy_s3__inventory_daily__initial_cost_currency %}
Currency for initial_cost_amount
{% enddocs %}

{% docs stg_hofy_s3__inventory_daily__is_last_day_of_month %}
Whether date_day is the last day of the calendar month, used in the visualisation layer
{% enddocs %}

{% docs stg_hofy_s3__inventory_daily__is_main_hofy_warehouse %}
Whether the warehouse where the item is located is hofy run and managed
{% enddocs %}

{% docs stg_hofy_s3__inventory_daily__item_event_type %}
Most recent item event type on this date. Think of this as the most recent thing to happen to this item from an inventory perspective. Examples include revaluation, delivery_shipped,fixed_asset_disposal.
{% enddocs %}

{% docs stg_hofy_s3__inventory_daily__item_status %}
Current item status. If all is well its active, but it can be damaged, under repair or waiting for clearance.
{% enddocs %}

{% docs stg_hofy_s3__inventory_daily__latest_item_grade_on_inspection %}
The grade quality of the item according to the latest inspection
{% enddocs %}

{% docs stg_hofy_s3__inventory_daily__location %}
Current location of the item - either at_warehouse or with_courier for inventory items
{% enddocs %}

{% docs stg_hofy_s3__inventory_daily__new_vs_used %}
Whether the item is still new or has been used at least once.
{% enddocs %}

{% docs stg_hofy_s3__inventory_daily__ownership %}
Who owns the item. Always Hofy for inventory.
{% enddocs %}

{% docs stg_hofy_s3__inventory_daily__parent_product_category %}
The items parent_product_category. Useful for asking How much inventory are we holding by category?
{% enddocs %}

{% docs stg_hofy_s3__inventory_daily__product_brand %}
Brand of the item
{% enddocs %}

{% docs stg_hofy_s3__inventory_daily__product_brand_top_20 %}
Brand of the item, filtered to top 20
{% enddocs %}

{% docs stg_hofy_s3__inventory_daily__status %}
Inventory record status used to understand if the inventory record has been posted.
{% enddocs %}

{% docs stg_hofy_s3__inventory_daily__warehouse_country_code %}
Country code for the warehouse where the item is stored
{% enddocs %}

{% docs stg_hofy_s3__inventory_daily__warehouse_country_name %}
Country name for the warehouse where the item is stored
{% enddocs %}

{% docs stg_hofy_s3__inventory_daily__warehouse_country_region %}
Country region for the warehouse where the item is stored
{% enddocs %}

{% docs stg_hofy_s3__inventory_daily__warehouse_name %}
Name of the warehouse where the item is stored
{% enddocs %}

{% docs stg_hofy_s3__inventory_daily__created_at %}
Date the inventory record was created by the system, not very meaning full. See date_day.
{% enddocs %}

{% docs stg_hofy_s3__inventory_daily__first_shipped_date %}
When the item was first shipped to a user. Null for new items.
{% enddocs %}


