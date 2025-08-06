# int_netsuite_reconciliation_contractor_payins

{% docs int_netsuite_reconciliation_contractor_payins__has_same_profile_id %}
Flag if NS and platform profile_id are the same
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__ns_is_ns_automated_creation %}
Boolean indicating if the transaction was automatically uploaded on netsuite
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__ns_profile_id %}
Profile_id from netsuite
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__ns_journal_entry_id %}
NetSuite journal entry id
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__ns_transaction_id %}
NetSuite transaction id
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__ns_transaction_line_id %}
NetSuite transaction line id
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__ns_external_id %}
NetSuite external id
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__ns_list_transaction_id %}
NetSuite list transaction id
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__ns_advance_id %}
Netsuite advance id
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__ns_invoice_paid_to_contractor_id %}
Netsuite invoice paid to contractor id (transaction id)
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__profile_id %}
Contractor profile ID
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__is_contractor_blocked %}
Boolean indicating if the contractor is blocked on platform
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__transaction_id %}
Platform Transaction ID
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__invoice_id %}
Platform Invoice ID
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__failed_payout_financial_transaction_id %}
Reconciliation id for failed payout
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__amount_lc %}
Transaction amount in LKC
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__amount_usd %}
Transaction amount in USD
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__diff_lc %}
Difference between NS and platform amount, in local currency
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__diff_usd %}
Difference between NS and platform amount, in USD
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__is_amount_consistent %}
boolean to check if amount is consistent. 
It can compare amounts for: margin models, deel cards (TMS amount), and deel advance.
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__source %}
Describes from which type of reconciliation this records is coming from.
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__match_case_description %}
Describes the matching case between platform data and NetSuite data based on date and amount comparisons
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__ns_amount_lc %}
NS journal entry amount in LC
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__ns_amount_usd %}
NS journal entry amount in USD
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__transaction_currency %}
Currency of the transaction
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__contract_contractor_type %}
Currency of the transaction
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__ns_currency %}
Currency of the transactions in Netsuite
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__unique_key %}
Unique key generated from transaction_id, invoice_id, ns_journal_entry_id
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__ns_transaction_date %}
netsuite transaction date
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__ns_posting_date %}
netsuite posting date
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__ns_reversal_date %}
netsuite reversal date, only applicable for fx reevaluation
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__platform_date %}
Platform date
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__paid_at %}
Payins paid at
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__paid_date %}
Payins paid date
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__invoice_paid_at %}
Payins paid at
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__invoice_paid_date %}
Payins paid date
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__is_date_match %}
Boolean indicating if both ns and platform date are matching.
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__is_tms_reconciled %}
Boolean indicating if the transaction has been reconciled in tms
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__tms_reconciliation_id %}
Id of the tms reconciliation
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__ns_invoice_id %}
Id of the invoice on netsuite
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__tms_transaction_date %}
Date of the transaction creation in tms
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_payins__return_financial_transaction_id %}
Id from return financial transaction
{% enddocs %}
