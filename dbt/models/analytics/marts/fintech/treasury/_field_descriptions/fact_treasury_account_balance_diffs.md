
## fact_treasury_account_balance_diffs

{% docs treasury_fact_treasury_account_balance_diffs__balance_at %}
date that treasury balances are recorded
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__closing_balance_local_currency %}
closing balance in local currency
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__opening_balance_local_currency %}
opening balance in local currency
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__opening_balance_usd %}
closing balance in USD
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__closing_balance_usd %}
opening balance in USD
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__closing_balance_usd_autofill %}
opening balance in USD, in case of missing balances, it autofill with the previous balance 
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__interest_credit_rate %}
 Annual interest used to calculate credits in notional pool accounts
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__interest_debit_rate %}
 Annual interest used to calculate debits in notional pool accounts
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__notional_pool_interest_usd %}
 Net daily notional pool interest earned 
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__close_open_diff %}
closing_balance_local_currency minus opening_balance_local_currency
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__is_eor_gp_account %}
Checks if financial_account product is EOR or GP
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__is_eor_gp_account_fundable %}
Checks if financial_account product is EOR or GP AND if financial account can be funded by TMS
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__is_eor_gp_account_funded %}
Checks if financial_account product is EOR or GP AND if financial account can be funded by TMS AND was funded by TMS in the month
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__incoming_amount %}
dollar amount of incoming transactions
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__outgoing_amount %}
dollar amount of outgoing transactions
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__total_incoming_transactions %}
aggregated count of transactions incoming
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__total_outgoing_transactions %}
aggregated count of transactions outgoing
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__total_transactions %}
on any given day, a financial_account_id may have many transactions. This is counting how many transactions the account had, and it is agg per direction (incoming or outgoing)
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__total_incoming_is_reconciled %}
aggregated count of incoming transactions that have been reconciled
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__total_outgoing_is_reconciled %}
aggregated count of outgoing transactions that have been reconciled
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__total_is_reconciled %}
aggregated count of both incoming and outgoing transactions that have been reconciled
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__net_transactions_lc %}
total amount transacted and can be incoming or outgoing. Amount in local currency (LC) or USD. This is incoming minus outgoing
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__balance_diff %}
open_close_diff minus the total amount transacted for the record
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__balance_diff_usd %}
Balance diff converted to usd
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__tms_transactions_sum %}
treasury management system transaction sum
{% enddocs %}

{% docs treasury_fact_treasury_account_balance_diffs__tms_balance_diff %}
treasury management system balance difference
{% enddocs %}
