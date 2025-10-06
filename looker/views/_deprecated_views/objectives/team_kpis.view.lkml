view: team_kpis {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_okrs.team_kpis
    -- if prod -- analytics.dbt_okrs.team_kpis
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

  dimension: baseline {
    type: string
    sql: ${TABLE}."BASELINE" ;;
  }

  dimension: department {
    type: string
    sql: ${TABLE}."DEPARTMENT" ;;
  }

  dimension: kpi_id {
    type: number
    sql: ${TABLE}."KPI_ID" ;;
  }

  dimension: level {
    type: string
    sql: ${TABLE}."LEVEL" ;;
  }

  dimension: metric_method {
    type: string
    sql: ${TABLE}."METRIC_METHOD" ;;
  }

  dimension: objective {
    type: string
    sql: ${TABLE}."OBJECTIVE" ;;
  }

  dimension: owner {
    type: string
    sql: ${TABLE}."OWNER" ;;
  }

  dimension: period {
    type: string
    sql: ${TABLE}."PERIOD" ;;
  }

  dimension: result {
    type: string
    sql: coalesce(${TABLE}."RESULT", 0) ;;
    hidden:  yes
  }

  dimension: state {
    type: string
    sql: ${TABLE}."STATE" ;;
  }

  dimension: team {
    type: string
    sql: ${TABLE}."TEAM" ;;
  }

  measure: count {
    type: count
    drill_fields: []
  }

  measure: sum_result {
    type: sum
    sql: ${result} ;;
    drill_fields: []
  }

  measure: baseline_val {
    type: sum
    sql: ${baseline} ;;
    drill_fields: []
  }
}
