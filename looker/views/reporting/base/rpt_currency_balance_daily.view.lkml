view: rpt_currency_balance_daily {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_payments.rpt_currency_balance_daily
    -- if prod -- analytics.dbt_payments.rpt_currency_balance_daily
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'Bohdan Karasov';;
## Created date: 01/26/24;;
## Updated date: 01/26/24;;
## Description: Mart table for tracking clients currency balances daily. Each row is the currency end of day balance. The main goal of this table is to calculate projected balance revenue to assess Pay-Ins 2024 Q1 O1KR2.;;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [currency
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: currency_balance_daily_id {
    type: string
    primary_key: yes
    hidden: yes
    sql: ${TABLE}.currency_balance_daily_id ;;
    description: "Unique key for model"
  }

  dimension: currency {
    type: string
    sql: ${TABLE}.currency ;;
    description: "The name of the currency"
  }

  dimension: days_interest_currency {
    type: number
    hidden: yes
    sql: ${TABLE}.days_interest_currency ;;
    description: "The number of days in year for daily interest rate calculation. Depends on the currency: if currency == GBP, HKD, ILS or ZAR then 365 else 360 days"
  }

  dimension: notional_credit_base_rate {
    type: string
    sql: ${TABLE}.notional_credit_base_rate ;;
    description: "JPM daily interest rate for credit balances"
  }

  dimension: eod_net_position_usd {
    type: string
    hidden: yes
    sql: ${TABLE}.eod_net_position_usd ;;
    description: "Net amount of incoming and outgoing transactions in USD"
  }

  dimension: eod_balance_usd {
    type: string
    hidden: yes
    sql: ${TABLE}.eod_balance_usd ;;
    description: "Closing EOD balance in USD"
  }

  dimension: projected_interest_revenue_usd {
    type: string
    hidden: yes
    sql: ${TABLE}.projected_interest_revenue_usd ;;
    description: "Net daily notional pool interest earned"
  }

  dimension_group: balance {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.balance_date ;;
    description: "Balance reference date"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: yes
    type: count
    drill_fields: [detail*]
  }

#}

}
