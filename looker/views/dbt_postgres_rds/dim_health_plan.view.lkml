view: dim_health_plan {
  sql_table_name: "DBT_POSTGRES_RDS"."DIM_HEALTH_PLAN"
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

  dimension: currency {
    type: string
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension: health_plan_group_id {
    type: number
    sql: ${TABLE}."HEALTH_PLAN_GROUP_ID" ;;
  }

  dimension: health_plan_id {
    type: number
    sql: ${TABLE}."HEALTH_PLAN_ID" ;;
    primary_key: yes
  }

  dimension: index {
    type: number
    sql: ${TABLE}."INDEX" ;;
  }

  dimension: is_enabled {
    type: yesno
    sql: ${TABLE}."IS_ENABLED" ;;
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension: price {
    type: number
    sql: ${TABLE}."PRICE" ;;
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
      name,
      currency,
      price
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
