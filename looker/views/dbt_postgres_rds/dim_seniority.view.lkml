view: dim_seniority {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_postgres_rds.dim_seniority
    -- if prod -- analytics.dbt_postgres_rds.dim_seniority
    ;;

  dimension: is_enabled {
    type: yesno
    sql: ${TABLE}."IS_ENABLED" ;;
  }

  dimension: seniority_id {
    type: number
    sql: ${TABLE}."SENIORITY_ID" ;;
    primary_key: yes
  }

  dimension: seniority_level {
    type: number
    sql: ${TABLE}."SENIORITY_LEVEL" ;;
  }

  dimension: seniority_name {
    type: string
    sql: ${TABLE}."SENIORITY_NAME" ;;
  }

  ############
  #---SETS---#
  ############

  set: detail {
    fields: [
      seniority_id,
      seniority_level,
      seniority_name,
      is_enabled
    ]
  }

  ################
  #---MEASURES---#
  ################

  measure: count {
    type: count
    drill_fields: [detail*]
  }
}
