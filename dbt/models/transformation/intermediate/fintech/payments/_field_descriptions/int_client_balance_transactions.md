# int_client_balance_transactions

{% docs int_client_balance_transactions__amount_usd %}
Amount in USD
{% enddocs %}

{% docs int_client_balance_transactions__adjusted_item_id %}
The client_balance_transactions table defines the client balance transactions for overpayments as "OVERPAYMENT"
In the finance layer, these need to be reclassified as BALANCE_TRANSFER to maintain internal consistency across all payment statements within our finance data models
The adjusted fields will resolve the inconsistencies between the definitions.
The 'BALANCE_TRANSFER' use the payment_transaction_id as the item_id
{% enddocs %}

{% docs int_client_balance_transactions__adjusted_type %}
The client_balance_transactions table defines the client balance transactions for overpayments as "OVERPAYMENT"
In the finance layer, these need to be reclassified as BALANCE_TRANSFER to maintain internal consistency across all payment statements within our finance data models
The adjusted fields will resolve the inconsistencies between the definitions.

Client balance transactions classified as OVERPAYMENT will be classified as BALANCE_TRANSFER
{% enddocs %}
