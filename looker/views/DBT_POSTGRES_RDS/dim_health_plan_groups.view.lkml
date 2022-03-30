view: dim_health_plan_groups {
  sql_table_name: "DBT_POSTGRES_RDS"."DIM_HEALTH_PLAN_GROUPS"
    ;;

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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: health_plan_group_id {
    type: number
    sql: ${TABLE}."HEALTH_PLAN_GROUP_ID" ;;
    primary_key: yes
  }

  dimension: health_provider_id {
    type: number
    sql: ${TABLE}."HEALTH_PROVIDER_ID" ;;
  }

  dimension: index {
    type: number
    sql: ${TABLE}."INDEX" ;;
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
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
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  ############
  #---SETS---#
  ############

  set: detail {
    fields: [
      name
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
