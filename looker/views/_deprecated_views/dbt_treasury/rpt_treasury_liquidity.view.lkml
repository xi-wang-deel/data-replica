# view: rpt_treasury_liquidity {
#   sql_table_name:
#   -- if dev -- dev_analytics.rpt_treasury.rpt_treasury_liquidity
#   -- if prod -- analytics.rpt_treasury.rpt_treasury_liquidity
#   ;;

# ##################
# #---VIEW ADMIN---#
# ##################

# #{

# ## Owner:'AARON_HOCKEY' ;;
# ## Created date:06/21/24;;
# ## Updated date:06/21/24;;
# ## Description:'';;

# #}

# ##################
# #------SETS------#
# ##################

# #{

#   set: detail {
#     fields: [
#     ]
#   }

# #}

# ##################
# #---DIMENSIONS---#
# ##################

# #{

#   dimension: total_cash {
#     label: "Total Cash USD"
#     type: number
#     value_format_name: usd
#     sql: ${TABLE}.total_cash ;;
#     description: "sum of USD balances from fact_last_treasury_balance_per_day"
#   }

#   dimension: exotic_currency_accounts {
#     label: "Exotic Currency Accounts USD"
#     type: number
#     value_format_name: usd
#     sql: ${TABLE}.exotic_currency_accounts ;;
#     description: "Sum usd balance amounts for specified exotic currencies
#     'AMD','ALL','BAM','INR','IDR','PHP','IDR','TWD','KRW','RWF','BOB','ARS','COP','BRL','RUB','CNY','UAH'"
#   }

#   dimension: notional_pool_accounts {
#     label: "Notional Pool Accounts USD"
#     type: number
#     value_format_name: usd
#     sql: ${TABLE}.notional_pool_accounts ;;
#     description: "pooling accounts minus wise. Financial accounts;
#     8455,8456,5541,5546,5543,4969,5544,5542,5545,4970,5547,4019,
#     4020,4016,4018,4015,4014,4021,4012,4013,4022,4011,4024,4017,4023,4025"
#   }

#   dimension: short_term_investments {
#     label: "Short Term Investment Accounts USD"
#     type: number
#     value_format_name: usd
#     sql: ${TABLE}.short_term_investments ;;
#     description: "BMO - USD - Deel Inc. - Investments - 7659, Citibank - USD - Deel Inc. - Investments - 6725, IDB - USD - Deel Inc. - Investments - 3780"
#   }

#   dimension: medium_long_term_investments {
#     label: "Medium-Long Term Investment Accounts USD"
#     type: number
#     value_format_name: usd
#     sql: ${TABLE}.medium_long_term_investments ;;
#     description: "all investment accounts except 7659, 6725, 3780 accounts"
#   }

#   dimension: local_bank_accounts {
#     label: "Local Bank Accounts USD"
#     type: number
#     value_format_name: usd
#     sql: ${TABLE}.local_bank_accounts ;;
#     description: "treasury accounts where account_type = local bank"
#   }

#   dimension: psp_accounts {
#     label: "PSP Accounts USD"
#     type: number
#     value_format_name: usd
#     sql: ${TABLE}.psp_accounts ;;
#     description: "treasury accounts where account_type = psp"
#   }

#   dimension: expected_eor_payouts_usd {
#     label: "EOR Expected Payouts USD"
#     type: number
#     value_format_name: usd
#     sql: ${TABLE}.expected_eor_payouts_usd ;;
#     description: "Using eor payout packages which are due to be paid or are in progess"
#   }

#   dimension: eor_usd_amount_out {
#     label: "EOR Amount Out USD"
#     type: number
#     value_format_name: usd
#     sql: ${TABLE}.eor_usd_amount_out ;;
#     description: "EOR amount in USD out according to TMS tags"
#   }

#   dimension: contractor_usd_amount_out {
#     label: "Contractor Amount Out USD"
#     type: number
#     value_format_name: usd
#     sql: ${TABLE}.contractor_usd_amount_out ;;
#     description: "IC usd amount out according to TMS tags"
#   }

#   dimension: expected_gp_payouts_usd {
#     label: "GP Expected Payouts USD"
#     type: number
#     value_format_name: usd
#     sql: ${TABLE}.expected_gp_payouts_usd ;;
#     description: "Using gp payout packages which are due to be paid or are in progess"
#   }

#   dimension: gp_usd_amount_out {
#     label: "GP Amount Out USD"
#     type: number
#     value_format_name: usd
#     sql: ${TABLE}.gp_usd_amount_out ;;
#     description: "GP amount USD out according to TMS tags"
#   }

#   dimension: tms_taxes_and_exp_usd_amount_out {
#     label: "Taxes and Expenses Amount Out USD"
#     type: number
#     value_format_name: usd
#     sql: ${TABLE}.tms_taxes_and_exp_usd_amount_out ;;
#     description: "TMS aggregated monthly total for taxes_and_exp_usd_amount_out"
#   }

#   dimension: tms_ap_usd_amount_out {
#     label: "AP Amount Out USD"
#     type: number
#     value_format_name: usd
#     sql: ${TABLE}.tms_ap_usd_amount_out ;;
#     description: "tms aggregated monthly total for tms_ap_usd_amount_out"
#   }

#   dimension: deposit_in {
#     label: "Deposit In USD"
#     type: number
#     value_format_name: usd
#     sql: ${TABLE}.deposit_in ;;
#     description: "using deposit liabilities model, transaction_type = deposit meaning amount in"
#   }

#   dimension: deposit_out {
#     label: "Deposit Out USD"
#     type: number
#     value_format_name: usd
#     sql: ${TABLE}.deposit_out ;;
#     description: "using deposit liabilities model, transaction_type = refund meaning amount out as the amount it returned"
#   }

#   dimension: deposit_usd_running_bal {
#     label: "Deposit Balance USD"
#     type: number
#     value_format_name: usd
#     sql: ${TABLE}.deposit_usd_running_bal ;;
#     description: "using deposit liabilities model, looking at the running balance of deposits in USD we hold currently"
#   }

#   dimension: ic_debt {
#     label: "IC Debt USD"
#     type: number
#     value_format_name: usd
#     sql: ${TABLE}.ic_debt ;;
#     description: "taken from contractor balances daily, taking the last balances of each month"
#   }

#   dimension: pending_invoice_payments_usd {
#     label: "Pending Invoice Payments USD"
#     type: number
#     value_format_name: usd
#     sql: ${TABLE}.pending_invoice_payments_usd ;;
#     description: "Credit control data for payments 30 days or less overdue - pending invoice payments"
#   }

#   dimension_group: month {
#     type: time
#     timeframes: [
#       month
#     ]
#     sql: ${TABLE}.month ;;
#     description: "Month"
#   }

# #}

# ##################
# #----MEASURES----#
# ##################

# #{

#   measure: count {
#     hidden: no
#     type: count
#     drill_fields: [detail*]
#   }

# #}

# }
