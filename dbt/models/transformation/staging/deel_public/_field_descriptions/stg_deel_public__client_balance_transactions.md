# stg_deel_public__client_balance_transactions

{% docs stg_deel_public__client_balance_transactions__client_balance_transaction_id %}
Primary key
{% enddocs %}

{% docs stg_deel_public__client_balance_transactions__organization_id %}
Reference to Organizations table
{% enddocs %}

{% docs stg_deel_public__client_balance_transactions__item_id %}
ID of the item which the transaction belongs to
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
Date when the transaction is available for use. A null value means it is not available yet
{% enddocs %}
