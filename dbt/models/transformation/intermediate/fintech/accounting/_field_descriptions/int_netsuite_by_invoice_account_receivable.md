## int_netsuite_by_invoice_account_receivable

{% docs int_netsuite_by_invoice_account_receivable__netsuite_invoice_id %}
Adjusted invoice id from int_netsuite_invoice_mapping model. Can be filled with other value than invoice ID.
{% enddocs %}

{% docs int_netsuite_by_invoice_account_receivable__netsuite_array_journal_entry_id %}
Arrays of JE IDs
{% enddocs %}

{% docs int_netsuite_by_invoice_account_receivable__netsuite_invoice_type %}
Invoice type from int_netsuite_invoice_mapping. Can be one of: child, parent, unknown.
{% enddocs %}

{% docs int_netsuite_by_invoice_account_receivable__has_netsuite_transaction_before %}
Boolean indicating if this invoice has a netsuite transaction before the corresponding date. Applicable for all other fields has_netsuite_transaction_before_YYYY_MM_DD. 
{% enddocs %}

{% docs int_netsuite_by_invoice_account_receivable__netsuite_amount_usd %}
Netsuite total invoice amount in usd as of the correspondig date. Applicable for all the other fields  netsuite_amount_YYYY_MM_DD_usd 
{% enddocs %}

{% docs int_netsuite_by_invoice_account_receivable__netsuite_amount_lc %}
Netsuite total invoice amount in lc as of the corresponding date. Applicable for all the other fields  netsuite_amount_YYYY_MM_DD_lc
{% enddocs %}