# include: "/looker/views/dbt_treasury/base/rpt_treasury_liquidity.view.lkml"

# view: +rpt_treasury_liquidity {

# ##################
# #---VIEW ADMIN---#
# ##################

# ## Owner: Henrique Akio
# ## Created date: 2023-11-21
# ## Updated date: 2023-11-21

# ##################
# #---PARAMETERS---#
# ##################

#   parameter: deposit_values {
#     type: unquoted
#     default_value: "0.5"
#     allowed_value: {
#       label: "10%"
#       value: "0.1"
#     }
#     allowed_value: {
#       label: "20%"
#       value: "0.2"
#     }
#     allowed_value: {
#       label: "30%"
#       value: "0.3"
#     }
#     allowed_value: {
#       label: "40%"
#       value: "0.4"
#     }
#     allowed_value: {
#       label: "50%"
#       value: "0.5"
#     }
#     allowed_value: {
#       label: "60%"
#       value: "0.6"
#     }
#     allowed_value: {
#       label: "70%"
#       value: "0.7"
#     }
#     allowed_value: {
#       label: "80%"
#       value: "0.8"
#     }
#     allowed_value: {
#       label: "90%"
#       value: "0.9"
#     }
#     allowed_value: {
#       label: "100%"
#       value: "1"
#     }
#   }

#   parameter: ic_debt_values {
#     type: unquoted
#     default_value: "0.8"
#     allowed_value: {
#       label: "10%"
#       value: "0.1"
#     }
#     allowed_value: {
#       label: "20%"
#       value: "0.2"
#     }
#     allowed_value: {
#       label: "30%"
#       value: "0.3"
#     }
#     allowed_value: {
#       label: "40%"
#       value: "0.4"
#     }
#     allowed_value: {
#       label: "50%"
#       value: "0.5"
#     }
#     allowed_value: {
#       label: "60%"
#       value: "0.6"
#     }
#     allowed_value: {
#       label: "70%"
#       value: "0.7"
#     }
#     allowed_value: {
#       label: "80%"
#       value: "0.8"
#     }
#     allowed_value: {
#       label: "90%"
#       value: "0.9"
#     }
#     allowed_value: {
#       label: "100%"
#       value: "1"
#     }
#   }

#   parameter: investment_values {
#     type: unquoted
#     default_value: "0"
#     allowed_value: {
#       label: "0%"
#       value: "0"
#     }

#     allowed_value: {
#       label: "10%"
#       value: "0.1"
#     }

#     allowed_value: {
#       label: "20%"
#       value: "0.2"
#     }
#     allowed_value: {
#       label: "30%"
#       value: "0.3"
#     }
#     allowed_value: {
#       label: "40%"
#       value: "0.4"
#     }
#     allowed_value: {
#       label: "50%"
#       value: "0.5"
#     }
#     allowed_value: {
#       label: "60%"
#       value: "0.6"
#     }
#     allowed_value: {
#       label: "70%"
#       value: "0.7"
#     }
#     allowed_value: {
#       label: "80%"
#       value: "0.8"
#     }
#     allowed_value: {
#       label: "90%"
#       value: "0.9"
#     }
#     allowed_value: {
#       label: "100%"
#       value: "1"
#     }
#   }
# ############
# #---SETS---#
# ############

# #{

# #}

# ##################
# #---DIMENSIONS---#
# ##################

#   dimension: deposit_multiplier {
#     label_from_parameter: deposit_values
#     sql:
#     {% if deposit_values._parameter_value == "0.1" %} 0.1
#     {% elsif deposit_values._parameter_value == "0.2" %} 0.2
#     {% elsif deposit_values._parameter_value == "0.3" %} 0.3
#     {% elsif deposit_values._parameter_value == "0.4" %} 0.4
#     {% elsif deposit_values._parameter_value == "0.5" %} 0.5
#     {% elsif deposit_values._parameter_value == "0.6" %} 0.6
#     {% elsif deposit_values._parameter_value == "0.7" %} 0.7
#     {% elsif deposit_values._parameter_value == "0.8" %} 0.8
#     {% elsif deposit_values._parameter_value == "0.9" %} 0.9
#     {% elsif deposit_values._parameter_value == "1" %} 1
#     {% else %} 0
#     {% endif %}
#     ;;
#   }

#   dimension: investment_multiplier {
#     label_from_parameter: investment_values
#     sql:
#     {% if investment_values._parameter_value == "0" %} 0
#     {% elsif investment_values._parameter_value == "0.1" %} 0.1
#     {% elsif investment_values._parameter_value == "0.2" %} 0.2
#     {% elsif investment_values._parameter_value == "0.3" %} 0.3
#     {% elsif investment_values._parameter_value == "0.4" %} 0.4
#     {% elsif investment_values._parameter_value == "0.5" %} 0.5
#     {% elsif investment_values._parameter_value == "0.6" %} 0.6
#     {% elsif investment_values._parameter_value == "0.7" %} 0.7
#     {% elsif investment_values._parameter_value == "0.8" %} 0.8
#     {% elsif investment_values._parameter_value == "0.9" %} 0.9
#     {% elsif investment_values._parameter_value == "1" %} 1
#     {% else %} 0
#     {% endif %}
#     ;;
#   }

#   dimension: ic_holdings_multiplier {
#     label_from_parameter: ic_debt_values
#     sql:
#     {% if ic_debt_values._parameter_value == "0.1" %} 0.1
#     {% elsif ic_debt_values._parameter_value == "0.2" %} 0.2
#     {% elsif ic_debt_values._parameter_value == "0.3" %} 0.3
#     {% elsif ic_debt_values._parameter_value == "0.4" %} 0.4
#     {% elsif ic_debt_values._parameter_value == "0.5" %} 0.5
#     {% elsif ic_debt_values._parameter_value == "0.6" %} 0.6
#     {% elsif ic_debt_values._parameter_value == "0.7" %} 0.7
#     {% elsif ic_debt_values._parameter_value == "0.8" %} 0.8
#     {% elsif ic_debt_values._parameter_value == "0.9" %} 0.9
#     {% elsif ic_debt_values._parameter_value == "1" %} 1
#     {% else %} 0
#     {% endif %}
#     ;;
#   }
# #########################
# #---CUSTOM DIMENSIONS---#
# #########################

# #{

# #}

# #################
# #--- MEASURES ---#
# #################

# #{
#     measure: cash_remaining {
#       type:  sum
#       label: "Cash Remaining"
#       value_format_name: currency_value_format
#       description: "Liquid Cash minus AP, IC debt, deposits and expected payouts"
#       sql: ((${notional_pool_accounts} + ${short_term_investments} + ((${medium_long_term_investments})* ${investment_multiplier}) + ${psp_accounts}) + ${pending_invoice_payments_usd}) -
#         (${tms_ap_usd_amount_out} + ((${deposit_usd_running_bal})*${deposit_multiplier}) + ((${ic_debt})*${ic_holdings_multiplier}) + ${expected_eor_payouts_usd} + ${expected_gp_payouts_usd});;
#     }

#     measure: sum_total_cash {
#       label: "Total Cash USD"
#       type: sum
#       value_format_name: currency_value_format
#       sql: ${TABLE}.total_cash ;;
#       description: "sum of USD balances from fact_last_treasury_balance_per_day"
#     }

#     measure: sum_total_accounts {
#       label: "Total Accounts USD"
#       type: sum
#       value_format_name: currency_value_format
#       sql: ${notional_pool_accounts} + ${short_term_investments} + ${medium_long_term_investments} + ${psp_accounts} + ${local_bank_accounts} ;;
#       description: "sum of USD balances from notional pool, psp, local banks, ST investments + mlt investments"
#     }

#     measure: sum_exotic_currency_accounts {
#       label: "Exotic Currency Accounts USD"
#       type: sum
#       value_format_name: decimal_0
#       sql: ${TABLE}.exotic_currency_accounts ;;
#       description: "Sum usd balance amounts for specified exotic currencies
#       'AMD','ALL','BAM','INR','IDR','PHP','IDR','TWD','KRW','RWF','UYU','BOB','ARS'"
#     }

#     measure: sum_notional_pool_accounts {
#       label: "Notional Pool Accounts USD"
#       type: sum
#       value_format_name: currency_value_format
#       sql: ${TABLE}.notional_pool_accounts ;;
#       description: "pooling accounts minus wise. Financial accounts;
#       8455,8456,5541,5546,5543,4969,5544,5542,5545,4970,5547,4019,
#       4020,4016,4018,4015,4014,4021,4012,4013,4022,4011,4024,4017,4023,4025"
#     }

#     measure: sum_short_term_investments {
#       label: "Short Term Investment Accounts USD"
#       type: sum
#       value_format_name: currency_value_format
#       sql: ${TABLE}.short_term_investments ;;
#       description: "BMO - USD - Deel Inc. - Investments - 7659, Citibank - USD - Deel Inc. - Investments - 6725, IDB - USD - Deel Inc. - Investments - 3780"
#     }

#     measure: sum_medium_long_term_investments {
#       label: "Medium-Long Term Investment Accounts USD"
#       type: sum
#       value_format_name: currency_value_format
#       sql: ${TABLE}.medium_long_term_investments ;;
#       description: "all account_type = investment from treasury accounts EXCEPT the following accounts; 7659, 6725, 3780"
#     }

#     measure: sum_local_bank_accounts {
#       label: "Local Bank Accounts USD"
#       type: sum
#       value_format_name: currency_value_format
#       sql: ${TABLE}.local_bank_accounts ;;
#       description: "treasury accounts where account_type = local bank"
#     }

#     measure: sum_psp_accounts {
#       label: "PSP Accounts USD"
#       type: sum
#       value_format_name: currency_value_format
#       sql: ${TABLE}.psp_accounts ;;
#       description: "treasury accounts where account_type = psp"
#     }

#     measure: sum_pending_invoice_payments_usd {
#       label: "Pending Invoice Payments USD"
#       type: sum
#       value_format_name: currency_value_format
#       sql: ${TABLE}.pending_invoice_payments_usd ;;
#       description: "Credit control data for payments 30 days or less overdue - pending invoice payments"
#     }

#     measure: sum_expected_eor_payouts_usd {
#       label: "EOR Expected Payouts USD"
#       type: sum
#       value_format_name: currency_value_format
#       sql: ${TABLE}.expected_eor_payouts_usd ;;
#       description: "Using eor payout packages which are due to be paid or are in progess"
#     }

#     measure: sum_eor_usd_amount_out {
#       label: "EOR Amount Out USD"
#       type: sum
#       value_format_name: currency_value_format
#       sql: ${TABLE}.eor_usd_amount_out ;;
#       description: "EOR amount in USD out according to TMS tags"
#     }

#     measure: sum_contractor_usd_amount_out {
#       label: "Contractor Amount Out USD"
#       type: sum
#       value_format_name: currency_value_format
#       sql: ${TABLE}.contractor_usd_amount_out ;;
#       description: "IC usd amount out according to TMS tags"
#     }

#     measure: sum_expected_gp_payouts_usd {
#       label: "GP Expected Payouts USD"
#       type: sum
#       value_format_name: currency_value_format
#       sql: ${TABLE}.expected_gp_payouts_usd ;;
#       description: "Using gp payout packages which are due to be paid or are in progess"
#     }

#     measure: sum_gp_usd_amount_out {
#       label: "GP Amount Out USD"
#       type: sum
#       value_format_name: currency_value_format
#       sql: ${TABLE}.gp_usd_amount_out ;;
#       description: "GP amount USD out according to TMS tags"
#     }

#     measure: sum_tms_taxes_and_exp_usd_amount_out {
#       label: "Taxes and Expenses Amount Out USD"
#       type: sum
#       value_format_name: currency_value_format
#       sql: ${TABLE}.tms_taxes_and_exp_usd_amount_out ;;
#       description: "TMS aggregated monthly total for taxes_and_exp_usd_amount_out"
#     }

#     measure: sum_tms_ap_usd_amount_out {
#       label: "AP Amount Out USD"
#       type: sum
#       value_format_name: currency_value_format
#       sql: ${TABLE}.tms_ap_usd_amount_out ;;
#       description: "tms aggregated monthly total for tms_ap_usd_amount_out"
#     }

#     measure: sum_deposit_in {
#       label: "Deposit In USD"
#       type: sum
#       value_format_name: currency_value_format
#       sql: ${TABLE}.deposit_in ;;
#       description: "using deposit liabilities model, transaction_type = deposit meaning amount in"
#     }

#     measure: sum_deposit_out {
#       label: "Deposit Out USD"
#       type: sum
#       value_format_name: currency_value_format
#       sql: ${TABLE}.deposit_out ;;
#       description: "using deposit liabilities model, transaction_type = refund meaning amount out as the amount it returned"
#     }

#     measure: sum_deposit_usd_running_bal {
#       label: "Deposit Balance USD"
#       type: sum
#       value_format_name: currency_value_format
#       sql: ${TABLE}.deposit_usd_running_bal ;;
#       description: "using deposit liabilities model, looking at the running balance of deposits in USD we hold currently"
#     }

#     measure: sum_ic_debt {
#       label: "IC Debt USD"
#       type: sum
#       value_format_name: currency_value_format
#       sql: ${TABLE}.ic_debt ;;
#       description: "taken from contractor balances daily, taking the last balances of each month"
#     }

# #}

# #########################################
# #---DUMMY MEASURES - FOR DRILL DOWN SETS---#
# #########################################

# #{

# #}
#   }
