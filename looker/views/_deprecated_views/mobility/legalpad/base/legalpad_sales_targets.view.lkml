view: legalpad_sales_targets {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_sales_legalpad.legalpad_sales_targets
    -- if prod -- analytics.dbt_sales_legalpad.legalpad_sales_targets
    ;;

  dimension: ae_headcount {
    type: number
    sql: ${TABLE}."AE_HEADCOUNT" ;;
  }

  dimension: arr_per_ae {
    type: number
    sql: ${TABLE}."ARR_PER_AE" ;;
  }

  dimension: date {
    type: string
    primary_key: yes
    sql: ${TABLE}."DATE" ;;
  }

  dimension: nrr_per_ae {
    type: number
    sql: ${TABLE}."NRR_PER_AE" ;;
  }

  dimension: total_arr_target {
    type: number
    sql: ${TABLE}."TOTAL_ARR_TARGET" ;;
  }

  dimension: total_nrr_target {
    type: number
    sql: ${TABLE}."TOTAL_NRR_TARGET" ;;
  }

  dimension: total_revenue_target {
    type: number
    sql: ${TABLE}."TOTAL_REVENUE_TARGET" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }
}
