# int_netsuite_reconciliation_deposits

{% docs int_netsuite_reconciliation_deposits__contract_id %}
References publiccontractid
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__invoice_id %}
Id of the invoice
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__ns_invoice_id %}
Id of the invoice, from NS fields
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__ns_journal_entry_id %}
Journal Entry ID from NetSuite transaction lines
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__close_match %}
Indicates whether the local currency amounts (lc_amount and ns_lc_amount) are within 5 lc of each other
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__deposit_currency %}
Payment currency of the contract

For Shield refunds, this currency is the `currency` we get from connecting the deposit invoice to the `publicshield_deposit_refunds` table 
If this connection is not possible, then we assume the refund currency is the invoice currency on the deposit invoice
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__payment_currency %}
currency that the payment was made in
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__invoice_status %}
Status of the invoice
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__diff_lc %}
Difference between deposit lc_amount and ns_lc_amount
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__diff_usd %}
Difference between deposit usd_amount and ns_usd_amount
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__is_currency_match %}
Indicates whether deposit_currency matches ns_currency
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__is_deposit_date_match %}
Indicates whether transacted_date matches ns_transaction_date
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__is_deposit_year_month_match %}
Indicates whether transacted_date and ns_transaction_date are in the same month and year
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__is_lc_amount_approximate_match %}
Indicates whether the difference between lc_amount and ns_lc_amount is less than or equal to 1
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__is_usd_amount_approximate_match %}
Indicates whether the difference between usd_amount and ns_usd_amount is less than or equal to 5
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__lc_amount %}
Local currency amount from the deposit
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__contract_deposit_balance_lc %}
Current contract balance in LC, used as a filter to identify negative balance contracts
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__contract_deposit_balance_usd %}
Current contract balance in usd, used as a filter to identify negative balance contracts
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__ci_cn_fx_diff_usd %}
Difference between deposit amount and refund amount in USD, when LC = 0
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__rn_invoice_filter %}
Sometimes the same refund appears in multiple JEs, which makes the sum of deposit_liabilities incorrect
This field will be used to calculate the correct total for deposit_liabilities
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__match_case_description %}
Describes the matching case between deposit data and NetSuite data based on date and amount comparisons
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__ns_account_number %}
Account number from NetSuite transaction lines
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__ns_currency %}
Currency from NetSuite transaction lines
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__ns_lc_amount %}
Local currency amount from NetSuite transaction lines
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__ns_usd_amount %}
USD amount from NetSuite transaction lines
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__source %}
Indicates the data source: 'both' for matching deposit and NetSuite, 'deposit' for deposit only, 'netsuite' for NetSuite only
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__transaction_type %}
deposit of refund
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__type %}
Invoice type               
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__unique_key %}
Unique key generated from invoice_id, ns_journal_entry_id, and contract_id
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__is_dup_invoice %}
Indicates whether an invoice has duplicates by checking if the total count of records within the same invoice_id
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__is_dup_ns_je %}
Indicates whether an NS JE has duplicates by checking if the total count of records within the same NS JE
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__is_lc_amount_match %}
Indicates whether the diff between platform and ns amount match in LC
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__is_usd_amount_match %}
Indicates whether the diff between platform and ns amount match in LC
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__usd_amount %}
USD amount of the deposit, calculated using NetSuite amounts when available
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__ns_transaction_date %}
Transaction date from NetSuite
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__ns_reversal_date %}
Reversal date from NetSuite
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__transacted_date %}
Date which is derived from money_received_at
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__invoice_updated_at %}
Date which the invoice was last updated
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__ns_transaction_created_at %}
Date when the NS JE was created
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__ns_transaction_lines %}
Transaction lines that are included in the transaction aggregations
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__invoice_id_array %}
Array of invoice_id (child_invoice or credit note)
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__ns_reconciliation_id_array %}
Array of reconciliation_ids in NS JE 
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__ns_posting_date_array %}
Array of NS posting date 
{% enddocs %}

{% docs int_netsuite_reconciliation_deposits__ns_journal_entry_id_array %}
Array of NS journal_entry_id
{% enddocs %}
