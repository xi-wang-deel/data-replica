# int_fintech_payout_failed_and_returned

{% docs int_fintech_payout_failed_and_returned__unique_key %}
A surrogate unique generated from the payout and return financial transactions
{% enddocs %}

{% docs int_fintech_payout_failed_and_returned__financial_transaction_id_payout %}
Identifier for the payout financial transaction
{% enddocs %}

{% docs int_fintech_payout_failed_and_returned__reconciliation_id_payout %}
Identifier for the reconciliation record related to the payout
{% enddocs %}

{% docs int_fintech_payout_failed_and_returned__document_id %}
Identifier linking the document (withdrawal_id, payslip_id, invoice_id) in the platform for the payout
{% enddocs %}

{% docs int_fintech_payout_failed_and_returned__financial_transaction_id_return %}
Identifier for the return financial transaction
{% enddocs %}

{% docs int_fintech_payout_failed_and_returned__reconciliation_id_return %}
Identifier for the reconciliation record related to the return
{% enddocs %}

{% docs int_fintech_payout_failed_and_returned__document_type %}
Type of the payout document indicating its category (e.g., Withdrawal, ClientRefund, etc.)
{% enddocs %}

{% docs int_fintech_payout_failed_and_returned__document_status %}
Processing status of the withdrawal document
{% enddocs %}

{% docs int_fintech_payout_failed_and_returned__bank_account_payout %}
Name of the bank (from tms) account used for the payout transaction
{% enddocs %}

{% docs int_fintech_payout_failed_and_returned__direction_payout %}
Indicates the direction of the payout transaction (e.g., INCOMING or OUTGOING)
{% enddocs %}

{% docs int_fintech_payout_failed_and_returned__tms_type_payout %}
Type of TMS reconciliation record for the payout (Third-Party, Inter-Company, Third Party, Undefined, Client Refund, Returned, Inter-Account)
{% enddocs %}

{% docs int_fintech_payout_failed_and_returned__currency_payout %}
Currency code used in the payout transaction
{% enddocs %}

{% docs int_fintech_payout_failed_and_returned__document_type_return %}
Type of the return document indicating its category (e.g., Withdrawal, ClientRefund, etc.)
{% enddocs %}

{% docs int_fintech_payout_failed_and_returned__direction_return %}
Indicates the direction of the payout transaction (e.g., INCOMING or OUTGOING)
{% enddocs %}

{% docs int_fintech_payout_failed_and_returned__tms_type_return %}
Type of TMS reconciliation record for the payout (Third-Party, Inter-Company, Third Party, Undefined, Client Refund, Returned, Inter-Account)
{% enddocs %}

{% docs int_fintech_payout_failed_and_returned__currency_return %}
Currency code used in the return transaction
{% enddocs %}

{% docs int_fintech_payout_failed_and_returned__amount_payout_lc %}
Amount of the payout in local currency
{% enddocs %}

{% docs int_fintech_payout_failed_and_returned__amount_payout_usd %}
Amount of the payout converted to USD
{% enddocs %}

{% docs int_fintech_payout_failed_and_returned__fixed_fee_payout_lc %}
Fixed fee charged on the payout in local currency
{% enddocs %}

{% docs int_fintech_payout_failed_and_returned__amount_return_lc %}
Amount of the return transaction in local currency
{% enddocs %}

{% docs int_fintech_payout_failed_and_returned__amount_return_usd %}
Amount of the return transaction converted to USD
{% enddocs %}

{% docs int_fintech_payout_failed_and_returned__fixed_fee_return_lc %}
Fixed fee charged on the return transaction in local currency.
{% enddocs %}

{% docs int_fintech_payout_failed_and_returned__cost_estimation_lc %}
Estimated total fee cost in local currency, combining payout and return fees.
{% enddocs %}

{% docs int_fintech_payout_failed_and_returned__total_cost_lc %}
Net cost in local currency calculated as the difference between payout and return amounts.
{% enddocs %}

{% docs int_fintech_payout_failed_and_returned__total_cost_usd %}
Net cost converted to USD using the return transaction’s conversion rate
{% enddocs %}

{% docs int_fintech_payout_failed_and_returned__perc_total_cost_usd %}
Ratio between the total_cost_usd and amount_payout_usd
{% enddocs %}

{% docs int_fintech_payout_failed_and_returned__days_payout_return %}
Number of days between the creation of the payout and return transactions
{% enddocs %}

{% docs int_fintech_payout_failed_and_returned__is_doc_type_consistent %}
Boolean flag indicating if the payout and return document types match.
{% enddocs %}

{% docs int_fintech_payout_failed_and_returned__is_doc_id_consistent %}
Boolean flag indicating if the payout and return document identifiers are consistent
{% enddocs %}

{% docs int_fintech_payout_failed_and_returned__is_currency_consistent %}
Boolean flag indicating if the payout and return currencies match
{% enddocs %}

{% docs int_fintech_payout_failed_and_returned__is_bank_account_consistent %}
Boolean flag indicating if the bank accounts for the payout and return transactions are the same
{% enddocs %}

{% docs int_fintech_payout_failed_and_returned__created_at_payout %}
Timestamp when the payout transaction was created
{% enddocs %}

{% docs int_fintech_payout_failed_and_returned__created_at_return %}
Timestamp when the return transaction was created
{% enddocs %}