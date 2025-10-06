view: reconciliation_contractor_balance {
  sql_table_name:
   -- if dev -- dev_analytics.accounting.reconciliation_contractor_balance
   -- if prod -- analytics.accounting.reconciliation_contractor_balance
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ANTONIN_JANMOT' ;;
## Created date:03/05/25;;
## Updated date:03/05/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "Unique key surrogate of profile and date."
  }

  dimension: profile_id {
    type: string
    sql: ${TABLE}.profile_id ;;
    description: "Profile ID"
  }

  dimension: source {
    type: string
    sql: ${TABLE}.source ;;
    description: "Indicates from which source we have balance for this date"
  }

  dimension: platform_balance_usd {
    type: number
    sql: ${TABLE}.platform_balance_usd ;;
    description: "Balance from platform in USD. Sum of all balances from different currencies."
  }

  dimension: ns_balance_usd {
    type: number
    sql: ${TABLE}.ns_balance_usd ;;
    description: "Balance from Netsuite in USD."
  }

  dimension: diff_usd {
    type: number
    sql: ${TABLE}.diff_usd ;;
    description: "USD diff"
  }

  dimension: abs_diff_usd {
    type: number
    sql: ${TABLE}.abs_diff_usd ;;
    description: "Abs. USD diff"
  }

  dimension: platform_daily_transaction_amount_usd {
    type: number
    sql: ${TABLE}.platform_daily_transaction_amount_usd ;;
    description: "Platform daily transaction amount in USD."
  }

  dimension: ns_daily_transaction_amount_usd {
    type: number
    sql: ${TABLE}.ns_daily_transaction_amount_usd ;;
    description: "Netsuite daily transaction amount in USD."
  }

  dimension: is_contractor_blocked {
    type: yesno
    sql: ${TABLE}.is_contractor_blocked ;;
    description: "Indicates if the contractor is blocked on platform"
  }

  dimension: is_amount_consistent {
    type: yesno
    sql: ${TABLE}.is_amount_consistent ;;
    description: "Boolean indicating if the amount is consistent (abs_diff <= 15)"
  }

  dimension: is_month_last_day_or_now {
    type: yesno
    sql: ${TABLE}.is_month_last_day_or_now ;;
    description: "Boolean indicating this date is the last day of the month."
  }

  dimension_group: balance {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.balance_date ;;
    description: "Balance date"
  }

#}

}
