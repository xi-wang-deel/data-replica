{% docs fact_deel_it_requests__delivery_address_id %}
Foreign key for the shipping address this request is to be delivered to
{% enddocs %}

{% docs fact_deel_it_requests__id %}
Primary key for the request. Same as order_id.
{% enddocs %}

{% docs fact_deel_it_requests__organization_id %}
Foreign key for the customer organization
{% enddocs %}

{% docs fact_deel_it_requests__public_id %}
Public ID for the request as shown in the admin panel
{% enddocs %}

{% docs fact_deel_it_requests__residence_address_id %}
Residential address of the user for the request. We allow users to ship to addresses other than their home address.
{% enddocs %}

{% docs fact_deel_it_requests__user_id %}
Foreign key for the user for whom this request is placed, i.e. the person who will receive the equipment
{% enddocs %}

{% docs fact_deel_it_requests__auto_approved %}
Whether this request was auto approved. We allow customer organizations to set policies for their teams such that if a request is in line with the policy it is auto approved.
{% enddocs %}

{% docs fact_deel_it_requests__created_by %}
User ID who created this request. Not always the end user, sometimes managers place orders for their teams.
{% enddocs %}

{% docs fact_deel_it_requests__decision_by %}
User ID who made the decision (approved or deny) on this order
{% enddocs %}

{% docs fact_deel_it_requests__delivery_address_country_code %}
Country code of the delivery address
{% enddocs %}

{% docs fact_deel_it_requests__delivery_address_country_name %}
Country name of the delivery address
{% enddocs %}

{% docs fact_deel_it_requests__delivery_address_is_core %}
Whether the delivery address is in a core country
{% enddocs %}

{% docs fact_deel_it_requests__delivery_address_region %}
Region name of the delivery address
{% enddocs %}

{% docs fact_deel_it_requests__delivery_fee_amount %}
Charge to the customer to delivery the requested items
{% enddocs %}

{% docs fact_deel_it_requests__delivery_fee_currency %}
Currency for delivery_fee_amount
{% enddocs %}

{% docs fact_deel_it_requests__express_delivery_fee_amount %}
If express delivery was requested this is the amount charged for shipping
{% enddocs %}

{% docs fact_deel_it_requests__express_delivery_fee_currency %}
Currency for express_delivery_fee_amount
{% enddocs %}

{% docs fact_deel_it_requests__is_manager_order %}
Whether the user for whom the order is placed is themselves a manager. In the hofy platform a manager is a specific user role with evelated authority.
{% enddocs %}

{% docs fact_deel_it_requests__note %}
Free hand notes from the user making the request
{% enddocs %}

{% docs fact_deel_it_requests__organization_approved_order_sequence %}
Number of approved requests the organization has made to date
{% enddocs %}

{% docs fact_deel_it_requests__organization_user_first_order_sequence %}
Number of requests the user has made to date
{% enddocs %}

{% docs fact_deel_it_requests__status %}
Overall status of the request e.g. completed
{% enddocs %}

{% docs fact_deel_it_requests__updated_by %}
User ID that last updated this request
{% enddocs %}

{% docs fact_deel_it_requests__user_approved_order_sequence %}
Number of approved requests the user has made to date
{% enddocs %}

{% docs fact_deel_it_requests__was_request_fully_approved %}
Whether all the items in this order were approved
{% enddocs %}

{% docs fact_deel_it_requests__was_request_fully_disapproved %}
Whether all of the items in this order were denied
{% enddocs %}

{% docs fact_deel_it_requests__was_request_partially_approved %}
Whether only some but not all of the items in this request were approved
{% enddocs %}

{% docs fact_deel_it_requests__created_at %}
When the request was created by the user
{% enddocs %}

{% docs fact_deel_it_requests__decision_at %}
When the decision was made to approve / deny the request
{% enddocs %}

{% docs fact_deel_it_requests__updated_at %}
When the request was last updated in any way
{% enddocs %}

