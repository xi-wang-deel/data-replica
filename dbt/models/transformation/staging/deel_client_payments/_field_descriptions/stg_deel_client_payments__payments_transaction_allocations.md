 # stg_deel_client_payments__payments_transaction_allocations

{% docs stg_deel_client_payments__payments_transaction_allocations__invoice_id %}
Foreign key referencing the Invoice table
{% enddocs %}

{% docs stg_deel_client_payments__payments_transaction_allocations__payments_transaction_allocations_id %}
Foreign key referencing the payment_transaction_allocation table
{% enddocs %}

{% docs stg_deel_client_payments__payments_transaction_allocations__payments_transaction_id %}
Foreign key referencing the payments_transaction table
{% enddocs %}

{% docs stg_deel_client_payments__payments_transaction_allocations__amount %}
transaction amount
{% enddocs %}

{% docs stg_deel_client_payments__payments_transaction_allocations__resource_type %}
Types: CLIENT_BALANCE, MANUAL_REFUND, and PAYMENT_STATEMENT
{% enddocs %}
