view: variable_compensation_activity {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_contracts.variable_compensation_activity
    -- if prod -- analytics.dbt_contracts.variable_compensation_activity
    ;;

  set: details {
    fields: [
      variable_compensation_id,
      created_at_raw,
      frequency,
      compensation_amount,
      title,
      type,
      contract_id,
      effective_at_raw,
      attachment_key,
      contract_type,
      activated_at_raw,
      deactivated_at_raw
    ]
  }

  dimension_group: activated_at {
    group_label: "Activated At"
    label: ""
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
    sql: CAST(${TABLE}."ACTIVATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: attachment_key {
    type: string
    sql: ${TABLE}."ATTACHMENT_KEY" ;;
  }

  dimension: compensation_amount {
    type: number
    sql: ${TABLE}."COMPENSATION_AMOUNT" ;;
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: contract_type {
    type: string
    sql: ${TABLE}."CONTRACT_TYPE" ;;
  }

  dimension_group: created_at {
    group_label: "Created At"
    label: ""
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

  dimension_group: date {
    group_label: "Activity Date"
    label: ""
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."DATE" ;;
  }

  dimension_group: deactivated_at {
    group_label: "Deactivated At"
    label: ""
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
    sql: CAST(${TABLE}."DEACTIVATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: effective_at {
    group_label: "Effective At"
    label: ""
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: CAST(${TABLE}."EFFECTIVE_DATE" AS TIMESTAMP_NTZ) ;;
    }

  dimension: frequency {
    type: string
    sql: ${TABLE}."FREQUENCY" ;;
  }

  dimension: title {
    type: string
    sql: ${TABLE}."TITLE" ;;
  }

  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }

  dimension: unique_key {
    primary_key: yes
    type: string
    sql: ${TABLE}."UNIQUE_KEY" ;;
  }

  dimension: variable_compensation_id {
    type: string
    sql: ${TABLE}."VARIABLE_COMPENSATION_ID" ;;
  }

  ###########
  # MEASURES#
  ###########

  measure: count_distinct_variable_compensations {
    type: count_distinct
    sql: ${variable_compensation_id} ;;
    drill_fields: [details*]
  }

  measure: count_distinct_contracts {
    type: count_distinct
    sql: ${contract_id} ;;
    drill_fields: [details*]
  }
}
