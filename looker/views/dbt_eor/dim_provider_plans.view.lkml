view: dim_provider_plans {
  sql_table_name: "DBT_EOR"."DIM_PROVIDER_PLANS"
    ;;

  dimension: benefit_provider_id {
    type: number
    sql: ${TABLE}."BENEFIT_PROVIDER_ID" ;;
  }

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
    sql: ${TABLE}.CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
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

  dimension: provider_plan_id {
    type: number
    sql: ${TABLE}."PROVIDER_PLAN_ID" ;;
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
    sql: ${TABLE}.CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  measure: count {
    type: count
    drill_fields: [name]
  }
}
