 # int_treasury_cash_classified

{% docs int_treasury_cash_classified__financial_account_id %}
Financial Account ID
{% enddocs %}

{% docs int_treasury_cash_classified__financial_transaction_id %}
id for financial transaction
{% enddocs %}

{% docs int_treasury_cash_classified__reconciliation_id %}
reconciliation id
{% enddocs %}

{% docs int_treasury_cash_classified__amount_usd %}
Invoice amount in USD
{% enddocs %}

{% docs int_treasury_cash_classified__contract_type %}
Type of contract (payg tasks, time based, etc.)
{% enddocs %}

{% docs int_treasury_cash_classified__currency %}
currency of transaction
{% enddocs %}

{% docs int_treasury_cash_classified__deel_platform_type %}
Deel Platform type
{% enddocs %}

{% docs int_treasury_cash_classified__direction %}
Direction of transaction
{% enddocs %}

{% docs int_treasury_cash_classified__invoice_payment_method %}
{% enddocs %}

{% docs int_treasury_cash_classified__invoice_type %}
For each invoice, classify if it's invoice or deposit. Also, which is the invoice contract type
{% enddocs %}

{% docs int_treasury_cash_classified__provider %}
financial provider
{% enddocs %}

{% docs int_treasury_cash_classified__full_cash_category %}
String categorizing the Cash Category | L1 | L2 
{% enddocs %}

{% docs int_treasury_cash_classified__cash_category_l1 %}
Shows the L1 category for each financial transaction (intercompany, funding, financial..)
{% enddocs %}

{% docs int_treasury_cash_classified__cash_category_l2 %}
Shows the L2 category for each financial transaction (intercompany, invoice, withdrawal)
{% enddocs %}

{% docs int_treasury_cash_classified__cash_category_l3 %}
Shows the L3 category for each financial transaction, adds the contract type to the cash_category_l2
{% enddocs %}

{% docs int_treasury_cash_classified__cash_category_method %}
Shows how the field source that classified each financial transaction (reconciliation_tags, financial_account, deel_platform_type)
{% enddocs %}

{% docs int_treasury_cash_classified__unique_key %}
Unique primary surrogate key (financial_transaction_id, invoice_type, contract_type)
{% enddocs %}

{% docs int_treasury_cash_classified__created_at %}
created at date for transaction
{% enddocs %}

{% docs int_treasury_cash_classified__fx_forecast_allocation %}
Allocation of each of the cash category to match the fx forecast mapping
{% enddocs %}