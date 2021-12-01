view: product_roadmap_labels {
  derived_table: {
    sql: select a.*,b.epic_name as epic_name_needed,b.project_epic_name, b.epic_due_date, b.epic_start_date,b.epic_link, b.priority_epic, b.status_epic  from
      "ANALYTICS"."DBT_JIRA"."FACT_JIRA_ISSUES" as a
      inner join  (select distinct(epic_name), ticket_start_date as epic_start_date, due_date as epic_due_date,concat('https://letsdeel.atlassian.net/browse/',issue_key) as epic_link, priority AS priority_epic, status_name as status_epic, project_name as project_epic_name from "ANALYTICS"."DBT_JIRA"."FACT_JIRA_ISSUES" WHERE lower(label_tag) LIKE '%q4_2021%' and issue_type = 'Epic') as b on lower(a.epic_name) = lower(b.epic_name)
       ;;
  }

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  dimension: issue_id {
    type: number
    sql: ${TABLE}."ISSUE_ID" ;;
  }

  dimension_group: created_at {
    type: time
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension: issue_key {
    type: string
    sql: ${TABLE}."ISSUE_KEY" ;;
  }

  dimension: issue_summary {
    type: string
    sql: ${TABLE}."ISSUE_SUMMARY" ;;
  }

  dimension: issue_description {
    type: string
    sql: ${TABLE}."ISSUE_DESCRIPTION" ;;
  }

  dimension: resolution {
    type: string
    sql: ${TABLE}."RESOLUTION" ;;
  }

  dimension_group: resolved_at {
    type: time
    sql: ${TABLE}."RESOLVED_AT" ;;
  }

  dimension: due_date {
    type: date
    sql: ${TABLE}."EPIC_DUE_DATE" ;;
  }
  dimension: ticket_start_date {
    type: date
    sql: ${TABLE}."EPIC_START_DATE" ;;
  }

  dimension: project_key {
    type: string
    sql: ${TABLE}."PROJECT_KEY" ;;
  }

  dimension: project_name {
    type: string
    sql: ${TABLE}."PROJECT_NAME" ;;
  }

  dimension: project_category {
    type: string
    sql: ${TABLE}."PROJECT_CATEGORY" ;;
  }

  dimension: assignee_name {
    type: string
    sql: ${TABLE}."ASSIGNEE_NAME" ;;
  }

  dimension: lead_name {
    type: string
    sql: ${TABLE}."LEAD_NAME" ;;
  }

  dimension: user_group_dev {
    type: string
    sql: ${TABLE}."USER_GROUP_DEV" ;;
  }

  dimension: priority {
    type: string
    sql: ${TABLE}."PRIORITY" ;;
  }

  dimension: status_category {
    type: string
    sql: ${TABLE}."STATUS_CATEGORY" ;;
  }

  dimension: label_tag {
    type: string
    sql: ${TABLE}."LABEL_TAG" ;;
  }

  dimension: status_name {
    type: string
    sql: ${TABLE}."STATUS_NAME" ;;
  }

  dimension: issue_type {
    type: string
    sql: ${TABLE}."ISSUE_TYPE" ;;
  }

  ########################
  # Dimension Custom #####
  ########################

  dimension: epic_link {
    type: string
    sql: ${TABLE}."EPIC_LINK";;
  }
  dimension: priority_epic {
    type: string
    sql: ${TABLE}."PRIORITY_EPIC";;
  }

  dimension: status_epic {
    type: string
    sql: ${TABLE}."STATUS_EPIC";;
  }

  dimension: desired_epic {
    type: string
    sql: ${TABLE}."EPIC_NAME_NEEDED";;
  }

  dimension: project_epic_name {
    type: string
    sql: ${TABLE}."PROJECT_EPIC_NAME";;
  }

  dimension: bug_discovered_on {
    type: string
    sql: ${TABLE}."BUG_DISCOVERED_ON" ;;
  }

  dimension: epic_name {
    type: string
    sql: ${TABLE}."EPIC_NAME" ;;
  }

  dimension: epic_issue_id {
    type: number
    sql: ${TABLE}."EPIC_ISSUE_ID" ;;
  }

  dimension: has_code_changes {
    type: number
    sql: ${TABLE}."HAS_CODE_CHANGES" ;;
  }

  dimension: issue_category {
    type: string
    sql: ${TABLE}."ISSUE_CATEGORY" ;;
  }

  dimension: team_handling {
    type: string
    sql: ${TABLE}."TEAM_HANDLING" ;;
  }

  dimension: story_points {
    type: number
    sql: ${TABLE}."STORY_POINTS" ;;
  }

  dimension: was_escalated {
    type: string
    sql: ${TABLE}."WAS_ESCALATED" ;;
  }

  dimension: times_reopened {
    type: number
    sql: ${TABLE}."TIMES_REOPENED" ;;
  }

  dimension_group: first_assigned_at {
    type: time
    sql: ${TABLE}."FIRST_ASSIGNED_AT" ;;
  }

  dimension: hours_to_resolution {
    type: number
    sql: ${TABLE}."HOURS_TO_RESOLUTION" ;;
  }

  dimension: product_bug_type {
    type: string
    sql: ${TABLE}."PRODUCT_BUG_TYPE" ;;
  }

  dimension: production_bug {
    type: string
    sql: ${TABLE}."PRODUCTION_BUG" ;;
  }

  set: issue_detail {
    fields: [status_name,status_category, priority,issue_category,team_handling,issue_type, project_name, issue_summary ]
  }


  set: detail {
    fields: [
      issue_id,
      created_at_time,
      issue_key,
      issue_summary,
      issue_description,
      resolution,
      resolved_at_time,
      project_key,
      project_name,
      project_category,
      assignee_name,
      lead_name,
      user_group_dev,
      priority,
      status_category,
      label_tag,
      status_name,
      issue_type,
      bug_discovered_on,
      epic_name,
      epic_issue_id,
      has_code_changes,
      issue_category,
      team_handling,
      story_points,
      was_escalated,
      times_reopened,
      first_assigned_at_time,
      hours_to_resolution,
      product_bug_type,
      production_bug
    ]
  }


  #############################
  # CUSTOM MEASURES FOR TICKETS
  #############################


  measure: number_of_open_issues {
    type: count

    filters: {
      field: status_category
      value: "-Done"
    }
    drill_fields: [issue_detail*]
  }

  measure: number_of_closed_issues {
    type: count_distinct
    sql:  CASE WHEN ${status_name} = 'Closed' AND ${issue_type} NOT IN ('Epic') THEN ${issue_id} END;;
    drill_fields: [issue_detail*]
  }

  measure: distinct_epics {
    type: count_distinct
    sql: ${desired_epic} ;;
  }

  measure: distinct_issues {
    type: count_distinct
    sql: CASE WHEN ${issue_type} NOT IN ('Epic') THEN ${issue_id} END;;
    drill_fields: [issue_detail*]
  }
}
