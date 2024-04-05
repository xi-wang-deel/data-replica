view: fact_jira_sprints_history {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_jira.fact_jira_sprints_history
    -- if prod -- analytics.dbt_jira.fact_jira_sprints_history
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:12/14/23;;
## Updated date:12/14/23;;
## Description:' This model stores all Sprints History with the issues assigned to them with their respective statuses. Table built for Engineering to monitor team performance and burn rate by sprint ';;

#}

##################
#------SETS------#
##################

#{


#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: sprint_history_pk_id {
    type: string
    primary_key: yes
    hidden: yes
    sql: ${TABLE}.sprint_history_pk_id;;
  }

  dimension: issue_id {
    type: number
    sql: ${TABLE}.issue_id ;;
    description: "Is the Database Unique Identifier for each JIRA Issue."
  }

  dimension: sprint_id {
    type: number
    hidden: yes
    sql: ${TABLE}.sprint_id ;;
    description: "Sprint Unique Identifier"
  }


  dimension_group: sprint_start_date{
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
    sql: ${TABLE}.sprint_start_date ;;
    description: "Sprint start timestamp"
  }

  dimension_group: sprint_end_date{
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
    sql: ${TABLE}.sprint_end_date ;;
    description: "Sprint end timestamp"
  }

  dimension: sprint_name {
    type: number
    sql: ${TABLE}.sprint_name ;;
    description: "Indicates Sprint Name defined by User."
  }

  dimension: sprint_name_or_current {
    type: string
    sql: ${TABLE}.sprint_name_or_current ;;
    description: "Current sprint or indicates Sprint Name"
  }

  dimension: sprint_goal {
    type: string
    sql: ${TABLE}.sprint_goal  ;;
    description: "Goal Defined by Sprint creator."
  }

  dimension: status_beginning_sprint {
    type: string
    sql: ${TABLE}.status_beginning_sprint  ;;
    description: "What status was the issue at the beginning of the first day of the sprint"
  }

  dimension: status_end_sprint {
    type: string
    sql: ${TABLE}.status_end_sprint  ;;
    description: "What status was the issue at the end of the last day of the sprint"
  }

  dimension: is_last_sprint {
    type: yesno
    hidden: yes
    sql: ${TABLE}.is_last_sprint ;;
    description: "True if Last Sprint where issue was closed or current."
  }

  dimension: is_closed_in_sprint {
    type: yesno
    sql: ${TABLE}.issue_sprint_status_closed = 'Closed'   ;;
    description: "Is true if issue was closed in sprint"
  }

  dimension: is_open_in_sprint {
    type: yesno
    sql: ${TABLE}.issue_sprint_status_open = 'Open'   ;;
    description: "Is true if issue was open in sprint"
  }

  dimension: is_created_in_sprint {
    type: yesno
    sql: ${TABLE}.issue_sprint_status_created" = 'Created'  ;;
    description: "Is true if issue was created in sprint"
  }

  dimension: show_last_sprints {
    type: number
    sql:  ${TABLE}.diff_to_newest_sprint ;;
    description: "Calculates issue sprints duration from creation to last one where it was closed or current."
  }

  dimension: issue_added_during_sprint {
    type: yesno
    sql: ${TABLE}.issue_added_during_sprint  ;;
    description: "Is true if issue was added at least one hour after the sprint start date"
  }


  dimension: is_issue_last_sprint {
    type: yesno
    sql: ${TABLE}.sprint_name_or_current = true   ;;
    description: "Is true if issue was closed in this sprint"
  }


#}

}
