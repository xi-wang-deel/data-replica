
# stg_api__stripe_disputes

{% docs stg_api__stripe_disputes__stripe_dispute_id %}
Primary key
{% enddocs %}

{% docs stg_api__stripe_disputes__balance_transaction_id %}
Foreign key to balance transactions
{% enddocs %}

{% docs stg_api__stripe_disputes__stripe_charge_id %}
Foreign key to stripe charge
{% enddocs %}

{% docs stg_api__stripe_disputes__payment_intent_id %}
Foreign key to payment intent
{% enddocs %}

{% docs stg_api__stripe_disputes__status %}
Status of dispute
{% enddocs %}

{% docs stg_api__stripe_disputes__reason %}
Reason given by cardholder for dispute
{% enddocs %}

{% docs stg_api__stripe_disputes__object %}
String representing the object’s type
{% enddocs %}

{% docs stg_api__stripe_disputes__currency %}
Three-letter ISO currency code, in lowercase
{% enddocs %}

{% docs stg_api__stripe_disputes__amount %}
Disputed amount. Usually the amount of the charge, but it can differ (usually because of currency fluctuation or because only part of the order is disputed).
{% enddocs %}

{% docs stg_api__stripe_disputes__livemode %}
Has the value true if the object exists in live mode (production) or the value false if the object exists in test mode
{% enddocs %}

{% docs stg_api__stripe_disputes__is_charge_refundable %}
If true, it’s still possible to refund the disputed payment. After the payment has been fully refunded, no further funds are withdrawn from your Stripe account as a result of this dispute.
{% enddocs %}

{% docs stg_api__stripe_disputes__created %}
Timestamp at which the object was created
{% enddocs %}

{% docs stg_api__stripe_disputes__balance_transactions %}
List of zero, one, or two balance transactions that show funds withdrawn and reinstated to your Stripe account as a result of this dispute.
{% enddocs %}

{% docs stg_api__stripe_disputes__metadata %}
Set of key-value pairs that you can attach to an object. This can be useful for storing additional information about the object in a structured format.
{% enddocs %}

{% docs stg_api__stripe_disputes__evidence_details %}
Information about the evidence submission.
{% enddocs %}

{% docs stg_api__stripe_disputes__evidence %}
Evidence provided to respond to a dispute
{% enddocs %}
