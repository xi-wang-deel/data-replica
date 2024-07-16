# rpt_treasury_liquidity

{% docs rpt_treasury_liquidity__contractor_usd_amount_out %}
IC usd amount out according to TMS tags
{% enddocs %}

{% docs rpt_treasury_liquidity__deposit_in %}
using deposit liabilities model, transaction_type = deposit meaning amount in 
{% enddocs %}

{% docs rpt_treasury_liquidity__deposit_out %}
using deposit liabilities model, transaction_type = refund meaning amount out as the amount it returned
{% enddocs %}

{% docs rpt_treasury_liquidity__deposit_usd_running_bal %}
using deposit liabilities model, looking at the running balance of deposits in USD we hold currently
{% enddocs %}

{% docs rpt_treasury_liquidity__eor_usd_amount_out %}
EOR amount in USD out according to TMS tags
{% enddocs %}

{% docs rpt_treasury_liquidity__exotic_currency_accounts %}
Sum usd balance amounts for specified exotic currencies
'AMD','ALL','BAM','INR','IDR','PHP','IDR','TWD','KRW','RWF','UYU','BOB','ARS'
{% enddocs %}

{% docs rpt_treasury_liquidity__expected_eor_payouts_usd %}
Using eor payout packages which are due to be paid or are in progess
{% enddocs %}

{% docs rpt_treasury_liquidity__expected_gp_payouts_usd %}
Using gp payout packages which are due to be paid or are in progess
{% enddocs %}

{% docs rpt_treasury_liquidity__gp_usd_amount_out %}
GP amount USD out according to TMS tags
{% enddocs %}

{% docs rpt_treasury_liquidity__ic_debt %}
taken from contractor balances daily, taking the last balances of each month
{% enddocs %}

{% docs rpt_treasury_liquidity__local_bank_accounts %}
treasury accounts where account_type = local bank
{% enddocs %}

{% docs rpt_treasury_liquidity__short_term_investments %}
BMO - USD - Deel Inc. - Investments - 7659
Citibank - USD - Deel Inc. - Investments - 6725
IDB - USD - Deel Inc. - Investments - 3780
{% enddocs %}

{% docs rpt_treasury_liquidity__month %}
Month
{% enddocs %}

{% docs rpt_treasury_liquidity__notional_pool_accounts %}
pooling accounts minus wise. Financial accounts;
8455,8456,5541,5546,5543,4969,5544,5542,5545,4970,5547,4019,
4020,4016,4018,4015,4014,4021,4012,4013,4022,4011,4024,4017,4023,4025
{% enddocs %}

{% docs rpt_treasury_liquidity__psp_accounts %}
treasury accounts where account_type = psp
{% enddocs %}

{% docs rpt_treasury_liquidity__medium_long_term_investments %}
all account_type = investment from treasury accounts EXCEPT the following accounts; 
BMO - USD - Deel Inc. - Investments - 7659
Citibank - USD - Deel Inc. - Investments - 6725
IDB - USD - Deel Inc. - Investments - 3780
{% enddocs %}

{% docs rpt_treasury_liquidity__tms_ap_usd_amount_out %}
aggregated monthly total for tms_ap_usd_amount_out
{% enddocs %}

{% docs rpt_treasury_liquidity__tms_taxes_and_exp_usd_amount_out %}
aggregated monthly total for taxes_and_exp_usd_amount_out
{% enddocs %}

{% docs rpt_treasury_liquidity__total_cash %}
sum of USD balances from fact_last_treasury_balance_per_day
{% enddocs %}

{% docs rpt_treasury_liquidity__pending_invoice_payments_usd %}
pending invoices from credit control data, where payment is overdue by 30 days or less (specified by treasury)
{% enddocs %}
