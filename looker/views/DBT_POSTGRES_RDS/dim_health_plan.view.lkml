view: dim_health_plan {
  sql_table_name: "DBT_POSTGRES_RDS"."DIM_HEALTH_PLAN"
    ;;
  drill_fields: [health_plan_id]

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  dimension: health_plan_id {
    type: number
    sql: ${TABLE}."HEALTH_PLAN_ID" ;;
    primary_key: yes
  }

  dimension: name {
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension: price {
    type: number
    sql: ${TABLE}."PRICE" ;;
  }

  dimension: currency {
    type: string
    sql: ${TABLE}."CURRENCY" ;;
  }

  dimension: index {
    type: number
    sql: ${TABLE}."INDEX" ;;
  }

  dimension: health_plan_group {
    type: string
    sql: ${TABLE}."HEALTH_PLAN_GROUP" ;;
  }

  set: detail {
    fields: [
      health_plan_id,
      name,
      price,
      currency,
      index,
      health_plan_group
    ]
  }
}
