view: fact_treasury_missing_balances {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_treasury.fact_treasury_missing_balances
    -- if prod -- analytics.dbt_treasury.fact_treasury_missing_balances
    ;;

##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date: 2024-01-24
## Updated date: 2024-01-24
## Description: Capture missing financial account balances as a metric of operational capacity and quality

############
#---SETS---#
############

#{
#}

##################
#---DIMENSIONS---#
##################

#{
  dimension: balance_creation_status {
    type: string
    description: "describes when balance was added relative to the actual date of occurrence"
    sql: ${TABLE}."BALANCE_CREATION_STATUS" ;;
  }

  dimension: balance_creation_status_agg {
    type: string
    description: "string which captures health of balances added one day after they occur"
    sql: ${TABLE}."BALANCE_CREATION_STATUS_AGG" ;;
  }

  dimension: balance_id {
    type: number
    group_label: " IDs"
    description: "Unique treasury balance identifier for each balance record"
    sql: ${TABLE}."BALANCE_ID" ;;
  }

  dimension: balance_usd {
    type: number
    value_format_name: decimal_2
    description: "Balance amout in USD"
    sql: ${TABLE}."USD_BALANCE" ;;
  }

  dimension: creator_type {
    type: string
    description: "String that identifies if the transaction was created by a admin or system"
    sql: ${TABLE}."CREATOR_TYPE" ;;
  }

  dimension: currency {
    type: string
    description: "Balance Currency"
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension_group: delayed {
    type: time
    description: "Date timestamp that is used to ensure there is a date for each financial_account_id daily regardless of presence in joining tables. Requested 7 days delayed"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."DELAYED_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: ref {
    type: time
    description: "Date timestamp that is used to ensure there is a date for each financial_account_id daily regardless of presence in joining tables"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."REF_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: first_system_creator_type_at {
    type: time
    description: "First date the financial_account_id had a creator_type = 'System'"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."FIRST_SYSTEM_CREATOR_TYPE_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: financial_account_id {
    type: number
    group_label: " IDs"
    description: "Unique identifier of each TMS financial account"
    sql: ${TABLE}."FINANCIAL_ACCOUNT_ID" ;;
  }

  dimension: has_system_creator_type {
    type: yesno
    group_label: "Booleans"
    description: "boolean flag which indicates if a financial account had a creator_type = 'System'"
    sql: ${TABLE}."HAS_SYSTEM_CREATOR_TYPE" ;;
  }

  dimension: has_missing_balance {
    type: yesno
    group_label: "Booleans"
    description: "Boolean flag which incates if the Financial account + date had a balance"
    sql: ${TABLE}."HAS_MISSING_BALANCE" ;;
  }
#}

#################
#--- MEASURES ---#
#################

#{
#}

}
