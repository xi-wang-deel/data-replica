view: fact_eor_payrolls {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_eor.fact_eor_payrolls
    -- if prod -- analytics.dbt_eor.fact_eor_payrolls
    ;;

  dimension: amendment_user_id {
    type: number
    sql: ${TABLE}."AMENDMENT_USER_ID" ;;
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

  dimension_group: end {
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
    sql: ${TABLE}."END" ;;
  }

  dimension: eor_contract_id {
    type: number
    sql: ${TABLE}."EOR_CONTRACT_ID" ;;
  }

  dimension: is_amended {
    type: yesno
    sql: ${TABLE}."IS_AMENDED" ;;
  }

  dimension_group: lock {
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
    sql: CAST(${TABLE}."LOCK" AS TIMESTAMP_NTZ) ;;
  }

  dimension: net_payment {
    type: number
    sql: ${TABLE}."NET_PAYMENT" ;;
  }

  dimension: payment_cycle_id {
    type: number
    sql: ${TABLE}."PAYMENT_CYCLE_ID" ;;
  }

  dimension: payroll_id {
    type: number
    sql: ${TABLE}."PAYROLL_ID" ;;
  }

  dimension_group: start {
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
    sql: ${TABLE}."start" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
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
}
