view: rpt_client_balance_prefunding_daily_balance {
  sql_table_name:
   -- if dev -- dev_analytics.rpt_treasury.rpt_client_balance_prefunding_daily_balance
   -- if prod -- analytics.rpt_treasury.rpt_client_balance_prefunding_daily_balance
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:07/18/24;;
## Updated date:07/18/24;;
## Description:
#       'Mart table for tracking clients currency pre-funding balances daily.
#       Each row is the organization_id | currency end of day balance.
#       The main goal of this table is to calculate projected balance revenue to assess Pre-funding Pay-Ins.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: prefunding_balance_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.prefunding_balance_id ;;
    description: "PK, Balance Date | Organization ID | Currency"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Reference to Organizations table"
  }

  dimension: currency {
    type: string
    sql: ${TABLE}.currency ;;
    description: "Currency of a client balance transaction"
  }

  dimension: balance_eod_usd {
    type: number
    value_format_name: usd
    sql: ${TABLE}.balance_eod_usd ;;
    description: "Pre-funding balance in USD"
  }

  dimension: ratio_days_currency {
    type: number
    value_format_name: decimal_0
    sql: ${TABLE}.ratio_days_currency ;;
    description: "Number of days in the year that earn interest in Notional pool account"
  }

  dimension: credit_base_rate {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.credit_base_rate ;;
    description: "daily interest rate for credit balances"
  }

  dimension: projected_interest_revenue_usd {
    type: number
    value_format_name: usd
    sql: ${TABLE}.projected_interest_revenue_usd ;;
    description: "Net daily notional pool interest earned"
  }


  dimension_group: balance {
    type: time
    timeframes: [
      raw,
      day_of_month,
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
