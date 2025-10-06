view: fact_eor_off_cycles {
  sql_table_name:
    -- if dev -- dev_analytics.eor.fact_eor_off_cycles
    -- if prod -- analytics.eor.fact_eor_off_cycles
    ;;

  dimension: contract_id {
    type: number
    description: "Contract ID of the invoice"
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: payroll_event_external_id {
    type: string
    description: "EOR off cycle payroll event ID"
    sql: ${TABLE}.payroll_event_external_id ;;
  }

  dimension_group: created {
    type: time
    description: "Invoice creation date"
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

  dimension_group: due {
    description: "Invoice due date"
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
    sql: CAST(${TABLE}."DUE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: eor_off_cycle_id {
    description: "Table PK"
    type: number
    sql: ${TABLE}."EOR_OFF_CYCLE_ID" ;;
    primary_key: yes
  }

  dimension: invoice_id {
    description: "Invoice ID"
    type: number
    sql: ${TABLE}."INVOICE_ID" ;;
  }

  dimension: invoice_type {
    description: "Invoice type"
    type: string
    sql: ${TABLE}."INVOICE_TYPE" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  dimension: status {
    description: "Invoice status"
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: has_upfront_adjustment_invoice {
    description: "Field to indicate whether the off cycle is related to an upfront adjustment invoice"
    type: yesno
    sql: ${TABLE}."HAS_UPFRONT_ADJUSTMENT_INVOICE" ;;
  }

  dimension_group: updated {
    description: "Invoice last updated date"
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

    dimension_group: deleted {
    description: "Invoice deleted date"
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
    sql: CAST(${TABLE}."DELETED_AT" AS TIMESTAMP_NTZ) ;;
  }

  measure: count {
    description: "TBD"
    type: count
    drill_fields: []
  }
}
