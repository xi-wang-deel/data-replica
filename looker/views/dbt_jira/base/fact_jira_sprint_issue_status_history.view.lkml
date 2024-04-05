view: fact_jira_sprint_issue_status_history {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_jira.fact_jira_sprint_issue_status_history
    -- if prod -- analytics.dbt_jira.fact_jira_sprint_issue_status_history
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER GAMBOA' ;;
## Created date:12/14/23;;
## Updated date:12/14/23;;
## Description:' Table showing status updates for each issue and sprint combination by calendar date. The table only shows records since 2022-12-01. ';;

#}

##################
#------SETS------#
##################

#{
  set: status_drill {
    fields: [issue_id, sprint_id, status_beginning_day, status_end_day]
  }
#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: jira_sprint_issue_status_history_id {
    type: string
    hidden: yes
    primary_key:yes
    sql: ${TABLE}.jira_sprint_issue_status_history_id ;;
    description: "Primary Key - Unique identifier for each record"
  }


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
    sql: ${TABLE}.date ;;
    description: "Calendar Date"
  }

  dimension: sprint_id {
    type: number
    sql: ${TABLE}.sprint_id ;;
    description: "Sprint Unique Identifier"
  }

  dimension: issue_id {
    type: number
    sql: ${TABLE}.issue_id ;;
    description: "Is the Database Unique Identifier for each JIRA Issue."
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
    sql: CAST(${TABLE}.sprint_start_date AS TIMESTAMP_NTZ) ;;
    description: "Timestamp for sprint start"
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
    sql: CAST(${TABLE}.sprint_end_date AS TIMESTAMP_NTZ) ;;
    description: "Timestamp for sprint end"
  }

#}

##################
#----MEASURES----#
##################

#{


  measure: count {
    type: count
    description: "Count of issue status history in sprint"
    drill_fields: [status_drill*]
  }

#}



}
