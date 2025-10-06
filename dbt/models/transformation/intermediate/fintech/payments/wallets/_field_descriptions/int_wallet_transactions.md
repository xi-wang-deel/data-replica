# int_wallet_transactions

{% docs int_wallet_transactions__contract_id %}
References public.contract.id
{% enddocs %}

{% docs int_wallet_transactions__profile_id %}
References public.profile.id
{% enddocs %}

{% docs int_wallet_transactions__transaction_id %}
Reference to the transaction this transaction belongs to
{% enddocs %}

{% docs int_wallet_transactions__amount %}
The amount of money to be transferred in the currency specified by the currency column. Payment amount.
{% enddocs %}

{% docs int_wallet_transactions__amount_usd %}
local currency amount converted to amount_usd
{% enddocs %}

{% docs int_wallet_transactions__currency %}
Currency code of the transfer. It is registered in three letters format.
{% enddocs %}

{% docs int_wallet_transactions__currency_fx_rate %}
int_forex table brings in fx rate for conversion date and currency symbol. This gives us our transaction fx rate
{% enddocs %}

{% docs int_wallet_transactions__status %}
Some providers will need to approve a new method before it can be used. For other providers the method will be created with the APPROVED status.
- NEW: The method has been newly created.
- PENDING: The payment provider has been called and the new method is waiting for callback approval.
- FAILED: The method creation was attempted and failed. This is a terminal state.
- APPROVED: The method creation has been attempted and was successful.
{% enddocs %}

{% docs int_wallet_transactions__transaction_type %}
Wallet transaction type
{% enddocs %}

{% docs int_wallet_transactions__created_at %}
Timestamp when the payments method record was created
{% enddocs %}

{% docs int_wallet_transactions__updated_at %}
Timestamp when the payments method record was last updated
{% enddocs %}

{% docs int_wallet_transactions__wallet_id %}
id of the wallet
{% enddocs %}

{% docs int_wallet_transactions__wallet_transaction_id %}
id of the wallet transaction
{% enddocs %}
