view: fact_contract_terminations {
  sql_table_name: "DBT_POSTGRES_RDS"."FACT_CONTRACT_TERMINATIONS"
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

  measure: count {
    type: count
    drill_fields: []
  }
}
