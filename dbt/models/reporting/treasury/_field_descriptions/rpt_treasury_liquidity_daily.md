# rpt_treasury_liquidity_daily

{% docs rpt_treasury_liquidity_daily__contractor_usd_amount_out %}
IC usd amount out according to TMS tags
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__date %}
Date dimension
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__deposit_in %}
using deposit liabilities model, transaction_type = deposit meaning amount in
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__deposit_out %}
using deposit liabilities model, transaction_type = refund meaning amount out as the amount it returned
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__deposit_usd_running_bal %}
using deposit liabilities model, looking at the running balance of deposits in USD we hold currently
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__eor_expected_payouts_usd %}
EOR expected daily payout
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__eor_monthly_expected_payouts_usd %}
EOR expected payout amount at the EOM
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__eor_usd_amount_out %}
EOR amount in USD out according to TMS tags
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__exotic_currency_accounts %}
Sum usd balance amounts for specified exotic currencies
'AMD','ALL','BAM','INR','IDR','PHP','IDR','TWD','KRW','RWF','UYU','BOB','ARS'
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__gp_expected_payouts_usd %}
Using gp payout packages which are due to be paid or are in progess on a daily level
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__gp_monthly_expected_payouts_usd %}
Using gp payout packages which are due to be paid or are in progess on a monthly level
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__gp_usd_amount_out %}
GP amount USD out according to TMS tags
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__ic_balance_usd %}
taken from contractor balances daily, taking the balance of each day
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__is_month_last_day_or_now %}
Boolean indicating if a given day is last day of month or now.
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__local_bank_accounts %}
treasury accounts where account_type = local bank and account_use not Corporate Account
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__medium_long_term_investments %}
all account_type = investment from treasury accounts EXCEPT the following accounts; 
BMO - USD - Deel Inc. - Investments - 7659
Citibank - USD - Deel Inc. - Investments - 6725
IDB - USD - Deel Inc. - Investments - 3780
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__notional_pool_accounts %}
All cash pooling accounts.
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__pending_invoice_payments_usd %}
pending invoices from credit control data, where payment is overdue by 30 days or less (specified by treasury)
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__psp_accounts %}
treasury accounts where account_type = psp
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__short_term_investments %}
BMO - USD - Deel Inc. - Investments - 7659
Citibank - USD - Deel Inc. - Investments - 6725
IDB - USD - Deel Inc. - Investments - 3780
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__tms_ap_usd_amount_out %}
aggregated monthly total for tms_ap_usd_amount_out daily granularity
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__tms_ap_usd_monthly_amount_out %}
aggregated monthly total for tms_ap_usd_amount_out monthly granularity
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__tms_taxes_and_exp_usd_amount_out %}
aggregated monthly total for taxes_and_exp_usd_amount_out
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__total_cash %}
sum of USD balances from fact_last_treasury_balance_per_day
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__global_bank_payin_accounts %}
sum of USD balance for account_type: Global Bank and account_use: PayIn - Deel Inc
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__global_bank_payout_accounts %}
sum of USD balance for account_type: Global Bank and account_use: Payout
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__fbo_accounts %}
sum of USD balance for account_type: PSP and account_use: FBO
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__corporate_accounts %}
sum of USD balance for account_type: Local Bank and account_use: Corporate Accounts
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__bal_diff_psp_accounts %}
Difference between balance and transaction from fact_treasury_account_balance_diffs. Similar accounts as psp_accounts.
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__bal_diff_fbo_accounts %}
Difference between balance and transaction from fact_treasury_account_balance_diffs. Similar accounts as fbo_accounts.
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__bal_diff_total_cash_base %}
Difference between balance and transaction from fact_treasury_account_balance_diffs. Similar accounts as total_cash_base.
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__bal_diff_total_cash %}
Difference between balance and transaction from fact_treasury_account_balance_diffs. Similar accounts as total_cash.
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__bal_diff_notional_pool_accounts %}
Difference between balance and transaction from fact_treasury_account_balance_diffs. Similar accounts as notional_pool_accounts.
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__bal_diff_short_term_investments %}
Difference between balance and transaction from fact_treasury_account_balance_diffs. Similar accounts as short_term_investments.
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__bal_diff_medium_long_term_investments %}
Difference between balance and transaction from fact_treasury_account_balance_diffs. Similar accounts as medium_long_term_investments.
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__bal_diff_global_bank_payin_accounts %}
Difference between balance and transaction from fact_treasury_account_balance_diffs. Similar accounts as global_bank_payin_accounts.
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__bal_diff_global_bank_payout_accounts %}
Difference between balance and transaction from fact_treasury_account_balance_diffs. Similar accounts as global_bank_payout_accounts.
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__bal_diff_local_bank_accounts %}
Difference between balance and transaction from fact_treasury_account_balance_diffs. Similar accounts as local_bank_accounts.
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__manual_adjustment_amount_usd %}
Amount of the manual adjustment coming from spreadsheet.
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__psp_accounts_eod_fx %}
treasury accounts where account_type = psp.
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__total_cash_eod_fx %}
sum of USD balances from fact_last_treasury_balance_per_day
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__notional_pool_accounts_eod_fx %}
All cash pooling accounts.
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__short_term_investments_eod_fx %}
BMO - USD - Deel Inc. - Investments - 7659
Citibank - USD - Deel Inc. - Investments - 6725
IDB - USD - Deel Inc. - Investments - 3780
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__medium_long_term_investments_eod_fx %}
all account_type = investment from treasury accounts EXCEPT the following accounts; 
BMO - USD - Deel Inc. - Investments - 7659
Citibank - USD - Deel Inc. - Investments - 6725
IDB - USD - Deel Inc. - Investments - 3780
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__global_bank_payin_accounts_eod_fx %}
sum of USD balance for account_type: Global Bank and account_use: PayIn - Deel Inc
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__global_bank_payout_accounts_eod_fx %}
sum of USD balance for account_type: Global Bank and account_use: Payout
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__local_bank_accounts_eod_fx %}
treasury accounts where account_type = local bank and account_use not Corporate Account
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__fbo_accounts_eod_fx %}
treasury accounts where account_type = psp accounts and account_use is FBO
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__corporate_accounts_eod_fx %}
treasury accounts where account_type = local bank and account_use is Corporate Account 
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__is_assets %}
entities that are considered assets in order to evaluate remaining cash where entity_name are following:
NOTIONAL_POOL_ACCOUNTS
PSP_ACCOUNTS
SHORT_TERM_INVESTMENTS
GLOBAL_BANK_PAYOUT_ACCOUNTS
GLOBAL_BANK_PAYIN_ACCOUNTS
LOCAL_BANK_ACCOUNTS
MANUAL_ADJUSTMENT_AMOUNT_USD
CORPORATE_ACCOUNTS
FBO_ACCOUNTS
PENDING_INVOICE_PAYMENTS_USD
MEDIUM_LONG_TERM_INVESTMENTS
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__is_liabilities %}
entities that are considered liabilities in order to evaluate remaining cash where entity_name are following:
EOR_EXPECTED_PAYOUTS_USD
GP_EXPECTED_PAYOUTS_USD
LIABILITIES_EXPECTED_PAYOUTS_USD
IC_BALANCE_USD
DEPOSIT_USD_RUNNING_BAL
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__is_liquidity_equation %}
true if assets or liabilities in order to evaluate remaining cash
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__liabilities_monthly_expected_payouts_usd %}
Expected liabilities for the current month
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__bal_diff_corporate_accounts %}
Difference between balance and transaction for corporate accounts
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__exotic_currency_accounts_eod_fx %}
Amount of exotic currencies holded using eod fx
{% enddocs %}

{% docs rpt_treasury_liquidity_daily__liabilities_expected_payouts_usd %}
Expected payous from liabilities
{% enddocs %}
