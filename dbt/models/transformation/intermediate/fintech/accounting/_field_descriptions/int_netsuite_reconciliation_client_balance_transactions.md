# int_netsuite_reconciliation_client_balance_transactions

{% docs int_netsuite_reconciliation_client_balance_transactions__unique_key %}
Primary key for the table and unique identifier for 1 reconciliation record between platform and Netsuite
{% enddocs %}

{% docs int_netsuite_reconciliation_client_balance_transactions__item_id %}
Identifier of the client balance transaction item in the Deel platform ledger
{% enddocs %}

{% docs int_netsuite_reconciliation_client_balance_transactions__ns_invoice_id %}
Identifier of the related invoice recorded in Netsuite
{% enddocs %}

{% docs int_netsuite_reconciliation_client_balance_transactions__ns_client_balance_transaction_id %}
Identifier of the client balance transaction in Netsuite derived from the external ID suffix
{% enddocs %}

{% docs int_netsuite_reconciliation_client_balance_transactions__ns_reconciliation_id %}
Identifier of the reconciliation record in Netsuite
{% enddocs %}

{% docs int_netsuite_reconciliation_client_balance_transactions__ns_journal_entry_id %}
Identifier of the journal entry in Netsuite associated with the transaction
{% enddocs %}

{% docs int_netsuite_reconciliation_client_balance_transactions__ns_transaction_id %}
Identifier of the raw transaction record in Netsuite
{% enddocs %}

{% docs int_netsuite_reconciliation_client_balance_transactions__transaction_type %}
Indicates whether the transaction is a credit or debit based on the amount sign
{% enddocs %}

{% docs int_netsuite_reconciliation_client_balance_transactions__join_type %}
Indicates which identifier was used to join platform and Netsuite records (invoice_id, client_balance_transaction_id, reconciliation_id)
{% enddocs %}

{% docs int_netsuite_reconciliation_client_balance_transactions__source %}
Shows whether the record exists in both systems, only on the platform, or only in Netsuite
{% enddocs %}

{% docs int_netsuite_reconciliation_client_balance_transactions__ns_external_id_prefix %}
Prefix of the Netsuite external ID specifying the transaction nature or source
{% enddocs %}

{% docs int_netsuite_reconciliation_client_balance_transactions__client_balance_type %}
Type from client_balance_transaction_reconciliation
{% enddocs %}

{% docs int_netsuite_reconciliation_client_balance_transactions__match_case_subtype %}
Detailed reconciliation classification describing the specific match status or issue
{% enddocs %}

{% docs int_netsuite_reconciliation_client_balance_transactions__match_case_type %}
High-level category of the reconciliation result
{% enddocs %}

{% docs int_netsuite_reconciliation_client_balance_transactions__amount_usd %}
Amount of the transaction in USD recorded on the Deel platform
{% enddocs %}

{% docs int_netsuite_reconciliation_client_balance_transactions__amount_lc %}
Amount of the transaction in local currency recorded on the Deel platform
{% enddocs %}

{% docs int_netsuite_reconciliation_client_balance_transactions__ns_amount_usd %}
Amount in USD recorded in Netsuite
{% enddocs %}

{% docs int_netsuite_reconciliation_client_balance_transactions__ns_amount_lc %}
Amount in local currency recorded in Netsuite
{% enddocs %}

{% docs int_netsuite_reconciliation_client_balance_transactions__diff_lc %}
difference between platform and Netsuite local currency amounts
{% enddocs %}

{% docs int_netsuite_reconciliation_client_balance_transactions__diff_usd %}
difference between platform and Netsuite USD amounts
{% enddocs %}

{% docs int_netsuite_reconciliation_client_balance_transactions__ns_transaction_date %}
Date when the transaction occurred in Netsuite
{% enddocs %}

{% docs int_netsuite_reconciliation_client_balance_transactions__ns_posting_date %}
Date when the transaction was posted in Netsuite
{% enddocs %}

{% docs int_netsuite_reconciliation_client_balance_transactions__created_at %}
Timestamp when the client balance transaction was created on the platform
{% enddocs %}

{% docs int_netsuite_reconciliation_client_balance_transactions__available_at %}
Timestamp when the transaction amount became available on the platform
{% enddocs %}

{% docs int_netsuite_reconciliation_client_balance_transactions__client_balance_transaction_id_array %}
Array listing all related client_balance_transaction_id
{% enddocs %}

{% docs int_netsuite_reconciliation_client_balance_transactions__ns_journal_entry_id_array %}
Array listing all related Netsuite journal entry IDs
{% enddocs %}

{% docs int_netsuite_reconciliation_client_balance_transactions__ns_reconciliation_id_array %}
Array listing all related Netsuite reconciliation IDs
{% enddocs %}

{% docs int_netsuite_reconciliation_client_balance_transactions__ns_transaction_id_array %}
Array listing all related Netsuite transaction IDs
{% enddocs %}

{% docs int_netsuite_reconciliation_client_balance_transactions__ns_posting_date_array %}
Array listing all related Netsuite posting_date
{% enddocs %}

{% docs int_netsuite_reconciliation_client_balance_transactions__ns_created_by_email_array %}
Array listing NS created_by_email
{% enddocs %}

{% docs int_netsuite_reconciliation_client_balance_transactions__ns_journal_entry_id_paired_array %}
Array listing of NS journal entries that are linked to the same client_balance_transaction_id and matched
{% enddocs %}

{% docs int_netsuite_reconciliation_client_balance_transactions__ns_memo_array %}
Array listing all related Netsuite transaction memos
{% enddocs %}

{% docs int_netsuite_reconciliation_client_balance_transactions__organization_id_array %}
Array listing all related organization IDs
{% enddocs %}

{% docs int_netsuite_reconciliation_client_balance_transactions__tms_receiver_id %}
TMS receiver ID from treasury reconciliations
{% enddocs %}

{% docs int_netsuite_reconciliation_client_balance_transactions__tms_sender_id %}
TMS sender ID from treasury reconciliations
{% enddocs %}

{% docs int_netsuite_reconciliation_client_balance_transactions__tms_explanation %}
TMS explanation from treasury reconciliations
{% enddocs %}

{% docs int_netsuite_reconciliation_client_balance_transactions__tms_financial_transaction_id_array %}
Array listing all related TMS financial transaction IDs
{% enddocs %}

{% docs int_netsuite_reconciliation_client_balance_transactions__type_array %}
Array listing all related client_balance_transaction.type
{% enddocs %}

{% docs int_netsuite_reconciliation_client_balance_transactions__adjusted_type_array %}
Array listing all related client_balance_transaction.adjusted_type
{% enddocs %}
