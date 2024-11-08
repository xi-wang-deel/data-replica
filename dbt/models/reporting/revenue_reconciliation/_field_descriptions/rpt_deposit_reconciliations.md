# rpt_deposit_reconciliations

{% docs rpt_deposit_reconciliations__contract_id %}
References publiccontractid
{% enddocs %}

{% docs rpt_deposit_reconciliations__invoice_id %}
Id of the invoice
{% enddocs %}

{% docs rpt_deposit_reconciliations__ns_invoice_id %}
Id of the invoice, from NS fields
{% enddocs %}

{% docs rpt_deposit_reconciliations__ns_journal_entry_id %}
Journal Entry ID from NetSuite transaction lines
{% enddocs %}

{% docs rpt_deposit_reconciliations__close_match %}
Indicates whether the local currency amounts (lc_amount and ns_lc_amount) are within 5 lc of each other
{% enddocs %}

{% docs rpt_deposit_reconciliations__deposit_currency %}
Payment currency of the contract

For Shield refunds, this currency is the `currency` we get from connecting the deposit invoice to the `publicshield_deposit_refunds` table 
If this connection is not possible, then we assume the refund currency is the invoice currency on the deposit invoice
{% enddocs %}

{% docs rpt_deposit_reconciliations__payment_currency %}
currency that the payment was made in
{% enddocs %}

{% docs rpt_deposit_reconciliations__diff_lc %}
Difference between deposit lc_amount and ns_lc_amount
{% enddocs %}

{% docs rpt_deposit_reconciliations__diff_usd %}
Difference between deposit usd_amount and ns_usd_amount
{% enddocs %}

{% docs rpt_deposit_reconciliations__is_currency_match %}
Indicates whether deposit_currency matches ns_currency
{% enddocs %}

{% docs rpt_deposit_reconciliations__is_deposit_date_match %}
Indicates whether transacted_date matches ns_transaction_date
{% enddocs %}

{% docs rpt_deposit_reconciliations__is_deposit_year_month_match %}
Indicates whether transacted_date and ns_transaction_date are in the same month and year
{% enddocs %}

{% docs rpt_deposit_reconciliations__is_lc_amount_approximate_match %}
Indicates whether the difference between lc_amount and ns_lc_amount is less than or equal to 1
{% enddocs %}

{% docs rpt_deposit_reconciliations__is_usd_amount_approximate_match %}
Indicates whether the difference between usd_amount and ns_usd_amount is less than or equal to 5
{% enddocs %}

{% docs rpt_deposit_reconciliations__lc_amount %}
Local currency amount from the deposit
{% enddocs %}

{% docs rpt_deposit_reconciliations__match_case_description %}
Describes the matching case between deposit data and NetSuite data based on date and amount comparisons
{% enddocs %}

{% docs rpt_deposit_reconciliations__ns_account_number %}
Account number from NetSuite transaction lines
{% enddocs %}

{% docs rpt_deposit_reconciliations__ns_currency %}
Currency from NetSuite transaction lines
{% enddocs %}

{% docs rpt_deposit_reconciliations__ns_lc_amount %}
Local currency amount from NetSuite transaction lines
{% enddocs %}

{% docs rpt_deposit_reconciliations__ns_usd_amount %}
USD amount from NetSuite transaction lines
{% enddocs %}

{% docs rpt_deposit_reconciliations__source %}
Indicates the data source: 'both' for matching deposit and NetSuite, 'deposit' for deposit only, 'netsuite' for NetSuite only
{% enddocs %}

{% docs rpt_deposit_reconciliations__transaction_type %}
deposit of refund
{% enddocs %}

{% docs rpt_deposit_reconciliations__type %}
Invoice type               
{% enddocs %}

{% docs rpt_deposit_reconciliations__unique_key %}
Unique key generated from invoice_id, ns_journal_entry_id, and contract_id
{% enddocs %}

{% docs rpt_deposit_reconciliations__is_dup_invoice %}
Indicates whether an invoice has duplicates by checking if the total count of records within the same invoice_id
{% enddocs %}

{% docs rpt_deposit_reconciliations__is_dup_ns_je %}
Indicates whether an NS JE has duplicates by checking if the total count of records within the same NS JE
{% enddocs %}

{% docs rpt_deposit_reconciliations__usd_amount %}
USD amount of the deposit, calculated using NetSuite amounts when available
{% enddocs %}

{% docs rpt_deposit_reconciliations__ns_transaction_date %}
Transaction date from NetSuite
{% enddocs %}

{% docs rpt_deposit_reconciliations__transacted_date %}
Date which is derived from money_received_at
{% enddocs %}
