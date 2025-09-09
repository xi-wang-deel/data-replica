{% docs stg_hofy_s3__collection_requests__collection_shipment_id %}
UUID for the shipment 
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__collection_shipment_public_id %}
Public ID for the shipment as shown on admin
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__id %}
Primary Key. UUID for this request.
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__user_confirmed_address_id %}
The ID of the address for the collection. This is confirmed with the user before pickup, rather than relying on the address they declared at signup.
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__warehouse_id %}
UUID for the warehouse that the collection is being sent to.
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__additional_notes %}
Free hand notes from CS about the collection, usually explaining what happened rather than todo lists.
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__can_use_drop_point %}
The user says they can take the packages to a drop point.
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__collection_shipment_booked_on %}
Date the shipment was booked by CS
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__collection_shipment_class %}
Shipment class (standard, express)
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__collection_shipment_completed_on %}
When the shipment was delivered to the warehouse
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__collection_shipment_courier %}
Name of the courier company that did the collection
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__collection_shipment_courier_reference %}
Courier reference code for the collection
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__collection_shipment_scheduled_on %}
When the collection was due to be picked up at the users address
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__collection_shipment_status %}
Current shipment status for the collection, completed when done
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__collection_shipment_with_courier_on %}
Date the courier picked up the collection
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__form_link %}
Link to the form we send the user. The form is for them to tell us the collection address, available dates and packaging status.
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__form_sent_at_times %}
List of timestamps when we sent the form to the user.
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__form_sent_count %}
How many times we sent the form to the user. Sometimes we have to hastle and chase users to fill in the form.
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__is_main_hofy_warehouse %}
Whether the warehouse the shipment is going to is one of our three main warehouses.
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__number_of_parcels_to_collect %}
Count of boxes the courier needs to pick up.
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__packaging_tracking_link %}
Tracking link for packaging that we sent to the  user to box up the items.
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__packaging_tracking_reference %}
Tracking link for the packaging shipment. E.g. click this link, shows you a DPD page to say where the order is.
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__pickup_country_code %}
Country code where the items are being collected from.
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__pickup_country_name %}
Country name where the items are being collected from.
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__pickup_country_region %}
Country region where the items are being collected from.
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__shipment_labels_status %}
Status of the shipment labels
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__status %}
Overall status of the collection request.
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__user_availability %}
List of dates when the user would be available for collection. Used by CS to schedule a pickup with the courier.
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__user_availability_1 %}
First entry from user_availability
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__user_availability_2 %}
Second entry from user_availability
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__user_availability_3 %}
Third entry from user_availability
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__user_availability_4 %}
Fourth entry from user_availability
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__user_availability_count %}
Number of available dates the user has provided for collection options
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__warehouse_country_name %}
Country of the warehouse receiving the collection
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__warehouse_country_region %}
Region of the warehouse receiving the collection
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__warehouse_name %}
Name of the warehouse receiving the collection
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__was_cancelled %}
Whether the collection was cancelled
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__was_completed %}
Whether the collection was completed
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__was_escalated %}
Whether the collection was escalated to a manager because the user did not respond (or there was another issue)
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__collection_shipment_created_at %}
Date the shipment for the collection was created by the system (not when it was booked or scheduled)
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__created_at %}
When the collection request was originally created
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__first_active_at %}
When the collection request became active in our system - use this for "when did the collection process start"
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__first_escalated_at %}
First date when the collection was escalated to a manager because of user issues
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__form_first_sent_at %}
First time we sent the user the form
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__form_last_opened_by_user_at %}
Last date the user opened the from
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__form_last_sent_at %}
Last time we sent the user the form
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__last_cancelled_at %}
Collections can be cancelled multiple times. This is the latest timestamp from that series.
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__last_completed_at %}
When the collection was finally all done and completed. Can be multiple values because collections can be reopened (e.g. missing an item)
{% enddocs %}

{% docs stg_hofy_s3__collection_requests__packaging_sent_to_user_date %}
Date the packaging was dispatched to the user
{% enddocs %}


