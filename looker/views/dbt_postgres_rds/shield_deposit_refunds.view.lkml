view: shield_deposit_refunds {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_shield.shield_deposit_refunds
    -- if prod -- analytics.dbt_deel_shield.shield_deposit_refunds
    ;;

  dimension: shield_deposit_refund_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."SHIELD_DEPOSIT_REFUND_ID" ;;
  }

  dimension: client_method_id {
    type: number
    sql: ${TABLE}."CLIENT_METHOD_ID" ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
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

  dimension: currency {
    type: string
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension_group: paid {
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
    sql: CAST(${TABLE}."PAID_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: refunded_off_platform {
    type: yesno
    sql: ${TABLE}."REFUNDED_OFF_PLATFORM" ;;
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

}
