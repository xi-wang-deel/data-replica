# stg_deel_wallets__transactions

{% docs stg_deel_wallets__transactions__operation_id %}
Operation the transaction relates to. Multiple transaction with the same operation id refer to the same operation
{% enddocs %}

{% docs stg_deel_wallets__transactions__wallet_id %}
Wallet the transaction is related to
{% enddocs %}

{% docs stg_deel_wallets__transactions__transaction_id %}
Unique id of the transaction
{% enddocs %}

{% docs stg_deel_wallets__transactions__transaction_group_id %}
Group id of the transaction
{% enddocs %}

{% docs stg_deel_wallets__transactions__transaction_type %}
Type of the transaction (e.g.: invoice, withdraw, card spend, etc)
{% enddocs %}

{% docs stg_deel_wallets__transactions__operation_key %}
Operation key required for the transaction, could be withdraw, transfer, deposit
{% enddocs %}

{% docs stg_deel_wallets__transactions__state %}
State of the transaction
{% enddocs %}

{% docs stg_deel_wallets__transactions__currency %}
Currency of the transaction
{% enddocs %}

{% docs stg_deel_wallets__transactions__amount %}
Amount of this transaction, can be positive for credit and negative for debit
{% enddocs %}

{% docs stg_deel_wallets__transactions___fivetran_synced %}
The UTC timestamp when Fivetran last successfully synced the row.
{% enddocs %}

{% docs stg_deel_wallets__transactions__created_at %}
Time when this transaction was created
{% enddocs %}

{% docs stg_deel_wallets__transactions__updated_at %}
Time when this transaction was updated
{% enddocs %}

{% docs stg_deel_wallets__transactions__metadata %}
Additional Metadata. Depends on the type and operation
{% enddocs %}

{% docs stg_deel_wallets__transactions__transaction_reference %}
Reference for the transaction (e.g.: invoice number)
{% enddocs %}

{% docs stg_deel_wallets__transactions__idempotency_key %}
Unique identifier for the transaction
{% enddocs %}

{% docs stg_deel_wallets__transactions__provider_reference %}
Reference ID provided by the payment provider
{% enddocs %}

{% docs stg_deel_wallets__transactions__tx_type %}
Type of the transaction (e.g.: transfer_in, transfer_out, hold_debit, …)
{% enddocs %}