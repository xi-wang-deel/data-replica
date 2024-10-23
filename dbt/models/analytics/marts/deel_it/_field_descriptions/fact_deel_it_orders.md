{% docs fact_deel_it_orders__delivery_address_id %}
UUID for the address the order is to be delivered to
{% enddocs %}

{% docs fact_deel_it_orders__order_id %}
Primary key UUID for the order
{% enddocs %}

{% docs fact_deel_it_orders__residence_address_id %}
Residential address for the user if different from the delivery address
{% enddocs %}

{% docs fact_deel_it_orders__user_id %}
UUID for the user
{% enddocs %}

{% docs fact_deel_it_orders__delivery_fee_amount %}
Price to deliver the order
{% enddocs %}

{% docs fact_deel_it_orders__delivery_fee_currency %}
Currency for delivery fee
{% enddocs %}

{% docs fact_deel_it_orders__express_delivery_fee_amount %}
Price for express delivery for this order
{% enddocs %}

{% docs fact_deel_it_orders__express_delivery_fee_currency %}
Currency for express_delivery_fee_amount
{% enddocs %}

{% docs fact_deel_it_orders__is_manager_order %}
Whether this order is for an organization manager
{% enddocs %}

{% docs fact_deel_it_orders__issue_count %}
Count of issues with the order e.g. custom items or back orders
{% enddocs %}

{% docs fact_deel_it_orders__to_country_is_core %}
Whether the delivery address is in a core country
{% enddocs %}

{% docs fact_deel_it_orders__to_country_region %}
Region that the order is being delivered to
{% enddocs %}

{% docs fact_deel_it_orders__was_happy_order %}
Whether this was a happy order i.e. no issues with the delivery and no further support needed by the customer from CS
{% enddocs %}

{% docs fact_deel_it_orders__was_nenc %}
Whether there was No Extra Needed Communications. This order is only happy is was_nenc is false.
{% enddocs %}

{% docs fact_deel_it_orders__was_otif %}
Whether this order was delivered On Time In full. This order is only happy if was_otif is true.
{% enddocs %}

{% docs fact_deel_it_orders__was_request_fully_approved %}
Whether every item in this order was approved
{% enddocs %}

{% docs fact_deel_it_orders__was_request_partially_approved %}
Whether only some items in the order were approved
{% enddocs %}

{% docs fact_deel_it_orders__ordered_at %}
Date the order was placed
{% enddocs %}

