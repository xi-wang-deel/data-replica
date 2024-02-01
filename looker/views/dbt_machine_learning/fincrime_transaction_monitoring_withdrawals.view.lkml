view: fincrime_transaction_monitoring_withdrawals {
  sql_table_name: "DBT_MACHINE_LEARNING"."FINCRIME_TRANSACTION_MONITORING_WITHDRAWALS" ;;

  dimension: account_number {
    type: string
    sql: ${TABLE}."ACCOUNT_NUMBER" ;;
  }
  dimension: beneficiary_name {
    type: string
    sql: ${TABLE}."BENEFICIARY_NAME" ;;
  }
  dimension: contractor_risk_score {
    type: number
    sql: ${TABLE}."CONTRACTOR_RISK_SCORE" ;;
  }
  dimension: country {
    type: string
    map_layer_name: countries
    sql: ${TABLE}."COUNTRY" ;;
  }
  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."CREATED_AT" ;;
  }
  dimension: increase_rate_from_lifetime_median {
    type: number
    sql: ${TABLE}."INCREASE_RATE_FROM_LIFETIME_MEDIAN" ;;
  }
  dimension: increase_rate_from_monthly_median {
    type: number
    sql: ${TABLE}."INCREASE_RATE_FROM_MONTHLY_MEDIAN" ;;
  }
  dimension: increase_rate_from_quarterly_median {
    type: number
    sql: ${TABLE}."INCREASE_RATE_FROM_QUARTERLY_MEDIAN" ;;
  }
  dimension: increase_rate_from_weekly_median {
    type: number
    sql: ${TABLE}."INCREASE_RATE_FROM_WEEKLY_MEDIAN" ;;
  }
  dimension: legal_company_name {
    type: string
    sql: ${TABLE}."LEGAL_COMPANY_NAME" ;;
  }
  dimension: name_matches {
    type: yesno
    sql: ${TABLE}."NAME_MATCHES" ;;
  }
  dimension: number_of_profiles_sharing_account_number {
    type: number
    sql: ${TABLE}."NUMBER_OF_PROFILES_SHARING_ACCOUNT_NUMBER" ;;
  }
  dimension: number_of_profiles_sharing_beneficiary_name {
    type: number
    sql: ${TABLE}."NUMBER_OF_PROFILES_SHARING_BENEFICIARY_NAME" ;;
  }
  dimension: payment_method {
    type: string
    sql: ${TABLE}."PAYMENT_METHOD" ;;
  }
  dimension: profile_name {
    type: string
    sql: ${TABLE}."PROFILE_NAME" ;;
  }
  dimension_group: saved {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."SAVED_AT" ;;
  }
  dimension: total_pair_count_last_30_days {
    type: number
    sql: ${TABLE}."TOTAL_PAIR_COUNT_LAST_30_DAYS" ;;
  }
  dimension: total_pair_withdrawal_amount_usd_last_30_days {
    type: number
    sql: ${TABLE}."TOTAL_PAIR_WITHDRAWAL_AMOUNT_USD_LAST_30_DAYS" ;;
  }
  dimension: used_risky_method_first_time {
    type: yesno
    sql: ${TABLE}."USED_RISKY_METHOD_FIRST_TIME" ;;
  }
  dimension: withdrawal_amount_usd {
    type: number
    sql: ${TABLE}."WITHDRAWAL_AMOUNT_USD" ;;
  }
  dimension: withdrawal_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."WITHDRAWAL_ID" ;;
  }
  dimension: withdrawer_profile_id {
    type: number
    sql: ${TABLE}."WITHDRAWER_PROFILE_ID" ;;
  }
  measure: count {
    type: count
    drill_fields: [profile_name, legal_company_name, beneficiary_name, number_of_profiles_sharing_beneficiary_name]
  }
}
