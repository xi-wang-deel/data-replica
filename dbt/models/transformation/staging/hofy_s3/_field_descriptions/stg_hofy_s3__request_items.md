{% docs stg_hofy_s3__request_items__assignment_id %}
Foreign key for the assignment that satisfied this request, null if never assigned
{% enddocs %}

{% docs stg_hofy_s3__request_items__id %}
Primary key for this item request
{% enddocs %}

{% docs stg_hofy_s3__request_items__order_id %}
Foreign key for request of which this was one line item. Note that order_id and request_id are identical.
{% enddocs %}

{% docs stg_hofy_s3__request_items__service_bundle_id %}
Foreign key for the service contract addon
{% enddocs %}

{% docs stg_hofy_s3__request_items__variant_id %}
Foreign key for the variant being requested
{% enddocs %}

{% docs stg_hofy_s3__request_items__warranty_bundle_id %}
Foreign key for the warranty contract addon
{% enddocs %}

{% docs stg_hofy_s3__request_items__acquisition_type %}
Type of acquisition rental or purchase
{% enddocs %}

{% docs stg_hofy_s3__request_items__budget_amount %}
Amount of the users budget that would be consumed by this request
{% enddocs %}

{% docs stg_hofy_s3__request_items__budget_currency %}
Currency for budget_amount
{% enddocs %}

{% docs stg_hofy_s3__request_items__created_by %}
User ID who created this request. Not always the end user, sometimes managers place orders for their teams.
{% enddocs %}

{% docs stg_hofy_s3__request_items__express_delivery_requested %}
Whether express delivery was requested on this item
{% enddocs %}

{% docs stg_hofy_s3__request_items__is_approved %}
Whether this users request has been approved either by their manager or an auto approve
{% enddocs %}

{% docs stg_hofy_s3__request_items__payment_schema %}
Payment terms upfront, annual, monthly
{% enddocs %}

{% docs stg_hofy_s3__request_items__rental_term %}
If a rental, how many months is the rental for
{% enddocs %}

{% docs stg_hofy_s3__request_items__service_payment_schema %}
Payment terms for the service contract addon
{% enddocs %}

{% docs stg_hofy_s3__request_items__status %}
Status of this request item e.g. completed, placed, processing, ready_to_ship or shipped
{% enddocs %}

{% docs stg_hofy_s3__request_items__updated_by %}
ID of the last user to update this request
{% enddocs %}

{% docs stg_hofy_s3__request_items__warranty_payment_schema %}
Payment terms for the warranty contract addon
{% enddocs %}

{% docs stg_hofy_s3__request_items__was_request_fully_approved %}
Whether the request (of which this is only one line item) was fully approved
{% enddocs %}

{% docs stg_hofy_s3__request_items__was_request_fully_disapproved %}
Whether the request (of which this is only one line item) was fully denied
{% enddocs %}

{% docs stg_hofy_s3__request_items__was_request_partially_approved %}
Whether the request (of which this is only one line item) was partially approved. This is useful if we want to find items that were approved but were part of a request where not all the items were approved (and vice versa)
{% enddocs %}

{% docs stg_hofy_s3__request_items__created_at %}
Date the item was requested
{% enddocs %}

{% docs stg_hofy_s3__request_items__status_updated_at %}
Date the status field was last updated
{% enddocs %}

{% docs stg_hofy_s3__request_items__updated_at %}
Date the request was last updated
{% enddocs %}


