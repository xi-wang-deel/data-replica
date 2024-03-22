view: fact_payment_cycle {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_payments.fact_payment_cycle
    -- if prod -- analytics.dbt_payments.fact_payment_cycle
    ;;

  dimension: completed_by_amendment {
    type: yesno
    sql: ${TABLE}."COMPLETED_BY_AMENDMENT" ;;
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
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension: disable_withholding_tax {
    type: yesno
    sql: ${TABLE}."DISABLE_WITHHOLDING_TAX" ;;
  }

  dimension_group: due {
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
    sql: CAST(${TABLE}."DUE_AT" AS TIMESTAMP_NTZ) ;;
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
    sql: CAST(${TABLE}."END_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: is_reminder_sent {
    type: yesno
    sql: ${TABLE}."IS_REMINDER_SENT" ;;
  }

  dimension_group: issue {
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
    sql: CAST(${TABLE}."ISSUE_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: payment_cycle_id {
    type: number
    sql: ${TABLE}."PAYMENT_CYCLE_ID" ;;
    primary_key: yes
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
    sql: CAST(${TABLE}."START_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  ########################
  # CUSTOM DIMENSIONS
  ########################



  ############################
  # MEASURES
  ############################

  measure: count {
    type: count
    drill_fields: []
  }
}
