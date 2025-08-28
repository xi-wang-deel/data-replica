# stg_deel_client_payments__payment_statement_transactions

{% docs stg_deel_client_payments__payment_statement_transactions__payment_statement_transaction_id %}
Primary key for the payment allocation
{% enddocs %}

{% docs stg_deel_client_payments__payment_statement_transactions__payment_statement_id %}
Foreign key referencing the invoice.id table
{% enddocs %}

{% docs stg_deel_client_payments__payment_statement_transactions__payment_method_id %}
Payment method id used for the payment
{% enddocs %}

{% docs stg_deel_client_payments__payment_statement_transactions__payment_method_vendor_id %}
Payment method vendor id used for the payment
{% enddocs %}

{% docs stg_deel_client_payments__payment_statement_transactions__exchanged_currency %}
Currency of the exchanged amount, can be different from the payment statement payment currency
{% enddocs %}

{% docs stg_deel_client_payments__payment_statement_transactions__payment_method %}
Stores the type of payment method
{% enddocs %}

{% docs stg_deel_client_payments__payment_statement_transactions__payment_method_vendor %}
Stores the vendor used to execute the payment
{% enddocs %}

{% docs stg_deel_client_payments__payment_statement_transactions__payment_amount %}
Payment amount of the payment statement settled with the payment method
{% enddocs %}

{% docs stg_deel_client_payments__payment_statement_transactions__exchanged_amount %}
In case the payment method performs an exchange, the exchanged_amount represent how much was exchanged to get the payment amount, example, fee credits are tracked in USD, so this amount represent how much USD was exchanged to get the payment amount
{% enddocs %}

{% docs stg_deel_client_payments__payment_statement_transactions__payment_processing_fee %}
Payment processing fee for this transaction
{% enddocs %}

{% docs stg_deel_client_payments__payment_statement_transactions__created_at %}
Timestamp when the payment allocation was created
{% enddocs %}

{% docs stg_deel_client_payments__payment_statement_transactions__updated_at %}
Timestamp when the payment allocation was last updated
{% enddocs %}

{% docs stg_deel_client_payments__payment_statement_transactions__metadata %}
Metadata structure explaining the calculation of the payment amount and payment processing fee, structure depends on the payment method type
{% enddocs %}

{% docs stg_deel_client_payments__payment_statement_transactions__status %}
Current status of the payment statement transaction.
{% enddocs %}

{% docs stg_deel_client_payments__payment_statement_transactions__payment_provider_reference %}
Reference identifier provided by the payment provider for this transaction.
{% enddocs %}

{% docs stg_deel_client_payments__payment_statement_transactions__estimated_settlement_at %}
Estimated timestamp when the payment transaction is expected to settle.
{% enddocs %}