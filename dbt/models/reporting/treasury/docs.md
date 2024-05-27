## rpt_treasury_financial_accounts

{% docs rpt_treasury_financial_accounts__financial_account_id %}
"financial account id unique to an entity"
{% enddocs %}

{% docs rpt_treasury_financial_accounts__account_status %}
current account status; active, close, inactive
{% enddocs %}

{% docs rpt_treasury_financial_accounts__balance_diff_2021 %}
Sum of balance_diff in 2021.
{% enddocs %}

{% docs rpt_treasury_financial_accounts__balance_diff_2022 %}
Sum of balance_diff in 2022
{% enddocs %}

{% docs rpt_treasury_financial_accounts__balance_diff_2023 %}
Sum of balance_diff in 2023
{% enddocs %}

{% docs rpt_treasury_financial_accounts__balance_diff_2024 %}
Sum of balance_diff in 2024
{% enddocs %}

{% docs rpt_treasury_financial_accounts__balance_diff_op_202401 %}
Sum of balance_diff between account opening date and balance_at < '2024-01-01'
{% enddocs %}

{% docs rpt_treasury_financial_accounts__balance_diff_total %}
Sum of balance_diff from fact_treasury_account_balance_diffs. The balance_diff is calculated as 'balance[D0] - balance[D+1] - net amount (Sum of transactions)'.
{% enddocs %}

{% docs rpt_treasury_financial_accounts__count_not_null_opening_balance_local_currency %}
Count of balances that are not null. This is used to compare with how many balances that the account should have (DATE_DIFF_CURRENT_OPENING_DATE).
{% enddocs %}

{% docs rpt_treasury_financial_accounts__count_of_missing_balances %}
The difference between date_diff_current_opening_date and count_not_null_opening_balance_local_currency.
{% enddocs %}

{% docs rpt_treasury_financial_accounts__count_transactions %}
Total transactions from TMS.
{% enddocs %}

{% docs rpt_treasury_financial_accounts__currency_code %}
"Unique identifier for the currecy of the account"
{% enddocs %}

{% docs rpt_treasury_financial_accounts__display_name %}
"Shows the LE display name"
{% enddocs %}

{% docs rpt_treasury_financial_accounts__min_unlocked_month %}
The first month the account is unlocked (is_locked = false). Locked accounts are those with reliable amounts.
{% enddocs %}

{% docs rpt_treasury_financial_accounts__name %}
"Account internal name"
{% enddocs %}

{% docs rpt_treasury_financial_accounts__percentage_locked_months %}
Percentage of months the account was locked
{% enddocs %}

{% docs rpt_treasury_financial_accounts__provider %}
financial provider
{% enddocs %}

{% docs rpt_treasury_financial_accounts__quality_issues %}
List of issues that are turning the boolean quality_control false.
{% enddocs %}

{% docs rpt_treasury_financial_accounts__first_balance_type %}
Indicates if the first balance is zero. It will be N/A if balance is before 2021-01-01  
{% enddocs %}

{% docs rpt_treasury_financial_accounts__last_balance_type %}
Indicates if last balance is zero. It will be N/A if account is not closed 
{% enddocs %}

{% docs rpt_treasury_financial_accounts__quality_control_flag %}
Boolean that indicates if the metrics (balances, transactions, balance diff) are reliable. This is the source of truth that finance uses to review accounts.
{% enddocs %}

{% docs rpt_treasury_financial_accounts__treasury_transactions_after_closing %}
Count of TMS transactions after the account closing date. It should be 0.
{% enddocs %}

{% docs rpt_treasury_financial_accounts__balances_after_closing_date %}
Count of balances after the account closing date. It should be 0.
{% enddocs %}

{% docs rpt_treasury_financial_accounts__closing_date %}
from financial_account
{% enddocs %}

{% docs rpt_treasury_financial_accounts__date_diff_current_opening_date %}
Count of days that the account is/was open. This is used to compare with the number of not null opening balances (COUNT_NOT_NULL_OPENING_BALANCE_LOCAL_CURRENCY).
{% enddocs %}

{% docs rpt_treasury_financial_accounts__opening_date %}
from financial_account
{% enddocs %}

{% docs rpt_treasury_financial_accounts__first_missing_balance_at %}
First date where the financial account closing_balance is null
{% enddocs %}

{% docs rpt_treasury_financial_accounts__start_balance_diff_at %}
First balance date where the balance_diff is higher than 1. For financial accounts created before 2023 it counts 20 balance_diff (More flexible) and after 2023 it counts 7 balances_diff.  
{% enddocs %}

{% docs rpt_treasury_financial_accounts__total_balances_before_opening_date %}
Count of balances before the opening date. It should be 0.
{% enddocs %}

{% docs rpt_treasury_financial_accounts__treasury_transactions_before_opening_date %}
Count of TMS transactions before the opening date. It should be 0.
{% enddocs %}

## rpt_financial_account_missing_balances_backlog
{% docs rpt_financial_account_missing_balances_backlog__missing_balance_backlog_id %}
PK
{% enddocs %}

{% docs rpt_financial_account_missing_balances_backlog__is_eom %}
boolean, is ref_date end-of-month
{% enddocs %}

{% docs rpt_financial_account_missing_balances_backlog__ref_date %}
Reference date for how many missing balances existed in the date. 
{% enddocs %}

## rpt_false_positive_reconciliations

{% docs rpt_false_positive_reconciliations__false_positive_reconciliation_id %}
PK
{% enddocs %}

{% docs rpt_false_positive_reconciliations__id %}
financial_transaction_id or buyer_tms_transaction_id, identifiable by id_type
{% enddocs %}

{% docs rpt_false_positive_reconciliations__id_type %}
financial_transaction_id or buyer_tms_transaction_id tag for id field
{% enddocs %}

{% docs rpt_false_positive_reconciliations__false_positive_type %}
Tag classifying what is the false positive type 
{% enddocs %}

{% docs rpt_false_positive_reconciliations__usd_amount %}
TMS usd_amount or buyer_tms_transaction_id (intercompany)
{% enddocs %}

{% docs rpt_false_positive_reconciliations__created_at %}
TMS created_at or buyer_created_at (Intercompany)
{% enddocs %}
 
# rpt_cash_burn

{% docs rpt_cash_burn__contractor_usd_amount_in %}
""IC amount in USD in""
{% enddocs %}

{% docs rpt_cash_burn__contractor_usd_amount_out %}
"IC usd amount out"
{% enddocs %}

{% docs rpt_cash_burn__deposit_usd_amount_in %}
""Deposit amount in USD in""
{% enddocs %}

{% docs rpt_cash_burn__eor_usd_amount_in %}
""EOR amount in USD in""
{% enddocs %}

{% docs rpt_cash_burn__eor_usd_amount_out %}
""EOR amount in USD out ""
{% enddocs %}

{% docs rpt_cash_burn__gp_usd_amount_in %}
""GP amount USD in""
{% enddocs %}

{% docs rpt_cash_burn__gp_usd_amount_out %}
""GP amount USD out""
{% enddocs %}

{% docs rpt_cash_burn__mobility_usd_amount_in %}
""Mobility usd amount in""
{% enddocs %}

{% docs rpt_cash_burn__mobility_usd_amount_out %}
""Mobility usd amount out""
{% enddocs %}

{% docs rpt_cash_burn__month %}
"monthly date"
{% enddocs %}

{% docs rpt_cash_burn__others_usd_amount_in %}
""other category USD in""
{% enddocs %}

{% docs rpt_cash_burn__others_usd_amount_out %}
""other category USD out""
{% enddocs %}

{% docs rpt_cash_burn__tms_ap_usd_amount_in %}
"aggregated monthly total for tms_ap_usd_amount_in"
{% enddocs %}

{% docs rpt_cash_burn__tms_ap_usd_amount_out %}
"aggregated monthly total for tms_ap_usd_amount_out"
{% enddocs %}

{% docs rpt_cash_burn__tms_bank_fee_usd_amount_out %}
"aggregated monthly total for tms_bank_fee_usd_amount_out"
{% enddocs %}

{% docs rpt_cash_burn__tms_cash_pooling_and_wise_usd_amount_in %}
"aggregated monthly total for tms_cash_pooling_and_wise_usd_amount_in"
{% enddocs %}

{% docs rpt_cash_burn__tms_cash_pooling_usd_amount_out %}
"aggregated monthly total for tms_cash_pooling_usd_amount_out"
{% enddocs %}

{% docs rpt_cash_burn__tms_cashout_usd %}
""tms total cashout usd""
{% enddocs %}

{% docs rpt_cash_burn__tms_eor_gp_ap_others_amount_in %}
"aggregated monthly total for eor_gp_ap_others_amount_in"
{% enddocs %}

{% docs rpt_cash_burn__tms_eor_gp_ap_others_usd_amount_out %}
"aggregated monthly total for eor_gp_ap_others_usd_amount_out"
{% enddocs %}

{% docs rpt_cash_burn__tms_intercompany_interaccount_usd_amount_in %}
"aggregated monthly total for intercompany_interaccount_usd_amount_in"
{% enddocs %}

{% docs rpt_cash_burn__tms_intercompany_usd_amount_out %}
"aggregated monthly total for intercompany_usd_amount_out"
{% enddocs %}

{% docs rpt_cash_burn__tms_investments_usd_amount_in %}
"aggregated monthly total for investments_usd_amount_in"
{% enddocs %}

{% docs rpt_cash_burn__tms_investments_usd_amount_out %}
"aggregated monthly total for investments_usd_amount_out"
{% enddocs %}

{% docs rpt_cash_burn__tms_not_reconciled_usd_amount_in %}
"aggregated monthly total for not_reconciled_usd_amount_in"
{% enddocs %}

{% docs rpt_cash_burn__tms_not_reconciled_usd_amount_out %}
"aggregated monthly total for not_reconciled_usd_amount_out"
{% enddocs %}

{% docs rpt_cash_burn__tms_null_deel_platform_type_usd_amount_in %}
"aggregated monthly total for"
{% enddocs %}

{% docs rpt_cash_burn__tms_null_deel_platform_type_usd_amount_out %}
"aggregated monthly total for null_deel_platform_type_usd_amount_in"
{% enddocs %}

{% docs rpt_cash_burn__tms_paygroup_usd_amount_in %}
"aggregated monthly total for paygroup_usd_amount_in"
{% enddocs %}

{% docs rpt_cash_burn__tms_paygroup_usd_amount_out %}
"aggregated monthly total for paygroup_usd_amount_out"
{% enddocs %}

{% docs rpt_cash_burn__tms_payroll_software_serv_usd_amount_in %}
"aggregated monthly total for payroll_software_serv_usd_amount_in"
{% enddocs %}

{% docs rpt_cash_burn__tms_payroll_software_serv_usd_amount_out %}
"aggregated monthly total for payroll_software_serv_usd_amount_out"
{% enddocs %}

{% docs rpt_cash_burn__tms_refund_usd_amount_in %}
"aggregated monthly total for refund_usd_amount_in"
{% enddocs %}

{% docs rpt_cash_burn__tms_refund_usd_amount_out %}
"aggregated monthly total for efund_usd_amount_out"
{% enddocs %}

{% docs rpt_cash_burn__tms_stock_option_usd_amount_in %}
"aggregated monthly total for stock_option_usd_amount_in"
{% enddocs %}

{% docs rpt_cash_burn__tms_taxes_and_exp_usd_amount_out %}
"aggregated monthly total for taxes_and_exp_usd_amount_out"
{% enddocs %}

{% docs rpt_cash_burn__total_cashin_usd_in %}
"aggregated monthly total for tms total cashin USD"
{% enddocs %}
