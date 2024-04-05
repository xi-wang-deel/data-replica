view: fact_last_treasury_balance_per_day {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_treasury.fact_last_treasury_balance_per_day
    -- if prod -- analytics.dbt_treasury.fact_last_treasury_balance_per_day
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:01/24/24;;
## Updated date:01/24/24;;
## Description:'Table to see the historical balance per account on every calendar day.
  #             Table links many-to-many days and balances and therefore has no primary key.';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [name
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: balance_id {
    type: number
    group_label: " IDs"
    sql: ${TABLE}.balance_id ;;
    description: "Unique identifier of each TMS balance"
  }

  dimension: creator_user_id {
    type: number
    group_label: " IDs"
    sql: ${TABLE}.creator_user_id ;;
    description: ""
  }

  dimension: financial_account_id {
    type: number
    group_label: " IDs"
    sql: ${TABLE}.financial_account_id ;;
    description: "Unique identifier of each TMS financial account"
  }

  dimension: creator_type {
    type: string
    sql: ${TABLE}.creator_type ;;
    description: "Describes if the balance was created by system or manually"
  }

  dimension: financial_account_key {
    type: string
    sql: ${TABLE}.financial_account_key ;;
    description: "Key identifier of each TMS financial account"
  }

  dimension: provider {
    type: string
    sql: ${TABLE}.provider ;;
    description: "Shows the Account Provider"
  }

  dimension: name {
    type: string
    sql: ${TABLE}.name ;;
    description: "Shows the Account Name"
  }

  dimension: currency {
    type: string
    sql: ${TABLE}.currency ;;
    description: "Shows the Account Currency"
  }

  dimension: balance_monthly_phase {
    type: string
    sql: ${TABLE}.balance_monthly_phase ;;
    description: "Whether the balance is the first or last one for this account this month"
  }

  dimension: balance {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.balance ;;
    description: "Shows the Account Balance in LC"
  }

  dimension: balance_usd {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.usd_balance ;;
    description: "Shows the historical balance in USD for that account"
  }

  dimension: fx_rate {
    type: number
    value_format_name: decimal_3
    sql: ${TABLE}.fx_rate ;;
    description: "Shows the fx exchange rate for that given day and currencies combination"
  }

  dimension_group: date {
    type: time
    label: "balance"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.date ;;
    description: "Every calendar day to show the historical balance per day"
  }

  dimension_group: created {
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
    sql: ${TABLE}.created_at ;;
    description: "Timestamp for balance creation"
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
