{% docs deel_public_client_balance_transactions__id %}
{% enddocs %}

{% docs deel_public_client_balance_transactions__oid %}
Unique identifier for the balance transactions without a sequential number
{% enddocs %}

{% docs deel_public_client_balance_transactions__amount %}
Amount in currency
{% enddocs %}

{% docs deel_public_client_balance_transactions__currency %}
Currency of a client balance transaction
{% enddocs %}

{% docs deel_public_client_balance_transactions__organization_id %}
Reference to Organizations table
{% enddocs %}

{% docs deel_public_client_balance_transactions__item_id %}
ID of the item which the transaction belongs to
{% enddocs %}

{% docs deel_public_client_balance_transactions__idempotency_key %}
The idempotency_key column holds a unique value for each transaction, used to ensure that each transaction is performed only once
{% enddocs %}

{% docs deel_public_client_balance_transactions__created_at %}
The timestamp of when the transaction was created
{% enddocs %}

{% docs deel_public_client_balance_transactions__cancelled_at %}
The timestamp of when a transaction is cancelled
{% enddocs %}

{% docs deel_public_client_balance_transactions__type %}
Transaction types
{% enddocs %}

{% docs deel_public_client_balance_transactions__deleted_at %}
Artifically added field, it should be NULL
{% enddocs %}
