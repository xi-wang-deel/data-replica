view: dim_organization_name {
  sql_table_name: "DBT_POSTGRES_RDS"."DIM_ORGANIZATION" ;;

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }
  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }
  measure: count {
    type: count
    drill_fields: [detail*]
  }

  # ----- Sets of fields for drilling ------
  set: detail {
    fields: [
  name
  ]
  }

}
