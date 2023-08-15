view: fact_eor_termination_upsell {
  sql_table_name: "DBT_EOR"."FACT_EOR_TERMINATION_UPSELL"
    ;;
  measure: count {
    type: count
    drill_fields: [detail*]
  }

  dimension: event_type {
    description: "Whether the client skipped the call or booked successfully"
    type: string
    sql: ${TABLE}."EVENT_TYPE" ;;
  }

  dimension_group: event_at {
    description: "When the client saw the upsell or booked a call successfully"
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
    sql: ${TABLE}."EVENT_AT" ;;
  }

  dimension: contract_oid {
    description: "Admin contract oid"
    primary_key: yes
    type: string
    sql: ${TABLE}."CONTRACT_OID" ;;
  }

  dimension: ending_type {
    description: "Resignation or termination"
    type: string
    sql: ${TABLE}."ENDING_TYPE" ;;
  }

  dimension: ending_reason {
    description: "Reason for resignation or termination"
    type: string
    sql: ${TABLE}."ENDING_REASON" ;;
  }

  dimension: ending_reason_detail {
    description: "Further reason for resgination or termination"
    type: string
    sql: ${TABLE}."ENDING_REASON_DETAIL" ;;
  }

  dimension_group: csm_call_time {
    description: "Time booked with CSM agent"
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
    sql: ${TABLE}."CSM_CALL_TIME" ;;
  }

  set: detail {
    fields: [
      event_type,
      event_at_time,
      contract_oid,
      ending_type,
      ending_reason,
      ending_reason_detail,
      csm_call_time_time
    ]
  }
}
