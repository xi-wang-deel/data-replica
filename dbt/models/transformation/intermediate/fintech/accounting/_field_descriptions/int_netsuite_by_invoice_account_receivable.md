## int_netsuite_by_invoice_account_receivable

{% docs int_netsuite_by_invoice_account_receivable__netsuite_invoice_id %}
Adjusted invoice id from int_netsuite_invoice_mapping model. Can be filled with other value than invoice ID.
{% enddocs %}

{% docs int_netsuite_by_invoice_account_receivable__netsuite_invoice_type %}
Invoice type from int_netsuite_invoice_mapping. Can be one of: child, parent, unknown.
{% enddocs %}

{% docs int_netsuite_by_invoice_account_receivable__has_netsuite_transaction_before_2024_01_01 %}
Boolean indicating if this invoice has a netsuite transaction before 2024_01_01. Applicable for all other fields has_netsuite_transaction_before_YYYY_MM_DD. 
{% enddocs %}

{% docs int_netsuite_by_invoice_account_receivable__netsuite_amount_2024_01_01_usd %}
Netsuite total invoice amount in usd as of 2024_01_01. Applicable for all the other fields  netsuite_amount_YYYY_MM_DD_usd 
{% enddocs %}

{% docs int_netsuite_by_invoice_account_receivable__netsuite_amount_2024_01_01_lc %}
Netsuite total invoice amount in lc as of 2024_01_01. Applicable for all the other fields  netsuite_amount_YYYY_MM_DD_lc
{% enddocs %}