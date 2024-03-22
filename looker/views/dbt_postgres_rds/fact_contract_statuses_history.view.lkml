view: fact_contract_statuses_history {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_postgres_rds.fact_contract_statuses_history
    -- if prod -- analytics.dbt_postgres_rds.fact_contract_statuses_history
    ;;

  dimension: contract_id {
    type: number
    sql: ${TABLE}."CONTRACT_ID" ;;
  }

  dimension: contract_type {
    type: string
    sql: ${TABLE}."CONTRACT_TYPE" ;;
  }

  dimension: kpi {
    type: string
    sql: ${TABLE}."KPI" ;;
  }

  dimension: previous_status {
    type: string
    sql: ${TABLE}."PREVIOUS_STATUS" ;;
  }

  dimension_group: previous_status_updated {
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
    sql: ${TABLE}."PREVIOUS_STATUS_UPDATED_AT" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension_group: status_updated {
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
    sql: ${TABLE}."STATUS_UPDATED_AT" ;;
  }

  dimension: time_diff_hours {
    type: number
    sql: ${TABLE}."TIME_DIFF_HOURS" ;;
  }

  dimension: time_diff_minutes {
    type: number
    sql: ${TABLE}."TIME_DIFF_MINUTES" ;;
  }

  dimension: compound_primary_key {
    primary_key: yes
    hidden: yes
    type: string
    sql: CONCAT(${TABLE}."CONTRACT_ID", ' ', ${TABLE}."STATUS_UPDATED_AT", ' ', ${TABLE}."STATUS") ;;
  }

  dimension: is_most_recent {
    type: yesno
    sql: ${TABLE}."IS_MOST_RECENT" ;;
  }

  dimension: is_quote_ammendment {
    type: yesno
    sql: case when ${TABLE}."IS_QUOTE_AMMENDMENT" = 1 then true else false end;;
  }

####################
##    MEASURES    ##
####################

  measure: count {
    type: count
    drill_fields: [contract_id, contract_type, previous_status, status, time_diff_hours, time_diff_minutes]
  }

  measure: count_quote_ammendments {
    type: sum
    sql: case when ${TABLE}."IS_QUOTE_AMMENDMENT" = 1 then 1 else 0 end ;;
    drill_fields: [contract_id, contract_type, previous_status, status, time_diff_hours, time_diff_minutes]
  }

  measure: avg_quote_ammendments {
    type: average
    precision: 2
    value_format: "0.00"
    sql: case when ${TABLE}."IS_QUOTE_AMMENDMENT" = 1 then 1 else 0 end ;;
    drill_fields: [contract_id, contract_type, previous_status, status, time_diff_hours, time_diff_minutes] }

  measure: avg_time_diff_minutes {
    type: average
    label: "AVG minutes"
    group_label: "Time from previous status"
    sql: ${time_diff_minutes};;
    drill_fields: [contract_id, contract_type, previous_status, status, time_diff_hours, time_diff_minutes]
  }

  measure: avg_time_diff_hours {
    type: average
    label: "AVG hours"
    group_label: "Time from previous status"
    sql: ${time_diff_hours};;
    drill_fields: [contract_id, contract_type, previous_status, status, time_diff_hours, time_diff_minutes]
  }

  measure: median_time_diff_minutes {
    type: median
    label: "Median minutes"
    group_label: "Time from previous status"
    sql: ${time_diff_minutes};;
    drill_fields: [contract_id, contract_type, previous_status, status, time_diff_hours, time_diff_minutes]
  }

  measure: median_time_diff_hours {
    type: median
    label: "Median hours"
    group_label: "Time from previous status"
    sql: ${time_diff_hours};;
    drill_fields: [contract_id, contract_type, previous_status, status, time_diff_hours, time_diff_minutes]
  }
}
