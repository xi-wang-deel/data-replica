view: product_roadmap_labels {
  derived_table: {
    sql: select issues.*,
        epics.issue_summary as epic_summary, epics.epic_name as epic_name_needed, epics.ticket_start_date as epic_start_date, epics.due_date as epic_due_date, epics.project_name as epic_project_name, concat('https://letsdeel.atlassian.net/browse/',epics.issue_key) as epic_link, epics.priority AS epic_priority, epics.status_name as epic_status, epics.label_tag as epic_label_tag, epics.impact_field as epic_impact_field, epics.ticket_size as epic_ticket_size, epics.target_kpi as epic_target_kpi
        from "ANALYTICS"."DBT_JIRA"."FACT_JIRA_ISSUES" as epics
        inner join "ANALYTICS"."DBT_JIRA"."FACT_JIRA_ISSUES" as issues on issues.EPIC_ISSUE_ID = epics.ISSUE_ID
        where epics.ISSUE_TYPE = 'Epic' and (lower(epics.label_tag) LIKE '%q4_2021%' OR lower(epics.label_tag) LIKE '%q1_2022%')
        ;;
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

  dimension: custom_team_name {
    type: string
    sql: CASE WHEN ${project_name} = 'Home' THEN 'Onboarding & Platform' ELSE ${project_name} END ;;
  }

  dimension: epic_label_tag {
    type: string
    sql: ${TABLE}."EPIC_LABEL_TAG" ;;
  }

  dimension: epic_ticket_size {
    type: string
    sql: ${TABLE}."EPIC_TICKET_SIZE" ;;
  }

  dimension: epic_impact_field {
    type: string
    sql: ${TABLE}."EPIC_IMPACT_FIELD" ;;
  }

  dimension: epic_target_kpi {
    type: string
    sql: ${TABLE}."EPIC_TARGET_KPI" ;;
  }

  dimension: epic_priority {
    type: string
    sql: ${TABLE}."EPIC_PRIORITY";;
  }

  dimension: epic_status {
    type: string
    sql: ${TABLE}."EPIC_STATUS";;
  }

  dimension: desired_epic {
    type: string
    sql: ${TABLE}."EPIC_NAME_NEEDED";;
  }

  dimension: epic_project_name {
    type: string
    sql: CASE WHEN ${TABLE}."EPIC_PROJECT_NAME" = 'Home' THEN 'Onboarding & Platform' ELSE ${TABLE}."EPIC_PROJECT_NAME" END;;
  }

  dimension: bug_discovered_on {
    type: string
    sql: ${TABLE}."BUG_DISCOVERED_ON" ;;
  }

  dimension: epic_summary {
    type: string
    sql: ${TABLE}."EPIC_SUMMARY" ;;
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

  measure: distinct_epics {
    type: count_distinct
    sql: ${epic_issue_id} ;;
  }

  measure: distinct_issues {
    type: count_distinct
    sql: CASE WHEN ${issue_type} NOT IN ('Epic') THEN ${issue_id} END;;
    drill_fields: [issue_detail*]
  }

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

  measure: number_of_closed_epics {
    type: count_distinct
    sql:  CASE WHEN ${epic_status} = 'Closed' THEN ${epic_issue_id} END;;
    drill_fields: [issue_detail*]
  }

  measure: epics_completion_rate {
    type: number
    value_format_name: percent_2
    sql:  ${number_of_closed_epics} / ${distinct_epics};;
    drill_fields: [issue_detail*]
  }

  measure: issues_completion_rate {
    type: number
    value_format_name: percent_2
    sql:  ${number_of_closed_issues} / ${distinct_issues};;
    drill_fields: [issue_detail*]
  }


}
