view: fact_jira_sprints_history {
  sql_table_name: "DBT_JIRA"."FACT_JIRA_SPRINTS_HISTORY"
    ;;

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
    sql: ${TABLE}."SPRINT_START_DATE" ;;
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
    sql: ${TABLE}."SPRINT_END_DATE" ;;
    description: "Sprint end timestamp"
  }

  dimension: issue_id {
    type: number
    sql: ${TABLE}."ISSUE_ID" ;;
    description: "JIRA Issue identifier"
  }

  dimension: SPRINT_PK_ID {
    type: string
    primary_key: yes
    hidden: yes
    sql: ${TABLE}."SPRINT_HISTORY_PK_ID" ;;
  }

  dimension: sprint_id {
    type: number
    hidden: yes
    sql: ${TABLE}."SPRINT_ID" ;;
    description: "JIRA Sprint identifier"
  }

  dimension: sprint_name {
    type: number
    sql: ${TABLE}."SPRINT_NAME" ;;
    description: "Indicates Sprint Name"
  }

  dimension: sprint_name_or_current {
    type: string
    sql: ${TABLE}."SPRINT_NAME_OR_CURRENT" ;;
    description: "Current sprint or indicates Sprint Name"
  }

  dimension: is_issue_last_sprint {
    type: yesno
    sql: ${TABLE}."IS_LAST_SPRINT" = true   ;;
    description: "Is true if issue was closed in this sprint"
  }

  dimension: is_open_in_sprint {
    type: yesno
    sql: ${TABLE}."ISSUE_SPRINT_STATUS_OPEN" = 'Open'   ;;
    description: "Is true if issue was open in sprint"
  }

  dimension: is_created_in_sprint {
    type: yesno
    sql: ${TABLE}."ISSUE_SPRINT_STATUS_CREATED" = 'Created'  ;;
    description: "Is true if issue was created in sprint"
  }

  dimension: is_closed_in_sprint {
    type: yesno
    sql: ${TABLE}."ISSUE_SPRINT_STATUS_CLOSED" = 'Closed'   ;;
    description: "Is true if issue was closed in sprint"
  }

  dimension: issue_added_during_sprint {
    type: yesno
    sql: ${TABLE}."ISSUE_ADDED_DURING_SPRINT"  ;;
    description: "Is true if issue was added at least one hour after the sprint start date"
  }

  dimension: sprint_goal {
    type: string
    sql: ${TABLE}."SPRINT_GOAL"   ;;
  }




  measure: count {
    type: count
    drill_fields: [sprint_detail*]
    description: "Counts"
  }

  measure: number_of_open_issues {
    type: count

    filters: {
      field: is_open_in_sprint
      value: "yes"
    }
    drill_fields: [sprint_detail*]
    description: "Counts open JIRA Issues in sprint"
  }

  measure: number_of_created_issues {
    type: count

    filters: {
      field: is_created_in_sprint
      value: "yes"
    }
    drill_fields: [sprint_detail*]
    description: "Counts created JIRA Issues in sprint"
  }

  measure: number_of_closed_issues {
    type: count

    filters: {
      field: is_closed_in_sprint
      value: "yes"
    }
    drill_fields: [sprint_detail*]
    description: "Counts closed JIRA Issues in sprint"
  }

  measure: distinct_issues {
    type: count_distinct
    sql: ${issue_id} ;;
    drill_fields: [sprint_detail*]
    description: "Counts distinct Issues"
  }

  measure: total_story_points {
    type: sum
    sql: ${fact_jira_issues.story_points} ;;
    drill_fields: [sprint_detail*]
    description: "Sums story points"
  }

  measure: total_story_points_csdev {
    type: sum
    sql:
        case
            when ${fact_jira_issues.issue_project_key} in ('CD') then ${fact_jira_issues.story_points}
            when (${fact_jira_issues.issue_project_key} in ('OSHD') and  ${fact_jira_issues.OPS_SD_SubCategory} in ('TechOps - Product Bug Reporting & Technical Operations Request')) then ${fact_jira_issues.story_points}
            else 0
        end;;
       ##field: fact_jira_issues.project_name
      #value: "CS-DEV"
    drill_fields: [sprint_detail*]
    description: "Sums CS DEV story points"
  }

  measure: total_story_points_csdev_bugs {
    type: sum
    sql: ${fact_jira_issues.story_points} ;;
    filters: {
      field: fact_jira_issues.is_cs_dev_bug
      value: "Yes"
    }
    drill_fields: [sprint_detail*]
    description: "Sums CS DEV Bugs story points"
  }


  measure: cs_dev_story_points_rate {
    type: number
    value_format: "0.0%"
    sql: ${total_story_points_csdev}* 1.0 /NULLIF(${count},0) ;;
    drill_fields: [sprint_detail*]
    description: " CS DEV story points rate"
  }

  measure: cs_dev_production_bugs_story_points_rate {
    type: number
    value_format: "0.0%"
    sql: ${total_story_points_csdev_bugs}* 1.0 /NULLIF(${count},0) ;;
    drill_fields: [sprint_detail*]
    description: " CS DEV Production Bugs story points rate"
  }

  measure: total_story_points_created {
    type: sum
    filters: {
      field: is_created_in_sprint
      value: "yes"
    }
    sql: ${fact_jira_issues.story_points} ;;
    drill_fields: [sprint_detail*]
    description: " Sums story points Created in Sprint"
  }

  measure: total_story_points_open {
    type: sum
    filters: {
      field: is_open_in_sprint
      value: "yes"
    }
    sql: ${fact_jira_issues.story_points} ;;
    drill_fields: [sprint_detail*]
    description: " Sums story points Open in Sprint"
  }

  measure: total_story_points_closed {
    type: sum
    filters: {
      field: is_closed_in_sprint
      value: "yes"
    }
    sql: ${fact_jira_issues.story_points} ;;
    drill_fields: [sprint_detail*]
    description: " Sums story points Closed in Sprint"
  }

  measure: closed_vs_open_rate {
    type: number
    value_format: "0.0%"
    sql: ${number_of_closed_issues}/NULLIF(${number_of_open_issues},0) ;;
    drill_fields: [sprint_detail*]
    description: " Closed vs Open Issues Rate"
  }


  dimension: show_last_sprints {
    type: number
    sql:  ${TABLE}."DIFF_TO_NEWEST_SPRINT" ;;
    description: "Shows last  Sprints"
  }




  set: sprint_detail {
    fields: [fact_jira_issues.jira_issue_link, fact_jira_issues.created_day_date, fact_jira_issues.status_name,fact_jira_issues.status_category, fact_jira_issues.priority,fact_jira_issues.issue_category,fact_jira_issues.team_handling, fact_jira_issues.assignee,fact_jira_issues.issue_type, fact_jira_issues.project_name, fact_jira_issues.issue_summary ]
  }

}
