view: fact_eor_deposit_refunds {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_eor.fact_eor_deposit_refunds
    -- if prod -- analytics.dbt_eor.fact_eor_deposit_refunds
    ;;

  dimension: amount {
    type: number
    sql: ${TABLE}."AMOUNT" ;;
  }

  dimension: client_method_id {
    type: number
    sql: ${TABLE}."CLIENT_METHOD_ID" ;;
  }

  dimension_group: confirmed {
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
    sql: CAST(${TABLE}."CONFIRMED_AT" AS TIMESTAMP_NTZ) ;;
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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: deposit_refund_id {
    type: number
    sql: ${TABLE}."DEPOSIT_REFUND_ID" ;;
    primary_key: yes
  }

  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}."EOR_CONTRACT_ID" ;;
  }

  dimension: is_refunded_off_platform {
    type: yesno
    sql: ${TABLE}."IS_REFUNDED_OFF_PLATFORM" ;;
  }

  dimension: refund_invoice_id {
    type: number
    sql: ${TABLE}."REFUND_INVOICE_ID" ;;
  }

  dimension: total {
    type: number
    sql: ${TABLE}."TOTAL" ;;
  }

  dimension_group: updated {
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
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }

  measure: sum_total_deposit_refunds {
    type: sum
    sql: ${total} ;;
    drill_fields: []
  }
}
