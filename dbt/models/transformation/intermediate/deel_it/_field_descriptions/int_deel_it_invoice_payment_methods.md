# int_deel_it_invoice_payment_methods

{% docs int_deel_it_invoice_payment_methods__invoice_id %}
Unique identifier for the invoice. This is the primary key linking to the invoices dimension and serves as the main identifier for payment method mapping.
{% enddocs %}

{% docs int_deel_it_invoice_payment_methods__payment_provider %}
The payment provider used to process the invoice payment (e.g., 'stripe', 'two', 'paypal'). This field consolidates provider information from both TWO payment system and Stripe.
{% enddocs %}

{% docs int_deel_it_invoice_payment_methods__payment_method %}
The specific payment method used within the payment provider (e.g., 'card', 'bank_transfer', 'wallet'). This field is primarily populated from Stripe payment sessions.
{% enddocs %}

{% docs int_deel_it_invoice_payment_methods__payment_session_type %}
The type of payment session used for processing the payment (e.g., 'checkout', 'payment_intent'). This field is specific to Stripe payment sessions.
{% enddocs %}

{% docs int_deel_it_invoice_payment_methods__count_payments %}
Total number of payments associated with this invoice across all payment providers. This includes both TWO payments and Stripe payments.
{% enddocs %}

{% docs int_deel_it_invoice_payment_methods__count_payment_methods %}
Total number of distinct payment methods used for this invoice across all payment providers. This helps identify invoices with multiple payment methods.
{% enddocs %}
