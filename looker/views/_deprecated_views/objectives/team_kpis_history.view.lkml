view: team_kpis_history {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_okrs.team_kpis_history
    -- if prod -- analytics.dbt_okrs.team_kpis_history
    ;;
  dimension_group: as_of {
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
    sql: CAST(${TABLE}."AS_OF_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: level {
    type: string
    sql: ${TABLE}."LEVEL" ;;
  }

  dimension: department {
    type: string
    sql: ${TABLE}."DEPARTMENT" ;;
  }

  dimension: team {
    type: string
    sql: ${TABLE}."TEAM" ;;
  }

  dimension: objective {
    type: string
    sql: ${TABLE}."OBJECTIVE" ;;
  }

  dimension: baseline {
    type: string
    sql: ${TABLE}."BASELINE" ;;
  }

  dimension: goal {
    type: string
    sql: ${TABLE}."GOAL" ;;
  }

  measure: result {
    type: average
    sql: ${TABLE}."RESULT" ;;
  }

  measure: result_max {
    type: max
    sql: ${TABLE}."RESULT" ;;
  }

  dimension: result_dimension {
    type: string
    sql: ${TABLE}."RESULT" ;;
  }

  dimension: period {
    type: string
    sql: ${TABLE}."PERIOD" ;;
  }

  dimension: owner {
    type: string
    sql: ${TABLE}."OWNER" ;;
  }

  dimension: state {
    type: string
    sql: ${TABLE}."STATE" ;;
  }

  dimension: kpi_id {
    type: number
    sql: ${TABLE}."KPI_ID" ;;
  }

  dimension: metric_method {
    type: string
    sql: ${TABLE}."METRIC_METHOD" ;;
  }

  dimension_group: valid_from {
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
    sql: CAST(${TABLE}."VALID_FROM" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: valid_to {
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
    sql: CAST(${TABLE}."VALID_TO" AS TIMESTAMP_NTZ) ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }

  measure: max_date {
    type: max
    sql: ${as_of_date} ;;
    drill_fields: []
  }
}
