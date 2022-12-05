view: product_roadmap_labels {
  sql_table_name: "DBT_JIRA"."JIRA_ROADMAP" ;;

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

  #   dimension: design_system_figma_first_pass {
  #   type: string
  #   label: "Figma First Pass"
  #   sql: ${TABLE}."DESIGN_SYSTEM_FIGMA_FIRST_PASS" ;;
  # }

  # dimension: design_system_documentation_first_pass {
  #   type: string
  #   label: "Documentation First Pass"
  #   sql: ${TABLE}."DESIGN_SYSTEM_DOCUMENTATION_FIRST_PASS" ;;
  # }

  # dimension: design_system_storybook_first_pass {
  #   type: string
  #   label: "Storybook First Pass"
  #   sql: ${TABLE}."DESIGN_SYSTEM_STORYBOOK_FIRST_PASS" ;;
  # }

  # dimension: design_system_improvement_tickets_solved {
  #   type: number
  #   label: "Improvements Tickets"
  #   sql: ${TABLE}."DESIGN_SYSTEM_IMPROVEMENT_TICKETS_SOLVED" ;;
  # }

  # dimension: design_system_consolidation_tickets_solved {
  #   type: string
  #   label: "Consolidation Tickets"
  #   sql: ${TABLE}."DESIGN_SYSTEM_CONSOLIDATION_TICKETS_SOLVED" ;;
  # }

  # dimension: design_system_alignment_tickets_solved {
  #   type: string
  #   label: "Alignment Tickets"
  #   sql: ${TABLE}."DESIGN_SYSTEM_ALIGNMENT_TICKETS_SOLVED" ;;
  # }

  # dimension: design_system_refactoring_tickets_solved {
  #   type: string
  #   label: "Refactoring Tickets"
  #   sql: ${TABLE}."DESIGN_SYSTEM_REFACTORING_TICKETS_SOLVED" ;;
  # }

  # dimension: design_system_redesign_tickets_solved {
  #   type: string
  #   label: "Redesign Tickets"
  #   sql: ${TABLE}."DESIGN_SYSTEM_REDESIGN_TICKETS_SOLVED" ;;
  # }

  # dimension: total_design_system_refactoring_tickets_per_epic {
  #   type: string
  #   label: "Total Refactoring Tickets"
  #   sql: ${TABLE}."TOTAL_DESIGN_SYSTEM_REFACTORING_TICKETS_PER_EPIC" ;;
  # }

  #   dimension: design_system_refactoring_ticket {
  #   type: number
  #   label: "Refactoring Ticket"
  #   sql: ${TABLE}."DESIGN_SYSTEM_REFACTORING_TICKET" ;;
  # }

  ########################
  # Dimension Custom #####
  ########################

  dimension: epic_link {
    type: string
    sql: ${TABLE}."EPIC_LINK";;
    html: <a href="{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.atlassian.com" height=16 width=16> {{ value }}</a> ;;
    label: "View in Jira"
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

  dimension: epic_issues_closed {
    type: string
    sql: ${TABLE}."EPIC_ARE_ISSUES_CLOSED" ;;
  }

  dimension: epic_label {
    type: string
    sql: ${TABLE}."EPIC_LABEL" ;;
  }

  dimension: issues_label {
    type: string
    sql: ${TABLE}."ISSUES_LABEL" ;;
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
    sql: ${epic_summary} ;;
  }

  measure: distinct_issues {
    type: count_distinct
    sql: CASE WHEN ${issue_type} NOT IN ('Epic') THEN ${issue_id} END;;
    drill_fields: [issue_detail*]
  }

  measure: number_of_open_issues_old {
    type: count

    filters: {
      field: status_category
      value: "-Done"
    }
    drill_fields: [issue_detail*]
  }

  measure: number_of_open_issues {
    type: count_distinct
    sql:  case when ${status_name} = 'Open' and ${issue_type} not in ('Epic') then ${issue_id} end;;
    drill_fields: [issue_detail*]
  }

  measure: number_of_closed_or_ready_to_deploy_issues {
    type: count_distinct
    sql:  case when ${status_name} in ('Closed','Ready to Deploy','Done') and ${issue_type} not in ('Epic') then ${issue_id} end;;
    drill_fields: [issue_detail*]
  }

  measure: number_of_declined_issues {
    type: count_distinct
    sql:  case when ${status_name} = 'Declined' and ${issue_type} not in ('Epic') then ${issue_id} end;;
    drill_fields: [issue_detail*]
  }

  measure: number_of_started_or_completed_issues {
    type: count_distinct
    sql:  case when ${status_name} in ('Closed','Resolved','In Progress','Reopened','Pending Merge','Ready to Deploy','Resolved on Branch','In Review','Done') AND ${issue_type} NOT IN ('Epic') THEN ${issue_id} END;;
    drill_fields: [issue_detail*]
  }

  measure: number_of_ready_to_deploy_issues {
    type: count_distinct
    sql:  case when ${status_name} = 'Ready to Deploy' and ${issue_type} not in ('Epic') then ${issue_id} end;;
    drill_fields: [issue_detail*]
  }

  measure: number_of_closed_issues {
    type: count_distinct
    sql:  case when ${status_name} in ('Closed','Done') and ${issue_type} not in ('Epic') then ${issue_id} end;;
    drill_fields: [issue_detail*]
  }

  measure: issues_ready_to_deploy_rate {
    type: number
    value_format_name: percent_2
    sql:  ${number_of_ready_to_deploy_issues} / nullif(${distinct_issues},0);;
    drill_fields: [issue_detail*]
  }

  measure: issues_closed_rate {
    type: number
    value_format_name: percent_2
    sql:  ${number_of_closed_issues} / nullif(${distinct_issues},0);;
    drill_fields: [issue_detail*]
  }

  measure: number_of_closed_epics {
    type: count_distinct
    sql:  case when ${epic_issues_closed} = 'Closed' then ${epic_summary} end;;
    drill_fields: [issue_detail*]
  }

  measure: epics_completion_rate {
    type: number
    value_format_name: percent_2
    sql:  ${number_of_closed_epics} / nullif(${distinct_epics},0);;
    drill_fields: [issue_detail*]
  }

  measure: issues_completion_rate {
    type: number
    value_format_name: percent_2
    sql:  ${number_of_closed_or_ready_to_deploy_issues} / nullif(${distinct_issues},0);;
    drill_fields: [issue_detail*]
  }

  # measure: figma_first_pass_completed {
  #   type: count_distinct
  #   sql:  case when ${design_system_figma_first_pass} = 'DONE' then ${epic_summary} end;;
  # }

  # measure: documentation_first_pass_completed {
  #   type: count_distinct
  #   sql:  case when ${design_system_documentation_first_pass} = 'DONE' then ${epic_summary} end;;
  # }

  # measure: storybook_first_pass_completed {
  #   type: count_distinct
  #   sql:  case when ${design_system_storybook_first_pass} = 'DONE' then ${epic_summary} end;;
  # }

  #   measure: consolidation_tickets_completed {
  #   type: count_distinct
  #   sql:  case when ${design_system_consolidation_tickets_solved} = 'DONE' then ${epic_summary} end;;
  # }

  # measure: alignment_tickets_completed {
  #   type: count_distinct
  #   sql:  case when ${design_system_alignment_tickets_solved} = 'DONE' then ${epic_summary} end;;
  # }

  # measure: refactoring_tickets_completed {
  #   type: count_distinct
  #   sql:  case when ${design_system_refactoring_tickets_solved} = 'DONE' then ${epic_summary} end;;
  # }

  # measure: redesign_tickets_completed {
  #   type: count_distinct
  #   sql:  case when ${design_system_redesign_tickets_solved} = 'DONE' then ${epic_summary} end;;
  # }

  # measure: sum_refactoring_tickets_per_epic {
  #   type: sum
  #   label: "Sum Total Refactoring Tickets"
  #   sql: ${total_design_system_refactoring_tickets_per_epic} ;;
  # }

  # measure: design_system_figma_first_pass_percent {
  #   type: number
  #   value_format_name: percent_2
  #   label: "Figma First Pass Completion"
  #   sql: ${figma_first_pass_completed} / nullif(${distinct_epics},0);;
  # }

  # measure: design_system_documentation_first_pass_percent {
  #   type: number
  #   value_format_name: percent_2
  #   label: "Documentation First Pass Completion"
  #   sql: ${documentation_first_pass_completed} / nullif(${distinct_epics},0);;
  # }

  # measure: design_system_storybook_first_pass_percent {
  #   type: number
  #   value_format_name: percent_2
  #   label: "Storybook First Pass Completion"
  #   sql: ${storybook_first_pass_completed} / nullif(${distinct_epics},0);;
  # }

  #   measure: design_system_consolidation_percent {
  #   type: number
  #   value_format_name: percent_2
  #   label: "Consolidation ticket Completion"
  #   sql: ${consolidation_tickets_completed} / nullif(${distinct_epics},0);;
  # }

  # measure: design_system_alignment_percent {
  #   type: number
  #   value_format_name: percent_2
  #   label: "Alignment ticket Completion"
  #   sql: ${alignment_tickets_completed} / nullif(${distinct_epics},0);;
  # }

  # measure: design_system_refactoring_percent {
  #   type: number
  #   value_format_name: percent_2
  #   label: "Refactoring ticket Completion"
  #   sql: ${refactoring_tickets_completed} / nullif(${sum_refactoring_tickets_per_epic},0);;
  # }

  # measure: design_system_redesign_percent {
  #   type: number
  #   value_format_name: percent_2
  #   label: "Redesign ticket Completion"
  #   sql: ${redesign_tickets_completed} / nullif(${distinct_epics},0);;
  # }

  # measure: design_system_refactoring_ticket_number {
  #   type: sum
  #   label: "Refactoring tickets Per Epic"
  #   sql: ${design_system_refactoring_ticket};;
  # }

  # measure: design_system_refactoring_tickets_resolved {
  #   type: count_distinct
  #   label: "Refactoring tickets Resolved Per Epic"
  #   sql: case when ${design_system_refactoring_ticket} is not null and ${status_name} = 'Resolved' then ${issue_id} end;;
  # }

  # measure: design_system_refactoring_percent_2 {
  #   type: number
  #   value_format_name: percent_2
  #   label: "Refactoring ticket Completion"
  #   sql: ${design_system_refactoring_tickets_resolved} / nullif(${design_system_refactoring_ticket_number},0);;
  # }

## the following 3 metrics are custom made for Design system team Q3 2021 OKR

  # measure: design_system_figma_first_pass_percent_hardcoded {
  #   type: number
  #   value_format_name: percent_2
  #   label: "Figma First Pass Completion Hardcoded"
  #   sql: ${figma_first_pass_completed} / 43;;
  # }

  # measure: design_system_documentation_first_pass_percent_hardcoded {
  #   type: number
  #   value_format_name: percent_2
  #   label: "Documentation First Pass Completion Hardcoded"
  #   sql: ${documentation_first_pass_completed} / 33;;
  # }

  # measure: design_system_storybook_first_pass_percent_hardcoded {
  #   type: number
  #   value_format_name: percent_2
  #   label: "Storybook First Pass Completion Hardcoded"
  #   sql: ${storybook_first_pass_completed} / 33 ;;
  # }




## custom metrics for Design system dashboard - new one!

## FIGMA
  measure: figma_first_pass_tickets {
    type: count_distinct
    label: "Figma First Pass - Total tickets"
    sql: case when ${issues_label} like '%DES-Figma%' and ${issues_label} like '%DES-First_Pass%' then ${issue_id} end;;
  }

  measure: figma_first_pass_completed_tickets {
    type: count_distinct
    label: "Figma First Pass - Completed tickets"
    sql: case when ${issues_label} like '%DES-Figma%' and ${issues_label} like '%DES-First_Pass%' and ${status_name} = 'Resolved' then ${issue_id} end;;
  }

  measure: figma_first_pass_completion {
    type: number
    value_format_name: percent_2
    label: "Figma First Pass Completion"
    sql: ifnull(${figma_first_pass_completed_tickets} / nullif(${figma_first_pass_tickets},0),0) ;;
  }


### STORYBOOK
  measure: storybook_first_pass_tickets {
    type: count_distinct
    label: "Storybook First Pass - Total tickets"
    sql: case when ${issues_label} like '%DES-Storybook%' and ${issues_label} like '%DES-First_Pass%' then ${issue_id} end;;
  }

  measure: storybook_first_pass_completed_tickets {
    type: count_distinct
    label: "Storybook First Pass - Completed tickets"
    sql: case when ${issues_label} like '%DES-Storybook%' and ${issues_label} like '%DES-First_Pass%' and ${status_name} = 'Resolved' then ${issue_id} end;;
  }

  measure: storybook_first_pass_completion {
    type: number
    value_format_name: percent_2
    label: "Storybook First Pass Completion"
    sql: ifnull(${storybook_first_pass_completed_tickets} / nullif(${storybook_first_pass_tickets},0),0) ;;
  }


### DOCUMENTATION
  measure: documentation_first_pass_tickets {
    type: count_distinct
    label: "Documentation First Pass - Total tickets"
    sql: case when ${issues_label} like '%DES-Documentation%' and ${issues_label} like '%DES-First_Pass%' then ${issue_id} end;;
  }

  measure: documentation_first_pass_completed_tickets {
    type: count_distinct
    label: "Documentation First Pass - Completed tickets"
    sql: case when ${issues_label} like '%DES-Documentation%' and ${issues_label} like '%DES-First_Pass%' and ${status_name} = 'Resolved' then ${issue_id} end;;
  }

  measure: documentation_first_pass_completion {
    type: number
    value_format_name: percent_2
    label: "Documentation First Pass Completion"
    sql: ifnull(${documentation_first_pass_completed_tickets} / nullif(${documentation_first_pass_tickets},0),0) ;;
  }

### REFACTORING
  measure: refactoring_first_pass_tickets {
    type: count_distinct
    label: "Refactoring - Total tickets"
    sql: case when ${issues_label} like '%DES-Refactoring%' then ${issue_id} end;;
  }

  measure: refactoring_first_pass_completed_tickets {
    type: count_distinct
    label: "Refactoring - Completed tickets"
    sql: case when ${issues_label} like '%DES-Refactoring%' and ${status_name} = 'Resolved' then ${issue_id} end;;
  }

  measure: refactoring_first_pass_completion {
    type: number
    value_format_name: percent_2
    label: "Refactoring tickets Completion"
    sql: ifnull(${refactoring_first_pass_completed_tickets} / nullif(${refactoring_first_pass_tickets},0),0) ;;
  }

### CONSOLIDATION
  measure: consolidation_tickets {
    type: count_distinct
    label: "Consolidation - Total tickets"
    sql: case when ${issues_label} like '%DES-Consolidation%' then ${issue_id} end;;
  }

  measure: consolidation_completed_tickets {
    type: count_distinct
    label: "Consolidation - Completed tickets"
    sql: case when ${issues_label} like '%DES-Consolidation%' and ${status_name} = 'Resolved' then ${issue_id} end;;
  }

  measure: consolidation_completion {
    type: number
    value_format_name: percent_2
    label: "Consolidation tickets Completion"
    sql: ifnull(${consolidation_completed_tickets} / nullif(${consolidation_tickets},0),0) ;;
  }

### Implementation
  measure: implementation_tickets {
    type: count_distinct
    label: "Implementation - Total tickets"
    sql: case when ${issues_label} like '%DES-Implementation%' then ${issue_id} end;;
  }

  measure: implementation_completed_tickets {
    type: count_distinct
    label: "Implementation - Completed tickets"
    sql: case when ${issues_label} like '%DES-Implementation%' and ${status_name} = 'Resolved' then ${issue_id} end;;
  }

  measure: implementation_completion {
    type: number
    value_format_name: percent_2
    label: "Implementation tickets Completion"
    sql: ifnull(${implementation_completed_tickets} / nullif(${implementation_tickets},0),0) ;;
  }


  ### TOTAL DESIGN SYSTEM METRICS

  measure: total_completions {
    type: number
    value_format_name: percent_2
    label: "Total Completion"
    sql: (${figma_first_pass_completion} + ${storybook_first_pass_completion} + ${documentation_first_pass_completion} + ${consolidation_completion} + ${implementation_completion} + ${refactoring_first_pass_completion})/6 ;;
  }


}