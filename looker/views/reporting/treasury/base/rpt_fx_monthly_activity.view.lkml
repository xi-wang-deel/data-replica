view: rpt_fx_monthly_activity {
  sql_table_name:
   -- if dev -- dev_analytics.rpt_treasury.rpt_fx_monthly_activity
   -- if prod -- analytics.rpt_treasury.rpt_fx_monthly_activity
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:07/03/24;;
## Updated date:07/03/24;;
## Description:' Aggregated model to compile month over month FX trading per currency It shows the flow of money from: Invoices, Withdrawals and FX operations';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: fx_monthly_activity_id {
    type: string
    group_label: " ID"
    primary_key: yes
    sql: ${TABLE}.fx_monthly_activity_id ;;
    description: "PK"
  }

  dimension: currency {
    type: string
    sql: ${TABLE}.currency ;;
    description: "Reference Currency"
  }

  dimension: contract_aggregation {
    type: string
    sql: ${TABLE}.contract_aggregation ;;
    description: "EOR, GP or IC. Logic from revenue looker dashboardy"
  }

  dimension: pay_in_lc {
    type: string
    value_format_name: usd
    sql: ${TABLE}.pay_in_lc ;;
    description: "Difference between Invoice payment_amount and amount paid to deel from invoices in local currency"
  }

  dimension: pay_in_usd {
    type: string
    value_format_name: usd
    sql: ${TABLE}.pay_in_usd ;;
    description: "Difference between Invoice payment_amount and amount paid to deel from invoices in USD"
  }

  dimension: withdrawal_lc {
    type: string
    value_format_name: usd
    sql: ${TABLE}.withdrawal_lc ;;
    description: "Difference between Withdrawal initial amount and final amount from contractors in local currency"
  }

  dimension: withdrawal_usd {
    type: string
    value_format_name: usd
    sql: ${TABLE}.withdrawal_usd ;;
    description: "Difference between Withdrawal initial amount and final amount from contractors in USD"
  }

  dimension: lc_sold {
    type: number
    value_format_name: usd
    sql: ${TABLE}.lc_sold ;;
    description: "Local currency amount sold in FX trading in"
  }

  dimension: usd_bought {
    type: number
    value_format_name: usd
    sql: ${TABLE}.usd_bought ;;
    description: "USD amount bought in FX trading in"
  }

  dimension: lc_bought {
    type: number
    value_format_name: usd
    sql: ${TABLE}.lc_bought ;;
    description: "Local currency amount bought in FX trading in"
  }

  dimension: usd_sold {
    type: number
    value_format_name: usd
    sql: ${TABLE}.usd_sold ;;
    description: "Local currency sold bought in FX trading in"
  }

  dimension: hedge_lc {
    type: number
    value_format_name: usd
    sql: ${TABLE}.hedge_lc ;;
    description: "Difference between amount bought and sold for each currency in LC"
  }

  dimension: hedge_usd {
    type: number
    value_format_name: usd
    sql: ${TABLE}.hedge_usd ;;
    description: "Difference between amount bought and sold for each currency in USD"
  }

  dimension: eom_rate {
    type: number
    value_format_name: usd
    sql: ${TABLE}.eom_rate ;;
    description: "End of month rate (currency <> USD)"
  }

  dimension: total_fx_lc {
    type: number
    value_format_name: usd
    sql: ${TABLE}.total_fx_lc ;;
    description: "Total amount of money transacted (Pay-in + Withdrawal + Hedge) in Local currency"
  }

  dimension: total_fx_usd {
    type: number
    value_format_name: usd
    sql: ${TABLE}.total_fx_usd ;;
    description: "Total amount of money transacted (Pay-in + Withdrawal + Hedge) in USD"
  }

  dimension: fx_pnl {
    type: string
    value_format_name: usd
    sql: ${TABLE}.fx_pnl ;;
    description: "Total amount of money transacted (Pay-in + Withdrawal + Hedge) in Local currency, multiplied by end-of-month FX"
  }

  dimension_group: ref_ {
    type: time
    timeframes: [
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.month ;;
    description: "Reference transaction month"
  }

#}

}
