## int_reconciliation_invoices.sql

{% docs int_reconciliation_invoices__transaction_amount %}
Shows the transaction amount, multiplied by -1 if the transaction is outgoing
{% enddocs %}

{% docs int_reconciliation_invoices__transaction_usd_amount %}
Shows the transaction USD amount, multiplied by -1 if the transaction is outgoing
{% enddocs %}

{% docs int_reconciliation_invoices__transactions_fees_usd %}
Financial transaction fee in usd
{% enddocs %}

{% docs int_reconciliation_invoices__invoice_currency %}
Currency from fact_invoices
{% enddocs %}

{% docs int_reconciliation_invoices__is_currency_consistent %}
Checks if transaction_currency == invoice_currency
{% enddocs %}

{% docs int_reconciliation_invoices__transaction_currency %}
Financial transaction currency applied to bank transaction.
{% enddocs %}

# classified_tms_transactions

{% docs classified_tms_transactions__deel_platform_id %}
Deel platform id
{% enddocs %}

{% docs classified_tms_transactions__financial_account_id %}
"Financial Account ID"
{% enddocs %}

{% docs classified_tms_transactions__financial_transaction_id %}
"id for financial transaction"
{% enddocs %}

{% docs classified_tms_transactions__reconciliation_id %}
"reconciliation id"
{% enddocs %}

{% docs classified_tms_transactions__amount %}
"transaction amount lc"
{% enddocs %}

{% docs classified_tms_transactions__currency %}
"currency of transaction"
{% enddocs %}

{% docs classified_tms_transactions__deel_platform_type %}
"Deel Platform type"
{% enddocs %}

{% docs classified_tms_transactions__direction %}
"Direction of transaction"
{% enddocs %}

{% docs classified_tms_transactions__is_cash_pooling %}
"boolean to classify is cash pooling account"
{% enddocs %}

{% docs classified_tms_transactions__is_deel_emp_internal %}
"boolean to classify is internal employee"
{% enddocs %}

{% docs classified_tms_transactions__is_investments %}
"boolean for investment account"
{% enddocs %}

{% docs classified_tms_transactions__is_null_amount_usd %}
"boolean null amount usd"
{% enddocs %}

{% docs classified_tms_transactions__is_paygroup %}
"boolean for is it paygroup transaction"
{% enddocs %}

{% docs classified_tms_transactions__is_payroll_software_serv %}
"boolean is payroll software service"
{% enddocs %}

{% docs classified_tms_transactions__is_reconciled %}
"boolean is it reconciled"
{% enddocs %}

{% docs classified_tms_transactions__is_taxes_exp %}
"boolean is tax expenses"
{% enddocs %}

{% docs classified_tms_transactions__is_tms_tags_ap_payin %}
"boolean for tag in AP payin"
{% enddocs %}

{% docs classified_tms_transactions__is_tms_tags_ap_payout %}
"boolean is it a ap payout"
{% enddocs %}

{% docs classified_tms_transactions__is_tms_tags_bank_fee_payin %}
"boolean is bank fee payin"
{% enddocs %}

{% docs classified_tms_transactions__is_tms_tags_bank_fee_payout %}
"boolean for is bank fee payout"
{% enddocs %}

{% docs classified_tms_transactions__is_tms_tags_eor_gp_ap_others_payin %}
"boolean is eor + gp AP tags for payin"
{% enddocs %}

{% docs classified_tms_transactions__is_tms_tags_eor_gp_ap_others_payout %}
"boolean is eor + gp AP tags for payout"
{% enddocs %}

{% docs classified_tms_transactions__is_tms_tags_eor_payin %}
"boolean tagged for eor tms payin"
{% enddocs %}

{% docs classified_tms_transactions__is_tms_tags_eor_payout %}
"boolean tagged for eor tms payout"
{% enddocs %}

{% docs classified_tms_transactions__is_tms_tags_gp_payin %}
"boolean tms tagged gp payin"
{% enddocs %}

{% docs classified_tms_transactions__is_tms_tags_gp_payout %}
"boolean tms tagged gp payout"
{% enddocs %}

{% docs classified_tms_transactions__is_tms_tags_ic_payin %}
"boolean tms tagged ic payin"
{% enddocs %}

{% docs classified_tms_transactions__is_tms_tags_ic_payout %}
"boolean tms tagged ic payout"
{% enddocs %}

{% docs classified_tms_transactions__is_tms_tags_intercompany_payin %}
"boolean for tms_tags_intercompany_payin"
{% enddocs %}

{% docs classified_tms_transactions__is_tms_tags_intercompany_payout %}
"boolean for tms_tags_intercompany_payout"
{% enddocs %}

{% docs classified_tms_transactions__is_tms_tags_investments_payin %}
"boolean for tms_tags_investments_payin"
{% enddocs %}

{% docs classified_tms_transactions__is_tms_tags_investments_payout %}
"boolean for tms_tags_investments_payout"
{% enddocs %}

{% docs classified_tms_transactions__is_tms_tags_mobility_payin %}
"boolean for tms_tags_mobility_payin"
{% enddocs %}

{% docs classified_tms_transactions__is_tms_tags_mobility_payout %}
"boolean for tms_tags_mobility_payout"
{% enddocs %}

{% docs classified_tms_transactions__is_tms_tags_others_payin %}
"boolean for tms_tags_others_payin"
{% enddocs %}

{% docs classified_tms_transactions__is_tms_tags_others_payout %}
"boolean for tms_tags_others_payout"
{% enddocs %}

{% docs classified_tms_transactions__is_tms_tags_payout_ma_payin %}
"boolean for tms_tags_payout_ma_payin"
{% enddocs %}

{% docs classified_tms_transactions__is_tms_tags_payout_ma_payout %}
"boolean for tms_tags_payout_ma_payout"
{% enddocs %}

{% docs classified_tms_transactions__is_tms_tags_pyg_payin %}
"boolean for tms_tags_pyg_payin"
{% enddocs %}

{% docs classified_tms_transactions__is_tms_tags_pyg_payout %}
"boolean for tms_tags_pyg_payout"
{% enddocs %}

{% docs classified_tms_transactions__is_tms_tags_refund_payin %}
"boolean for tms_tags_refund_payin"
{% enddocs %}

{% docs classified_tms_transactions__is_tms_tags_refund_payout %}
"boolean for tms_tags_refund_payout"
{% enddocs %}

{% docs classified_tms_transactions__is_tms_tags_stock_options_payin %}
"boolean for tms_tags_stock_options_payin"
{% enddocs %}

{% docs classified_tms_transactions__is_tms_tags_stock_options_payout %}
"boolean for tms_tags_stock_options_payout"
{% enddocs %}

{% docs classified_tms_transactions__provider %}
"financial provider"
{% enddocs %}

{% docs classified_tms_transactions__type %}
"transaction type"
{% enddocs %}

{% docs classified_tms_transactions__usd_amount %}
"transaction usd amount"
{% enddocs %}

{% docs classified_tms_transactions__created_at %}
"created at date for transaction"
{% enddocs %}