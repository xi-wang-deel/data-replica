view: dim_crediting_multipliers {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_revops.dim_crediting_multipliers
    -- if prod -- analytics.dbt_revops.dim_crediting_multipliers
    ;;

  dimension: multiplier {
    type: number
    sql: ${TABLE}."MULTIPLIER" ;;
  }

  dimension: region {
    type: string
    sql: ${TABLE}."REGION" ;;
  }

  dimension: segment {
    type: string
    sql: ${TABLE}."SEGMENT" ;;
  }

  dimension: valid_from {
    type: string
    sql: ${TABLE}."VALID_FROM" ;;
  }

  dimension: valid_to {
    type: string
    sql: ${TABLE}."VALID_TO" ;;
  }

  dimension: window_days_from {
    type: number
    sql: ${TABLE}."WINDOW_DAYS_FROM" ;;
  }

  dimension: window_days_to {
    type: number
    sql: ${TABLE}."WINDOW_DAYS_TO" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
