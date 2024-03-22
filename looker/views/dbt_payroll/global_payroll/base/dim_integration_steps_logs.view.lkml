view: dim_integration_steps_logs {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_payroll.dim_integration_steps_logs
    -- if prod -- analytics.dbt_payroll.dim_integration_steps_logs
    ;;

  #####################
  #       DIMENSIONS  #
  #####################

  dimension: integration_steps_logs_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."INTEGRATION_STEPS_LOGS_ID" ;;
    }

  dimension: entity_id {
    type: string
    description: "ID of entity. It is the FK for entity model"
    sql: ${TABLE}."ENTITY_ID" ;;
  }

  dimension: contract_oid {
    type: number
    description: "OID of contract"
    sql: ${TABLE}."CONTRACT_OID" ;;
  }

  dimension: integration_name {
    type: string
    sql: ${TABLE}."INTEGRATION_NAME" ;;
  }

  dimension: entity_name {
    type: string
    description: "Name of entity ID"
    sql: ${TABLE}."ENTITY_NAME" ;;
  }

  dimension: response {
    type: string
    sql: ${TABLE}."RESPONSE" ;;
  }

  dimension: integration_step {
    type: string
    description: "Name of the integration step"
    sql: ${TABLE}."INTEGRATION_STEP" ;;
  }

  dimension: integration_status {
    type: string
    sql: ${TABLE}."INTEGRATION_STATUS" ;;
  }

  dimension: message {
    type: string
    description: "Name of the integration step"
    sql: ${TABLE}."MESSAGE" ;;
  }

  dimension_group: integration_at {
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."INTEGRATION_AT" ;;
  }

  dimension_group: checked_at {
    type: time
    datatype: timestamp
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."CHECKED_AT" ;;
  }

  #####################
  #       MEASURES    #
  #####################

  measure: count {
    type: count
    drill_fields: [contract_oid, entity_name, integration_status]
  }

  measure: count_contract_oid {
    type: count_distinct
    sql: ${contract_oid} ;;
  }

}
