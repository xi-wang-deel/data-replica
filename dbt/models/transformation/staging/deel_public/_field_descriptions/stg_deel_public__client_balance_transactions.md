# stg_deel_public__client_balance_transactions

{% docs stg_deel_public__client_balance_transactions__client_balance_transaction_id %}
Primary key
{% enddocs %}

{% docs stg_deel_public__client_balance_transactions__organization_id %}
Reference to Organizations table
{% enddocs %}

{% docs stg_deel_public__client_balance_transactions__item_id %}
ID of the item which the transaction belongs to:
    REFUND: 'REFUND', // public.invoice, matches REFUND_STATEMENT
    OVERPAYMENT: 'OVERPAYMENT', // public.invoice matches PAYMENT_STATEMENT
    WITHDRAWAL: 'WITHDRAWAL', // matches public.withdrawal
    PAYMENT: 'PAYMENT', // public.invoice matches PAYMENT_STATEMENT
    MANUAL_ADJUSTMENT: 'MANUAL_ADJUSTMENT', // doesnt match anything, managed by devs
    DEPOSIT_REFUND: 'DEPOSIT_REFUND', // matches public.invoice REFUND_STATEMENT
    ONE_OFF_FUNDING: 'ONE_OFF_FUNDING', // matches public.invoice, this is a funding invoice
    BALANCE_TRANSFER: 'BALANCE_TRANSFER', // matches payments.Transaction
    EOR_FUNDING_PAY_IN // matches public.invoice, this is funding statement
    EOR_FUNDING_PAY_OUT // matches public.invoice, matches payment statement
{% enddocs %}

{% docs stg_deel_public__client_balance_transactions__client_balance_transaction_oid %}
Unique identifier for the balance transactions without a sequential number
{% enddocs %}

{% docs stg_deel_public__client_balance_transactions__idempotency_key %}
The idempotency_key column holds a unique value for each transaction, used to ensure that each transaction is performed only once
{% enddocs %}

{% docs stg_deel_public__client_balance_transactions__currency %}
Currency of a client balance transaction
{% enddocs %}

{% docs stg_deel_public__client_balance_transactions__type %}
Transaction types
{% enddocs %}

{% docs stg_deel_public__client_balance_transactions__amount %}
Amount in currency
{% enddocs %}

{% docs stg_deel_public__client_balance_transactions__created_at %}
The timestamp of when the transaction was created
{% enddocs %}

{% docs stg_deel_public__client_balance_transactions__cancelled_at %}
The timestamp of when a transaction is cancelled
{% enddocs %}

{% docs stg_deel_public__client_balance_transactions__available_at %}
The timestamp of when a transaction is made available on client's balance
{% enddocs %}
