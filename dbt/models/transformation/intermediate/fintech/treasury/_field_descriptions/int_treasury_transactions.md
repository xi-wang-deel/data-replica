## int_treasury_transactions

{% docs int_treasury_transactions__financial_transaction_id %}
PK
{% enddocs %}

{% docs int_treasury_transactions__financial_account_id %}
Unique identifier of each TMS financial account
{% enddocs %}

{% docs int_treasury_transactions__external_financial_account_id %}
Unique identifier of each TMS external financial account
{% enddocs %}

{% docs int_treasury_transactions__reconciliation_id %}
Unique identifier of each TMS Reconciliation
{% enddocs %}

{% docs int_treasury_transactions__payment_transaction_id %}
Unique identifier of each Payment Transaction
{% enddocs %}

{% docs int_treasury_transactions__created_at %}
Timestamp for financial account creation
{% enddocs %}

{% docs int_treasury_transactions__deleted_at %}
Timestamp for financial account deletion
{% enddocs %}

{% docs int_treasury_transactions__amount %}
Shows the transaction amount
{% enddocs %}

{% docs int_treasury_transactions__currency %}
Shows the transaction currency
{% enddocs %}

{% docs int_treasury_transactions__creator_type %}
Describes if the balance was created by system or manually
{% enddocs %}

{% docs int_treasury_transactions__creator_email %}
Shows the transaction creator email
{% enddocs %}

{% docs int_treasury_transactions__description %}
Gives more details about the transaction
{% enddocs %}

{% docs int_treasury_transactions__provider_ref %}
Unique reference to each provider
{% enddocs %}

{% docs int_treasury_transactions__provider %}
Shows the provider name
{% enddocs %}

{% docs int_treasury_transactions__account_no %}
Shows the account number
{% enddocs %}

{% docs int_treasury_transactions__direction %}
Describes the transaction movement (payin or payout):
            1.INCOMING
            2.OUTGOING
{% enddocs %}

{% docs int_treasury_transactions__usd_amount %}
Shows the transaction amount in USD
{% enddocs %}

{% docs int_treasury_transactions__attachments %}
Describes the attachment name
{% enddocs %}

{% docs int_treasury_transactions__explanation %}
Gives more detail on the transaction
{% enddocs %}

{% docs int_treasury_transactions__counter_party_currency %}
Shows the counter party currency in the transaction
{% enddocs %}

{% docs int_treasury_transactions__counter_party_amount %}
Shows the counter party amount in the transaction
{% enddocs %}

{% docs int_treasury_transactions__fee %}
Shows the transaction fee
{% enddocs %}

{% docs int_treasury_transactions__reconciliation_created_at %}
Date when the reconciliation was created
{% enddocs %}

{% docs int_treasury_transactions__provider_fx_rate %}
Exchange rate of the transaction from provider
{% enddocs %}

{% docs int_treasury_transactions__uploaded_at %}
Date when the transaction was uploaded at
{% enddocs %}

{% docs int_treasury_transactions__provider_tax_fee %}
Tax fee of the provider
{% enddocs %}

{% docs int_treasury_transactions__provider_rate %}
Fx rate of the provider
{% enddocs %}

{% docs int_treasury_transactions__provider_official_fx_rate %}
Official fx rate of the provider
{% enddocs %}

{% docs int_treasury_transactions__market_fx_rate %}
Market fx rate of the transaction
{% enddocs %}

{% docs int_treasury_transactions__is_last_transaction_per_financial_account %}
Flags if it's the last transaction in the financial account
{% enddocs %}

{% docs int_treasury_transactions__tax_fee %}
Tax fee of the transaction
{% enddocs %}

{% docs int_treasury_transactions__is_reconciled_within_window %}
Flags if the transaction is reconciled within the window
{% enddocs %}

{% docs int_treasury_transactions__is_grouped_reconciliation %}
Flags if one reconciliation has more than one financial_transaction_id 
{% enddocs %}

{% docs int_treasury_transactions__has_duplicate_payment_transaction_id %}
Flags if the financial_transaction_id has more than one payment_transaction_id
{% enddocs %}

{% docs int_treasury_transactions__provider_tax_fee_currency %}
Currency of the tax fee of the provider
{% enddocs %}
