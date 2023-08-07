view: fact_jira_sprint_issue_status_history {
  sql_table_name: "DBT_JIRA"."FACT_JIRA_SPRINT_ISSUE_STATUS_HISTORY"
    ;;

  dimension_group: date {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."DATE" ;;
    description: "Calendar Date"
  }

  dimension: issue_id {
    type: number
    sql: ${TABLE}."ISSUE_ID" ;;
    description: "JIRA identifier"
  }

  dimension: jira_sprint_issue_status_history_id {
    type: string
    hidden: yes
    primary_key:yes
    sql: ${TABLE}."JIRA_SPRINT_ISSUE_STATUS_HISTORY_ID" ;;
    description: "Primary Key"
  }

  dimension_group: sprint_start {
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
    sql: CAST(${TABLE}."SPRINT_START_DATE" AS TIMESTAMP_NTZ) ;;
    description: "Sprint start timestamp"
  }

  dimension_group: sprint_end {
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
    sql: CAST(${TABLE}."SPRINT_END_DATE" AS TIMESTAMP_NTZ) ;;
    description: "Sprint end timestamp"

  }

  dimension: sprint_id {
    type: number
    sql: ${TABLE}."SPRINT_ID" ;;
    description: "Sprint identifier"
  }

  dimension: status_beginning_day {
    type: string
    sql: ${TABLE}."STATUS_BEGINNING_DAY" ;;
    description: "Issue status at the beginning of the day"
  }

  dimension: status_end_day {
    type: string
    sql: ${TABLE}."STATUS_END_DAY" ;;
    description: "Issue status at the end of the day"
  }

  ##### MEASURES #####

  measure: count {
    type: count
    description: "Count of issue status history in sprint"
    drill_fields: []
  }

  ##### SETS #####

  set: status_drill {
    fields: [issue_id, sprint_id, status_beginning_day, status_end_day]
  }
}
