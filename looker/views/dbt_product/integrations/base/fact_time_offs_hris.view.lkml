view: fact_time_offs_hris {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.fact_time_offs_hris
    -- if prod -- analytics.dbt_product.fact_time_offs_hris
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

  dimension: eor_time_off_id {
    type: number
    sql: ${TABLE}."EOR_TIME_OFF_ID" ;;
  }

  dimension: has_active_time_off_integration {
    type: yesno
    sql: ${TABLE}."HAS_ACTIVE_TIME_OFF_INTEGRATION" ;;
  }

  dimension: is_via_integration {
    type: yesno
    sql: ${TABLE}."IS_VIA_INTEGRATION" ;;
  }

  dimension: resource_id {
    type: number
    sql: ${TABLE}."RESOURCE_ID" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
