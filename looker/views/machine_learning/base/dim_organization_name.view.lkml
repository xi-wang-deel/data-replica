view: dim_organization_name {
  sql_table_name:
  -- if dev -- dev_analytics.dbt_postgres_rds.dim_organization
  -- if prod -- analytics.dbt_postgres_rds.dim_organization
  ;;
###this view should be deleted and use dim_organization in the join instead
  dimension: name {
    type: string
    sql: ${TABLE}.name ;;
  }
  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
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
