view: fincrime_transaction_monitoring_payments {
  sql_table_name: "DBT_MACHINE_LEARNING"."FINCRIME_TRANSACTION_MONITORING_PAYMENTS" ;;

  dimension: amount_usd {
    type: number
    sql: ${TABLE}."AMOUNT_USD" ;;
  }
  dimension: client_id {
    type: number
    sql: ${TABLE}."CLIENT_ID" ;;
  }
  dimension: company_size_segment {
    type: string
    sql: ${TABLE}."COMPANY_SIZE_SEGMENT" ;;
  }
  dimension: contract_oid {
    type: string
    sql: ${TABLE}."CONTRACT_OID" ;;
  }
  dimension: contractor_id {
    type: number
    sql: ${TABLE}."CONTRACTOR_ID" ;;
  }
  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."CREATED_AT" ;;
  }
  dimension: cs_customer_tier {
    type: string
    sql: ${TABLE}."CS_CUSTOMER_TIER" ;;
  }
  dimension: increase_rate_from_company_size_median {
    type: number
    sql: ${TABLE}."INCREASE_RATE_FROM_COMPANY_SIZE_MEDIAN" ;;
  }
  dimension: increase_rate_from_company_tier_median {
    type: number
    sql: ${TABLE}."INCREASE_RATE_FROM_COMPANY_TIER_MEDIAN" ;;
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
  dimension: invoice_id {
    type: number
    sql: ${TABLE}."INVOICE_ID" ;;
  }
  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }
  dimension_group: saved {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."SAVED_AT" ;;
  }
  dimension: total_invoice_amount_usd_last_30_days {
    type: number
    sql: ${TABLE}."TOTAL_INVOICE_AMOUNT_USD_LAST_30_DAYS" ;;
  }
  dimension: total_pair_amount_usd_last_30_days {
    type: number
    sql: ${TABLE}."TOTAL_PAIR_AMOUNT_USD_LAST_30_DAYS" ;;
  }
  dimension: total_pair_count_last_30_days {
    type: number
    sql: ${TABLE}."TOTAL_PAIR_COUNT_LAST_30_DAYS" ;;
  }
  dimension: transaction_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."TRANSACTION_ID" ;;
  }
  measure: count {
    type: count
  }
}
