# int_client_withdrawals_refund

{% docs int_client_withdrawals_refund__unique_key %}
withdrawal_id, financial_transaction_id
{% enddocs %}

{% docs int_client_withdrawals_refund__withdrawal_id %}
Identifier of the withdrawal
{% enddocs %}

{% docs int_client_withdrawals_refund__transaction_id %}
Identifier of the withdrawal transaction
{% enddocs %}

{% docs int_client_withdrawals_refund__reconciliation_id %}
Identifier of the withdrawal treasury reconciliation
{% enddocs %}

{% docs int_client_withdrawals_refund__financial_transaction_id %}
Identifier of the withdrawal treasury transaction
{% enddocs %}

{% docs int_client_withdrawals_refund__initial_withdrawal_currency %}
Currency in which the withdrawal was requested
{% enddocs %}

{% docs int_client_withdrawals_refund__final_withdrawal_currency %}
Currency in which the withdrawal was settled in tms
{% enddocs %}

{% docs int_client_withdrawals_refund__cashout_currency %}
Currency of the cash-out transaction in TMS
{% enddocs %}

{% docs int_client_withdrawals_refund__provider %}
Payment provider used for the withdrawal
{% enddocs %}

{% docs int_client_withdrawals_refund__initial_withdrawal_amount %}
Amount of the withdrawal refund in LC
{% enddocs %}

{% docs int_client_withdrawals_refund__initial_withdrawal_amount_usd %}
Initial withdrawal refund amount converted to USD
{% enddocs %}

{% docs int_client_withdrawals_refund__final_withdrawal_amount_usd %}
Final settled withdrawal refund amount in USD
{% enddocs %}

{% docs int_client_withdrawals_refund__settlement_amount %}
Settlement amount of the withdrawal in LC
{% enddocs %}

{% docs int_client_withdrawals_refund__tms_fee_usd %}
Fees charged in TMS in USD
{% enddocs %}

{% docs int_client_withdrawals_refund__extra_cost_usd %}
Additional cost components for the withdrawal refund in USD
{% enddocs %}

{% docs int_client_withdrawals_refund__fx_payout_spread_revenue %}
Revenue from FX payout spread in LC
{% enddocs %}

{% docs int_client_withdrawals_refund__fx_payout_spread_revenue_usd %}
Revenue from FX payout spread in USD
{% enddocs %}

{% docs int_client_withdrawals_refund__payout_exchange_fixed_revenue %}
Revenue from fixed payout exchange fees in LC
{% enddocs %}

{% docs int_client_withdrawals_refund__payout_exchange_fixed_revenue_usd %}
Revenue from fixed payout exchange fees in USD
{% enddocs %}

{% docs int_client_withdrawals_refund__payout_exchange_variable_revenue %}
Revenue from variable payout exchange fees in LC
{% enddocs %}

{% docs int_client_withdrawals_refund__payout_exchange_variable_revenue_usd %}
Revenue from variable payout exchange fees in USD
{% enddocs %}

{% docs int_client_withdrawals_refund__provider_fixed_revenue %}
Fixed revenue charged by the provider in LC
{% enddocs %}

{% docs int_client_withdrawals_refund__provider_fixed_revenue_usd %}
Fixed revenue charged by the provider in USD
{% enddocs %}

{% docs int_client_withdrawals_refund__revenue_lc %}
Total revenue in local currency
{% enddocs %}

{% docs int_client_withdrawals_refund__revenue_usd %}
Total revenue in USD
{% enddocs %}

{% docs int_client_withdrawals_refund__is_tms_paired %}
Indicates whether the withdrawal is paired with a treasury transaction
{% enddocs %}

{% docs int_client_withdrawals_refund__is_client_balance_paired %}
Indicates whether the withdrawal is paired with a client balance transaction
{% enddocs %}

{% docs int_client_withdrawals_refund__amount_diff %}
Difference between the treasury system amount and the settlement amount
{% enddocs %}

{% docs int_client_withdrawals_refund__unique_withdrawal_filter %}
Row number to identify the latest record for each withdrawal
Usually duplicate happen due to error in the reconciliation
{% enddocs %}

{% docs int_client_withdrawals_refund__payment_created_at %}
Timestamp when the payment record was created
{% enddocs %}

{% docs int_client_withdrawals_refund__withdrawal_created_at %}
Timestamp when the withdrawal record was created
{% enddocs %}

{% docs int_client_withdrawals_refund__withdrawal_paid_at %}
Timestamp when the withdrawal was paid
{% enddocs %}

{% docs int_client_withdrawals_refund__tms_transaction_date %}
Timestamp of the treasury transaction
{% enddocs %}

{% docs int_client_withdrawals_refund__fivetran_synced %}
Flag indicating whether the record has been synced by Fivetran
{% enddocs %}