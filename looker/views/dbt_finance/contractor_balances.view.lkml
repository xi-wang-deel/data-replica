view: contractor_balances {
  sql_table_name: "DBT_FINANCE"."CONTRACTOR_BALANCES"
    ;;

  dimension: admin_link_to_profile {
    type: string
    sql: ${TABLE}."ADMIN_LINK_TO_PROFILE" ;;
    link: {
      label: "Admin link to profile"
      url: "{{ admin_link_to_profile }}"
    }
  }

  dimension: amount_local_currency {
    type: number
    sql: ${TABLE}."AMOUNT_LOCAL_CURRENCY" ;;
  }

  dimension: amount_usd {
    type: number
    sql: ${TABLE}."AMOUNT_USD" ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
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
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension: cumulative_sum_amount_local_currency {
    type: number
    sql: ${TABLE}."CUMULATIVE_SUM_AMOUNT_LOCAL_CURRENCY" ;;
  }

  dimension: cumulative_sum_amount_usd {
    type: number
    sql: ${TABLE}."CUMULATIVE_SUM_AMOUNT_USD" ;;
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
  }

  dimension: email {
    type: string
    sql: ${TABLE}."EMAIL" ;;
  }

  dimension: is_contractor_blocked {
    type: yesno
    sql: ${TABLE}."IS_CONTRACTOR_BLOCKED" ;;
  }

  dimension: is_current_balance {
    type: yesno
    sql: ${TABLE}."IS_CURRENT_BALANCE" ;;
  }

  dimension: negative_local_currency_balance_occurrence_counter {
    type: number
    sql: ${TABLE}."NEGATIVE_LOCAL_CURRENCY_BALANCE_OCCURRENCE_COUNTER" ;;
  }

  dimension: consecutively_negative_balance_in_days {
    type: number
    sql: ${TABLE}."CONSECUTIVELY_NEGATIVE_BALANCE_IN_DAYS" ;;
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: transaction_currency {
    type: string
    sql: ${TABLE}."TRANSACTION_CURRENCY" ;;
  }

  dimension: transaction_id {
    type: number
    sql: ${TABLE}."TRANSACTION_ID" ;;
  }

  dimension: transaction_type {
    type: string
    sql: ${TABLE}."TRANSACTION_TYPE" ;;
  }

############
#---SETS---#
############

  set: details {
    fields: [
      profile_id,
      transaction_id,
      transaction_type,
      transaction_currency,
      amount_local_currency,
      amount_usd,
      cumulative_sum_amount_local_currency,
      cumulative_sum_amount_usd,
      negative_local_currency_balance_occurrence_counter,
      is_current_balance,
      is_contractor_blocked,
      created_time
    ]
  }

##################
#    MEASURES    #
##################

  measure: count {
    type: count
    drill_fields: [details*]
  }

  measure: count_distinct_profiles {
    type: count_distinct
    sql: ${profile_id} ;;
    drill_fields: [details*]
  }
}
