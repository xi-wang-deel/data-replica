# int_netsuite_reconciliation_contractor_withdrawals

{% docs int_netsuite_reconciliation_contractor_withdrawals__has_same_profile_id %}
Flag if NS and platform profile_id are the same
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__ns_profile_id %}
Profile_id from netsuite
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__ns_journal_entry_id %}
NetSuite journal entry id
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__ns_transaction_id %}
NetSuite transaction id
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__ns_transaction_line_id %}
NetSuite transaction line id
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__ns_external_id %}
NetSuite external id
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__ns_list_transaction_id %}
NetSuite list transaction id
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__ns_repayment_id %}
NetSuite repayment id - used for payout client refund reconciliation.
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__ns_payout_fee_id %}
NetSuite payout fee id - used for early_payout_revenue reconciliation
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__ns_advance_repayment_id %}
NetSuite advance repayment id - used for deel_advance_payout_and_fee reconciliation
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__profile_id %}
Contractor profile ID
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__tms_reconciliation_id %}
Treasury financial transaction reconciliation -id
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__failed_payout_financial_transaction_id %}
Reconciliation id for failed payout
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__transaction_id %}
Platform Transaction ID
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__amount_lc %}
Transaction amount in LKC
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__amount_usd %}
Transaction amount in USD
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__diff_lc %}
Difference between NS and platform amount, in local currency
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__diff_usd %}
Difference between NS and platform amount, in USD
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__is_amount_consistent %}
boolean to check if amount is consistent. 
It can compare amounts for: margin models, deel cards (TMS amount), and deel advance.
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__is_tms_reconciled %}
Flags if withdrawal is reconciled with tms transaction
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__is_contractor_blocked %}
Boolean indicating if the contractor is blocked on platform
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__ns_is_ns_automated_creation %}
Boolean indicating if the transaction was automatically uploaded on netsuite
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__is_withdrawal_with_many_reconciliations %}
Flag if the withdrawal has many reconciliations
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__is_netsuite_only_with_existing_reconciliation %}
For netsuite only transaction, indicates if it's a valid reconciliation
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__is_netsuite_only_with_failed_withdrawal %}
For netsuite only transaction, indicates if it's a failed withdrawal
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__is_date_match %}
Boolean indicating if both ns and platform date are matching.
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__source %}
Describes from which type of reconciliation this records is coming from.
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__match_case_description %}
Describes the matching case between platform data and NetSuite data based on date and amount comparisons
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__ns_amount_lc %}
NS journal entry amount in LC
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__ns_amount_usd %}
NS journal entry amount in USD
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__transaction_currency %}
Currency of the transaction
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__contract_contractor_type %}
Contract contractor type
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__ns_currency %}
Currency of the transactions on netsuite
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__unique_key %}
Unique key generated from transaction_id, tms_reconciliation_id, ns_journal_entry_id, tms_transaction_date, ns_repayment_id, ns_payout_fee_id, ns_advance_repayment_id, ns_transaction_id.
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__ns_transaction_date %}
netsuite transaction data
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__ns_posting_date %}
netsuite posting date
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__ns_reversal_date %}
Netsuite reversal date, only applicable for fx reevaluation
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__platform_date %}
Date used from platform, aligned with the timestamps used in Netsuite
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__paid_at %}
withdrawal paid at date
{% enddocs %}

{% docs int_netsuite_reconciliation_contractor_withdrawals__tms_transaction_date %}
Date of withdrawal, as per TMS
{% enddocs %}
