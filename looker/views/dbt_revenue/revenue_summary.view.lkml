view: revenue_summary {
  sql_table_name: "DBT_REVENUE"."REVENUE_SUMMARY"
    ;;

  dimension: primary_key {
    primary_key: yes
    hidden:  yes
    sql: CONCAT(${TABLE}."REVENUE_STREAM", ${TABLE}."MONTH") ;;
  }

  dimension: revenue_stream {
    type: string
    sql: ${TABLE}."REVENUE_STREAM" ;;
  }

  dimension: month {
    type: string
    sql: ${TABLE}."MONTH" ;;
  }

  dimension_group: period {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: concat(${TABLE}."MONTH",-01)::date;;
  }

  dimension: is_current_month {
    type: number
    sql: ${TABLE}."IS_CURRENT_MONTH" ;;
  }

  dimension: target_rev {
    type: number
    hidden: yes
    sql: ${TABLE}."TARGET_REVENUE" ;;
  }

  dimension: actual_rev {
    type: number
    hidden:  yes
    sql: ${TABLE}."ACTUAL_REVENUE" ;;
  }

  dimension: eom_projected_rev {
    type: number
    hidden:  yes
    sql: ${TABLE}."EOM_PROJECTED_REVENUE" ;;
  }



  measure: target_revenue {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${target_rev} ;;
  }

  measure: actual_revenue {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${actual_rev} ;;
  }

  measure: eom_projected_revenue {
    type: sum
    precision: 2
    value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
    sql: ${eom_projected_rev} ;;
  }

  measure: actual_vs_target {
    type:  number
    value_format_name: percent_2
    sql: ${actual_revenue} * 1.0 / nullif(${target_revenue},0)   ;;
  }

  measure: eom_vs_target {
    type:  number
    value_format_name: percent_2
    sql: ${eom_projected_revenue} * 1.0 / nullif(${target_revenue},0)   ;;
  }
}
