# stg_deel_billing__collection_events

{% docs stg_deel_billing__collection_events__collection_event_id %}
Primary key for collection events.
{% enddocs %}

{% docs stg_deel_billing__collection_events__fee_billing_input_id %}
Reference to fee billing input that this collection event belongs to.
{% enddocs %}

{% docs stg_deel_billing__collection_events__idempotency_key %}
Unique key to ensure idempotency of collection events.
{% enddocs %}

{% docs stg_deel_billing__collection_events__line_item_id %}
Reference to the line item associated with this collection event.
{% enddocs %}

{% docs stg_deel_billing__collection_events__pricing_plan_id %}
Reference to the pricing plan used for this collection event.
{% enddocs %}

{% docs stg_deel_billing__collection_events__public_id %}
Public identifier for the collection event.
{% enddocs %}

{% docs stg_deel_billing__collection_events__billable_unit_key %}
Key identifying the type of billable unit.
{% enddocs %}

{% docs stg_deel_billing__collection_events__billable_unit_value %}
Value of the billable unit.
{% enddocs %}

{% docs stg_deel_billing__collection_events__collection_event_type %}
Type of collection event (e.g., usage, subscription, etc.).
{% enddocs %}

{% docs stg_deel_billing__collection_events__currency %}
Currency code for the collection event amounts.
{% enddocs %}

{% docs stg_deel_billing__collection_events__product_sku_code %}
SKU code for the product associated with this collection event.
{% enddocs %}

{% docs stg_deel_billing__collection_events__total %}
Total amount for this collection event.
{% enddocs %}

{% docs stg_deel_billing__collection_events__price_per_unit %}
Price per unit for the billable item.
{% enddocs %}

{% docs stg_deel_billing__collection_events__quantity %}
Quantity of units for this collection event.
{% enddocs %}

{% docs stg_deel_billing__collection_events__created_at %}
Timestamp when the collection event was created.
{% enddocs %}

{% docs stg_deel_billing__collection_events__updated_at %}
Timestamp when the collection event was last updated.
{% enddocs %}

{% docs stg_deel_billing__collection_events__date_service_start_at %}
Timestamp indicating when the service period started.
{% enddocs %}

{% docs stg_deel_billing__collection_events__date_service_start_end %}
Timestamp indicating when the service period ended.
{% enddocs %}

{% docs stg_deel_billing__collection_events__billing_metadata %}
Semi-structured metadata related to billing for this collection event.
{% enddocs %}

{% docs stg_deel_billing__collection_events__flow_document %}
Semi-structured document containing flow information for this collection event.
{% enddocs %}
