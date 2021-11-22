view: dim_revenue_stream {
  sql_table_name: "DBT_REVENUE"."DIM_REVENUE_STREAM"
    ;;

  dimension: revenue_stream_id {
    primary_key: yes
    type: number
    hidden: yes
    sql: ${TABLE}."REVENUE_STREAM_ID" ;;
  }

  dimension: revenue_type {
    type: string
    sql: ${TABLE}."REVENUE_TYPE" ;;
  }

  dimension: revenue_category {
    type: string
    sql: ${TABLE}."REVENUE_CATEGORY" ;;
  }

  dimension: bod_revenue_category {
    type: string
    sql: ${TABLE}."BOD_REVENUE_CATEGORY" ;;
  }

  dimension: revenue_stream {
    type: string
    sql: ${TABLE}."REVENUE_STREAM" ;;
  }

  dimension: active {
    type: number
    sql: ${TABLE}."ACTIVE" ;;
  }

  dimension: migrated {
    type: number
    sql: ${TABLE}."MIGRATED" ;;
  }

  measure: count {
    type: count_distinct
    sql: ${revenue_stream} ;;
    drill_fields: []
  }

  measure: count_migrated {
    type: count_distinct
    sql: case when ${migrated} = 1 then ${revenue_stream} end ;;
    drill_fields: []
  }

  measure: percentage_migrated {
    type:  number
    value_format_name: percent_2
    sql: ${count_migrated} * 1.0 / nullif(${count},0)   ;;
  }
}
