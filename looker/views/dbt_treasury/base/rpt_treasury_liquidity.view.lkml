view: rpt_treasury_liquidity {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_treasury.rpt_treasury_liquidity
   -- if prod -- analytics.dbt_treasury.rpt_treasury_liquidity
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'AARON_HOCKEY' ;;
## Created date:06/21/24;;
## Updated date:06/21/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  measure: total_cash {
    label: "Total Cash USD"
    type: sum
    value_format_name: usd
    sql: ${TABLE}.total_cash ;;
    description: "sum of USD balances from fact_last_treasury_balance_per_day"
  }

  measure: exotic_currency_accounts {
    label: "Exotic Currency Accounts USD"
    type: sum
    value_format_name: usd
    sql: ${TABLE}.exotic_currency_accounts ;;
    description: "Sum usd balance amounts for specified exotic currencies
    'AMD','ALL','BAM','INR','IDR','PHP','IDR','TWD','KRW','RWF','UYU','BOB','ARS'"
  }

  measure: notional_pool_accounts {
    label: "Notional Pool Accounts USD"
    type: sum
    value_format_name: usd
    sql: ${TABLE}.notional_pool_accounts ;;
    description: "pooling accounts minus wise. Financial accounts;
    8455,8456,5541,5546,5543,4969,5544,5542,5545,4970,5547,4019,
    4020,4016,4018,4015,4014,4021,4012,4013,4022,4011,4024,4017,4023,4025"
  }

  measure: long_term_investments {
    label: "Long Term Investment Accounts USD"
    type: sum
    value_format_name: usd
    sql: ${TABLE}.long_term_investments ;;
    description: "Goldman Sachs 9768 and Morgan Stanley 3854 & 3855 accounts"
  }

  measure: short_medium_term_investments {
    label: "Short Term Investment Accounts USD"
    type: sum
    value_format_name: usd
    sql: ${TABLE}.short_medium_term_investments ;;
    description: "all account_type = investment from treasury accounts EXCEPT the following accounts; Goldman Sachs 9768 and Morgan Stanley 3854 & 3855"
  }

  measure: local_bank_accounts {
    label: "Local Bank Accounts USD"
    type: sum
    value_format_name: usd
    sql: ${TABLE}.local_bank_accounts ;;
    description: "treasury accounts where account_type = local bank"
  }

  measure: psp_accounts {
    label: "PSP Accounts USD"
    type: sum
    value_format_name: usd
    sql: ${TABLE}.psp_accounts ;;
    description: "treasury accounts where account_type = psp"
  }

  measure: expected_eor_payouts_usd {
    label: "EOR Expected Payouts USD"
    type: sum
    value_format_name: usd
    sql: ${TABLE}.expected_eor_payouts_usd ;;
    description: "Using eor payout packages which are due to be paid or are in progess"
  }

  measure: eor_usd_amount_out {
    label: "EOR Amount Out USD"
    type: sum
    value_format_name: usd
    sql: ${TABLE}.eor_usd_amount_out ;;
    description: "EOR amount in USD out according to TMS tags"
  }

  measure: contractor_usd_amount_out {
    label: "Contractor Amount Out USD"
    type: sum
    value_format_name: usd
    sql: ${TABLE}.contractor_usd_amount_out ;;
    description: "IC usd amount out according to TMS tags"
  }

  measure: expected_gp_payouts_usd {
    label: "GP Expected Payouts USD"
    type: sum
    value_format_name: usd
    sql: ${TABLE}.expected_gp_payouts_usd ;;
    description: "Using gp payout packages which are due to be paid or are in progess"
  }

  measure: gp_usd_amount_out {
    label: "GP Amount Out USD"
    type: sum
    value_format_name: usd
    sql: ${TABLE}.gp_usd_amount_out ;;
    description: "GP amount USD out according to TMS tags"
  }

  measure: tms_taxes_and_exp_usd_amount_out {
    label: "Taxes and Expenses Amount Out USD"
    type: sum
    value_format_name: usd
    sql: ${TABLE}.tms_taxes_and_exp_usd_amount_out ;;
    description: "TMS aggregated monthly total for taxes_and_exp_usd_amount_out"
  }

  measure: tms_ap_usd_amount_out {
    label: "AP Amount Out USD"
    type: sum
    value_format_name: usd
    sql: ${TABLE}.tms_ap_usd_amount_out ;;
    description: "tms aggregated monthly total for tms_ap_usd_amount_out"
  }

  measure: deposit_in {
    label: "Deposit In USD"
    type: sum
    value_format_name: usd
    sql: ${TABLE}.deposit_in ;;
    description: "using deposit liabilities model, transaction_type = deposit meaning amount in"
  }

  measure: deposit_out {
    label: "Deposit Out USD"
    type: sum
    value_format_name: usd
    sql: ${TABLE}.deposit_out ;;
    description: "using deposit liabilities model, transaction_type = refund meaning amount out as the amount it returned"
  }

  measure: deposit_usd_running_bal {
    label: "Deposit Balance USD"
    type: sum
    value_format_name: usd
    sql: ${TABLE}.deposit_usd_running_bal ;;
    description: "using deposit liabilities model, looking at the running balance of deposits in USD we hold currently"
  }

  measure: ic_debt {
    label: "IC Debt USD"
    type: sum
    value_format_name: usd
    sql: ${TABLE}.ic_debt ;;
    description: "taken from contractor balances daily, taking the last balances of each month"
  }

  dimension_group: month {
    type: time
    timeframes: [
      month
    ]
    sql: ${TABLE}.month ;;
    description: "Month"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}
