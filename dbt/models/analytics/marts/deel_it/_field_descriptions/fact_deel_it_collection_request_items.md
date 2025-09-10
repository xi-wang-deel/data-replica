# fact_deel_it_collection_request_items

{% docs fact_deel_it_collection_request_items__assignment_id %}
ID of the assignment for this collection. Null until the collection is approved.
{% enddocs %}

{% docs fact_deel_it_collection_request_items__collection_request_id %}
The overarching collection request of which this is one line item
{% enddocs %}

{% docs fact_deel_it_collection_request_items__collection_request_items_id %}
The primary key for this table
{% enddocs %}

{% docs fact_deel_it_collection_request_items__shipment_id %}
The ID for the shipment to collect this item once its been created
{% enddocs %}

{% docs fact_deel_it_collection_request_items__cardboard_box_packaging_status %}
Whether the user still has the shipping box the item came in. We usually ship items inside a big brown box.
{% enddocs %}

{% docs fact_deel_it_collection_request_items__disabled %}
System field
{% enddocs %}

{% docs fact_deel_it_collection_request_items__form_sent_count %}
How many times we've sent the collection info request form to the user
{% enddocs %}

{% docs fact_deel_it_collection_request_items__form_set_at_times %}
Timestamps for when we've sent the colection info request form to the user
{% enddocs %}

{% docs fact_deel_it_collection_request_items__manufacturer_packaging_status %}
Whether the user still has the manufacturers box the item came in.
{% enddocs %}

{% docs fact_deel_it_collection_request_items__missing_item %}
Whether this item is missing
{% enddocs %}

{% docs fact_deel_it_collection_request_items__number_of_parcels_to_collect %}
The number of parcels to collect for all items in this request
{% enddocs %}

{% docs fact_deel_it_collection_request_items__packaging_tracking_link %}
Tracking link e.g. DPD tracking page link for the collection
{% enddocs %}

{% docs fact_deel_it_collection_request_items__packaging_tracking_reference %}
Tracking link e.g. DPD tracking page link for the packaging. We sometimes send extra packaging to the user if they no longer have it, so we need to track that packaging to ensure it arrived before we try to collect the item.
{% enddocs %}

{% docs fact_deel_it_collection_request_items__shipment_completed_on %}
When the collected item arrives back at our warehouse.
{% enddocs %}

{% docs fact_deel_it_collection_request_items__shipment_labels_status %}
When we have to post shipment labels to the customer we track their status
{% enddocs %}

{% docs fact_deel_it_collection_request_items__shipment_status %}
Current status of the shipment for collecting this item
{% enddocs %}

{% docs fact_deel_it_collection_request_items__packaging_sent_to_user_date %}
Date when we sent new packaging to the user so they could box up the order ready for collection.
{% enddocs %}

