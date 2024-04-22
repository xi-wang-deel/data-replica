view: contract_terminations {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_contracts.ic_contract_terminations
    -- if prod -- analytics.dbt_contracts.ic_contract_terminations
    ;;

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: contract_termination_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."CONTRACT_TERMINATION_ID" ;;
  }

  dimension: description {
    type: string
    sql: ${TABLE}."DESCRIPTION" ;;
  }

  dimension: frequency {
    type: string
    sql: ${TABLE}."FREQUENCY" ;;
  }

  dimension: initiated_by_profile_id {
    type: number
    sql: ${TABLE}."INITIATED_BY_PROFILE_ID" ;;
  }

  dimension: initiated_by_side {
    type: string
    sql: ${TABLE}."INITIATED_BY_SIDE" ;;
  }

  dimension: termination_reason {
    type: string
    sql: ${TABLE}."TERMINATION_REASON" ;;
  }

  dimension: termination_reason_id {
    type: number
    sql: ${TABLE}."TERMINATION_REASON_ID" ;;
  }

  dimension: termination_type {
    type: string
    sql: ${TABLE}."TERMINATION_TYPE" ;;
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
    sql: ${TABLE}."UPDATED_AT" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
