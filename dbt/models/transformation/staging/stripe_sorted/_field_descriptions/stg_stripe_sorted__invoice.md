# stg_stripe_sorted__invoice
{% docs stripe_sorted__invoice_invoice_id %}
The primary key for the Invoice table in Stripe. 
{% enddocs %}

{% docs stripe_sorted__invoice_customer_id %}
The ID of the customer who will be billed.
{% enddocs %}

{% docs stripe_sorted__invoice_payment_intent_id %}
ID of the PaymentIntent associated with this invoice.
{% enddocs %}

{% docs stripe_sorted__invoice_invoice_subscription_id %}
The ID of the subscription that the invoice pertains to,
{% enddocs %}

{% docs stripe_sorted__invoice_billing %}
Bill
{% enddocs %}

{% docs stripe_sorted__invoice_billing_reason %}
Indicates the reason why the invoice was created.
{% enddocs %}

{% docs stripe_sorted__invoice_currency %}
Three-letter ISO currency code, in lowercase.
{% enddocs %}

{% docs stripe_sorted__invoice_status %}
Status of the invoice.
{% enddocs %}

{% docs stripe_sorted__invoice_amount_due %}
Final amount due at this time for this invoice. 
If the invoice’s total is smaller than the minimum charge amount, for example, or 
if there is account credit that can be applied to the invoice, 
the amount_due may be 0. If there is a positive starting_balance for the invoice (the customer owes money), 
the amount_due will also take that into account.
The charge that gets generated for the invoice will be for the amount specified in amount_due.
{% enddocs %}

{% docs stripe_sorted__invoice_amount_paid %}
The amount, in cents, that was paid.
{% enddocs %}

{% docs stripe_sorted__invoice_amount_remaining %}
The amount remaining, in cents, that is due. 
{% enddocs %}

{% docs stripe_sorted__invoice_attempt_count %}
Number of payment attempts made for this invoice, from the perspective of the payment retry schedule.
{% enddocs %}

{% docs stripe_sorted__invoice_attempted %}
Whether a payment attempt is made
{% enddocs %}

{% docs stripe_sorted__invoice_auto_advance %}
Controls whether Stripe will perform automatic collection of the invoice. 
When false, the invoice’s state will not automatically advance without an explicit action.
{% enddocs %}

{% docs stripe_sorted__invoice_created_at %}
Time at which the object was created.
{% enddocs %}

{% docs stripe_sorted__invoice_due_date %}
The date on which payment for this invoice is due.
This value will be null for invoices where collection_method=charge_automatically.
{% enddocs %}

{% docs stripe_sorted__invoice_finalized_at %}
The time that the invoic was finalized.
{% enddocs %}
