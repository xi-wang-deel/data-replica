view: fact_gp_employments_activity {
  sql_table_name: "DBT_GLOBAL_PAYROLL"."FACT_GP_EMPLOYMENTS_ACTIVITY"
    ;;

  dimension_group: activity_date {
    description: "Time period selected to identify active gp contracts"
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
    sql: ${TABLE}."ACTIVITY_DATE" ;;
  }

  dimension: contract_oid {
    description: "OID of GP contracts"
    type: string
    sql: ${TABLE}."CONTRACT_OID" ;;
  }

  dimension: employment_id {
    description: "Employment ID of GP employee"
    type: string
    sql: ${TABLE}."EMPLOYMENT_ID" ;;
  }

  dimension: gp_contract_id {
    description: "GP contract ID"
    type: number
    sql: ${TABLE}."GP_CONTRACT_ID" ;;
  }

  dimension: organization_id {
    description: "Client ID"
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: payroll_legal_entity_id {
    description: "Entity ID"
    type: number
    sql: ${TABLE}."PAYROLL_LEGAL_ENTITY_ID" ;;
  }

  measure: count {
    description: "Total count of OID contracts or employment ID. They are the same value as each employment_id has only one contracT_oid"
    type: count
    drill_fields: []
  }
}
