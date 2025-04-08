# int_fintech_payin_failed_and_returned

{% docs int_fintech_payin_failed_and_returned__unique_key %}
Primary key for the table and unique identifier for each failed or returned payin financial transaction
{% enddocs %}

{% docs int_fintech_payin_failed_and_returned__transaction_id_payin %}
Unique identifier for the payin financial transaction
{% enddocs %}

{% docs int_fintech_payin_failed_and_returned__reconciliation_id_payin %}
Identifier used to reconcile the payin financial transaction in TMS
{% enddocs %}

{% docs int_fintech_payin_failed_and_returned__document_id %}
Identifier of the document associated with the payin financial transaction
{% enddocs %}

{% docs int_fintech_payin_failed_and_returned__financial_transaction_id_return %}
Unique identifier for the return financial transaction
{% enddocs %}

{% docs int_fintech_payin_failed_and_returned__financial_reconciliation_id_return %}
Identifier used to reconcile the return financial transaction in TMS
{% enddocs %}

{% docs int_fintech_payin_failed_and_returned__document_type %}
Type of document linked to the financial transaction (e.g. invoice, withdrawal)
{% enddocs %}

{% docs int_fintech_payin_failed_and_returned__document_status %}
Current status of the document associated with the financial transaction
{% enddocs %}

{% docs int_fintech_payin_failed_and_returned__bank_account_payin %}
TMS Bank account used for the payin financial transaction
{% enddocs %}

{% docs int_fintech_payin_failed_and_returned__direction_payin %}
Direction of the financial transaction (e.g. INCOMING, OUTGOING)
{% enddocs %}

{% docs int_fintech_payin_failed_and_returned__tms_type_payin %}
Transaction type as defined in TMS for the payin financial transaction
{% enddocs %}

{% docs int_fintech_payin_failed_and_returned__currency_payin %}
Currency used in the payin financial transaction
{% enddocs %}

{% docs int_fintech_payin_failed_and_returned__document_type_return %}
Type of document associated with the return financial transaction
{% enddocs %}

{% docs int_fintech_payin_failed_and_returned__direction_return %}
Direction of the return financial transaction (e.g. INCOMING, OUTGOING)
{% enddocs %}

{% docs int_fintech_payin_failed_and_returned__tms_type_return %}
Transaction type in TMS system for the return financial transaction
{% enddocs %}

{% docs int_fintech_payin_failed_and_returned__currency_return %}
Currency used in the return financial transaction
{% enddocs %}

{% docs int_fintech_payin_failed_and_returned__amount_payin_lc %}
Amount of the payin financial transaction in local currency
{% enddocs %}

{% docs int_fintech_payin_failed_and_returned__amount_payin_usd %}
Amount of the payin financial transaction converted to USD
{% enddocs %}

{% docs int_fintech_payin_failed_and_returned__fixed_fee_payin_lc %}
Fixed fee charged for the payin financial transaction in local currency
{% enddocs %}

{% docs int_fintech_payin_failed_and_returned__amount_return_lc %}
Amount of the return financial transaction in local currency
{% enddocs %}

{% docs int_fintech_payin_failed_and_returned__amount_return_usd %}
Amount of the return financial transaction converted to USD
{% enddocs %}

{% docs int_fintech_payin_failed_and_returned__fixed_fee_return_lc %}
Fixed fee charged for the return financial transaction in local currency
{% enddocs %}

{% docs int_fintech_payin_failed_and_returned__cost_estimation_lc %}
Estimated total cost of the financial transaction in local currency
{% enddocs %}

{% docs int_fintech_payin_failed_and_returned__total_cost_lc %}
Actual total cost of the financial transaction in local currency
{% enddocs %}

{% docs int_fintech_payin_failed_and_returned__total_cost_usd %}
Total cost of the financial transaction converted to USD
{% enddocs %}

{% docs int_fintech_payin_failed_and_returned__perc_total_cost_usd %}
Percentage of the total cost over the financial transaction amount in USD
{% enddocs %}

{% docs int_fintech_payin_failed_and_returned__days_payin_return %}
Number of days between the payin and the return financial transaction
{% enddocs %}

{% docs int_fintech_payin_failed_and_returned__is_doc_type_consistent %}
Indicates whether the document types between payin and return financial transaction match
{% enddocs %}

{% docs int_fintech_payin_failed_and_returned__is_doc_id_consistent %}
Indicates whether the document IDs between payin and return financial transaction match
{% enddocs %}

{% docs int_fintech_payin_failed_and_returned__is_currency_consistent %}
Indicates whether the currencies used in payin and return financial transaction match
{% enddocs %}

{% docs int_fintech_payin_failed_and_returned__is_bank_account_consistent %}
Indicates whether the bank accounts used in payin and return financial transaction  match
{% enddocs %}

{% docs int_fintech_payin_failed_and_returned__created_at_payin %}
Timestamp of when the payin financial transaction was created
{% enddocs %}

{% docs int_fintech_payin_failed_and_returned__created_at_return %}
Timestamp of when the return financial transaction was created
{% enddocs %}