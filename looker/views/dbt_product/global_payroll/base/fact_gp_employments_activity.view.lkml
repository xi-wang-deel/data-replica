view: fact_gp_employments_activity {
  sql_table_name: "DBT_PRODUCT"."FACT_GP_EMPLOYMENTS_ACTIVITY"
    ;;

  dimension_group: activity_month {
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
    sql: ${TABLE}."ACTIVITY_MONTH" ;;
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}."CONTRACT_OID" ;;
  }

  dimension: employment_id {
    type: string
    sql: ${TABLE}."EMPLOYMENT_ID" ;;
  }

  dimension: gp_contract_id {
    type: number
    sql: ${TABLE}."GP_CONTRACT_ID" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: payroll_legal_entity_id {
    type: number
    sql: ${TABLE}."PAYROLL_LEGAL_ENTITY_ID" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
