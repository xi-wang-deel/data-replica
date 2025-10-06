view: design_system_health_status_change {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.design_system_health_status_change
    -- if prod -- analytics.dbt_product.design_system_health_status_change
    ;;

  dimension: latest_status_per_month {
    type: string
    sql: ${TABLE}."LATEST_STATUS_PER_MONTH" ;;
  }

  dimension_group: observed_month {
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
    sql: CAST(${TABLE}."OBSERVED_MONTH" AS TIMESTAMP_NTZ) ;;
  }

  dimension: issue_id {
    type: number
    sql: ${TABLE}."ISSUE_ID" ;;
  }


  ##### MEASURES #####

  measure: count {
    type: count
    drill_fields: []
  }

  measure: count_healthy_components {
    type: count_distinct
    label: "Count Healthy Components"
    sql: case when ${latest_status_per_month} = 'Healthy' then ${issue_id} end;;
  }

  measure: count_unhealthy_components {
    type: count_distinct
    label: "Count Unhealthy Components"
    sql: case when ${latest_status_per_month} != 'Healthy' then ${issue_id} end;;
  }

  measure: total_components_with_health_status {
    type: count_distinct
    label: "Total Components with Health Status"
    sql: ${issue_id};;
  }

  measure: healthy_component_ratio {
    type: number
    value_format_name: percent_0
    label: "Healthy Components Ratio"
    sql: ifnull(${count_healthy_components} / nullif(${total_components_with_health_status},0),0) ;;
  }
}
