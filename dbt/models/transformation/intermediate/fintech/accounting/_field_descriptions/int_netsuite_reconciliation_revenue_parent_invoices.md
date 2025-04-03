# int_netsuite_reconciliation_revenue_parent_invoices

{% docs int_netsuite_reconciliation_revenue_parent_invoices__unique_key %}
Unique key generated from reconciliation_id, invoice_id, ns_account_number, ns_journal_entry_id, fintech_invoice_payment_status
{% enddocs %}

{% docs int_netsuite_reconciliation_revenue_parent_invoices__reconciliation_id %}
Unique identifier for each reconciliation entry
{% enddocs %}

{% docs int_netsuite_reconciliation_revenue_parent_invoices__ns_journal_entry_id %}
Journal entry ID from Netsuite
{% enddocs %}

{% docs int_netsuite_reconciliation_revenue_parent_invoices__invoice_id %}
Unique identifier for each invoice
{% enddocs %}

{% docs int_netsuite_reconciliation_revenue_parent_invoices__ns_account_number %}
Account number from Netsuite 
{% enddocs %}

{% docs int_netsuite_reconciliation_revenue_parent_invoices__source %}
Indicates whether the entry originates from pay-in, Netsuite, or both
{% enddocs %}

{% docs int_netsuite_reconciliation_revenue_parent_invoices__match_case_description %}
Describes the reconciliation case based on amount consistency and match conditions
{% enddocs %}

{% docs int_netsuite_reconciliation_revenue_parent_invoices__ns_account_name %}
Name of the Netsuite account 
{% enddocs %}

{% docs int_netsuite_reconciliation_revenue_parent_invoices__ns_account_description %}
Description of the Netsuite account
{% enddocs %}

{% docs int_netsuite_reconciliation_revenue_parent_invoices__fintech_invoice_payment_status %}
Status of the fintech invoice payment related to the reconciliation
{% enddocs %}

{% docs int_netsuite_reconciliation_revenue_parent_invoices__client_payment_invoice_type %}
Type of client payment 
{% enddocs %}

{% docs int_netsuite_reconciliation_revenue_parent_invoices__payin_rev_stream %}
Revenue stream classification
{% enddocs %}

{% docs int_netsuite_reconciliation_revenue_parent_invoices__payin_rev_amount_lc %}
Local currency amount for the pay-in revenue stream
{% enddocs %}

{% docs int_netsuite_reconciliation_revenue_parent_invoices__ns_lc_amount %}
Local currency amount recorded in Netsuite
{% enddocs %}

{% docs int_netsuite_reconciliation_revenue_parent_invoices__diff_lc %}
Difference in local currency between pay-in revenue and Netsuite records
{% enddocs %}

{% docs int_netsuite_reconciliation_revenue_parent_invoices__payin_rev_amount_usd %}
USD amount for the pay-in revenue stream
{% enddocs %}

{% docs int_netsuite_reconciliation_revenue_parent_invoices__ns_usd_amount %}
USD amount recorded in Netsuite
{% enddocs %}

{% docs int_netsuite_reconciliation_revenue_parent_invoices__diff_usd %}
Difference in USD between pay-in revenue and Netsuite records
{% enddocs %}

{% docs int_netsuite_reconciliation_revenue_parent_invoices__fintech_revenue_usd %}
Total fintech revenue in USD
{% enddocs %}

{% docs int_netsuite_reconciliation_revenue_parent_invoices__reconciliation_exists_in_tms %}
Indicates if the reconciliation entry exists in the TMS system
{% enddocs %}

{% docs int_netsuite_reconciliation_revenue_parent_invoices__is_amount_consistent_usd %}
Boolean flag indicating if the amount in USD matches exactly
{% enddocs %}

{% docs int_netsuite_reconciliation_revenue_parent_invoices__is_amount_close_match_usd %}
Boolean flag indicating if the amount in USD is a close match
{% enddocs %}

{% docs int_netsuite_reconciliation_revenue_parent_invoices__is_amount_consistent_lc %}
Boolean flag indicating if the amount in local currency matches exactly
{% enddocs %}

{% docs int_netsuite_reconciliation_revenue_parent_invoices__is_amount_close_match_lc %}
Boolean flag indicating if the amount in local currency is a close match
{% enddocs %}

{% docs int_netsuite_reconciliation_revenue_parent_invoices__has_multiple_invoice_type %}
Indicates whether the invoice has a reconciliation with a different client_invoice_payment_type (one-one, one-many, many-many)
{% enddocs %}

{% docs int_netsuite_reconciliation_revenue_parent_invoices__invoice_paid_at %}
Timestamp indicating when the invoice was paid
{% enddocs %}

{% docs int_netsuite_reconciliation_revenue_parent_invoices__ns_transaction_date %}
Transaction date recorded in Netsuite
{% enddocs %}

{% docs int_netsuite_reconciliation_revenue_parent_invoices__tms_transaction_created_at %}
Timestamp indicating when the transaction was created in the TMS system
{% enddocs %}

{% docs int_netsuite_reconciliation_revenue_parent_invoices__ns_posting_date %}
Posting period recorded in Netsuite
{% enddocs %}

{% docs int_netsuite_reconciliation_revenue_parent_invoices__invoice_id_array %}
Array of invoices
{% enddocs %}

{% docs int_netsuite_reconciliation_revenue_parent_invoices__reconciliation_id_array %}
Array of reconciliation_id
{% enddocs %}

{% docs int_netsuite_reconciliation_revenue_parent_invoices__invoice_status %}
Status of the invoices 
{% enddocs %}
