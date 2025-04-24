# int_netsuite_reconciliation_prepaid_billing_liability

{% docs int_netsuite_reconciliation_prepaid_billing_liability__unique_key %}
Unique identifier, surrogate of invoice_id and netsuite_journal_entry_id
{% enddocs %}

{% docs int_netsuite_reconciliation_prepaid_billing_liability__invoice_id %}
Identifier of the invoice from either platform or Netsuite used in the reconciliation
{% enddocs %}

{% docs int_netsuite_reconciliation_prepaid_billing_liability__reconciliation_id %}
Identifier of the reconciliation event related to the invoice
{% enddocs %}

{% docs int_netsuite_reconciliation_prepaid_billing_liability__ns_journal_entry_id %}
Journal entry ID associated with the invoice in Netsuite
{% enddocs %}

{% docs int_netsuite_reconciliation_prepaid_billing_liability__ns_reconciliation_id %}
Reconciliation ID related to the invoice in Netsuite
{% enddocs %}

{% docs int_netsuite_reconciliation_prepaid_billing_liability__ns_transaction_id %}
Transaction ID from Netsuite linked to the invoice
{% enddocs %}

{% docs int_netsuite_reconciliation_prepaid_billing_liability__source %}
Source of the record, indicating whether it originated from platform or Netsuite only
{% enddocs %}

{% docs int_netsuite_reconciliation_prepaid_billing_liability__ns_external_id_prefix %}
Prefix from Netsuite external ID used to identify the invoice
{% enddocs %}

{% docs int_netsuite_reconciliation_prepaid_billing_liability__match_case_subtype %}
Detailed categorization of how the invoice and its amounts were matched
{% enddocs %}

{% docs int_netsuite_reconciliation_prepaid_billing_liability__match_case_type %}
General classification of the match case type (e.g., without issues, with issues, netsuite only)
{% enddocs %}

{% docs int_netsuite_reconciliation_prepaid_billing_liability__amount_usd %}
Amount of the invoice in USD as recorded by the platform
{% enddocs %}

{% docs int_netsuite_reconciliation_prepaid_billing_liability__amount_lc %}
Amount of the invoice in local currency as recorded by the platform
{% enddocs %}

{% docs int_netsuite_reconciliation_prepaid_billing_liability__ns_amount_usd %}
Amount of the invoice in USD as recorded in Netsuite
{% enddocs %}

{% docs int_netsuite_reconciliation_prepaid_billing_liability__ns_amount_lc %}
Amount of the invoice in local currency as recorded in Netsuite
{% enddocs %}

{% docs int_netsuite_reconciliation_prepaid_billing_liability__diff_lc %}
Difference in local currency amount between platform and Netsuite
{% enddocs %}

{% docs int_netsuite_reconciliation_prepaid_billing_liability__diff_usd %}
Difference in USD amount between platform and Netsuite
{% enddocs %}

{% docs int_netsuite_reconciliation_prepaid_billing_liability__ns_transaction_date %}
Date of the transaction as recorded in Netsuite
{% enddocs %}

{% docs int_netsuite_reconciliation_prepaid_billing_liability__ns_posting_date %}
Posting period recorded in Netsuite
{% enddocs %}

{% docs int_netsuite_reconciliation_prepaid_billing_liability__tms_transaction_at %}
Timestamp when the transaction was recorded in the treasury system
{% enddocs %}

{% docs int_netsuite_reconciliation_prepaid_billing_liability__paid_at %}
Timestamp indicating when the invoice was paid
{% enddocs %}

{% docs int_netsuite_reconciliation_prepaid_billing_liability__money_received_at %}
Timestamp indicating when the money was received
{% enddocs %}

{% docs int_netsuite_reconciliation_prepaid_billing_liability__issued_at %}
Timestamp indicating when the invoice was issued
{% enddocs %}

{% docs int_netsuite_reconciliation_prepaid_billing_liability__ns_journal_entry_id_array %}
Array of journal entry IDs associated with the invoice in Netsuite
{% enddocs %}

{% docs int_netsuite_reconciliation_prepaid_billing_liability__ns_reconciliation_id_array %}
Array of reconciliation IDs related to the invoice in Netsuite
{% enddocs %}

{% docs int_netsuite_reconciliation_prepaid_billing_liability__ns_transaction_id_array %}
Array of transaction IDs from Netsuite linked to the invoice
{% enddocs %}