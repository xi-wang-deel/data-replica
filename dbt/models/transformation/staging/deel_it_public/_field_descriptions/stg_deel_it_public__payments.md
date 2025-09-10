# stg_deel_it_public__payments

{% docs stg_deel_it_public__payments__id %}
Unique identifier for the payment. Primary key for the payments table.
{% enddocs %}

{% docs stg_deel_it_public__payments__created_at %}
Timestamp when the payment record was created.
{% enddocs %}

{% docs stg_deel_it_public__payments__payment_session_id %}
Identifier linking the payment to a payment session.
{% enddocs %}

{% docs stg_deel_it_public__payments__transaction_on %}
Date when the transaction occurred.
{% enddocs %}

{% docs stg_deel_it_public__payments__hofy_subsidiary_id %}
Identifier of the Hofy subsidiary associated with the payment.
{% enddocs %}

{% docs stg_deel_it_public__payments__billing_entity_id %}
Identifier of the billing entity associated with the payment.
{% enddocs %}

{% docs stg_deel_it_public__payments__provider %}
Payment provider used for processing the payment (e.g., 'stripe', 'two', 'paypal').
{% enddocs %}
