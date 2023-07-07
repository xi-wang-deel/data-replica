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


  ########################
  # Dimension Custom #####
  ########################

  dimension: epic_link {
    type: string
    sql: ${TABLE}."EPIC_LINK";;
    html: <a href="{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.atlassian.com" height=16 width=16> {{ value }}</a> ;;
    label: "View in Jira"
  }

  dimension: epic_summary_with_link {
    type: string
    sql: ${TABLE}."EPIC_SUMMARY";;
    html: <a href="{{ epic_link._value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.atlassian.com" height=16 width=16> {{ value }}</a> ;;
    label: "Epic Summary & JIRA Link"
  }

  dimension: issue_link {
    type: string
    sql: ${TABLE}."ISSUE_LINK";;
    html: <a href="{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.atlassian.com" height=16 width=16> {{ value }}</a> ;;
    label: "Issues - View in Jira"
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

  dimension: components_health {
    type: string
    sql: ${TABLE}."COMPONENTS_HEALTH" ;;
    html: {% if value == 'Healthy'%}
    <b style="color:MediumSeaGreen;"> ✅ Healthy <b>
    {% elsif value == 'Needs work' %}
    <b style="color:Orange;"> ⏳ Needs work <b>
    {% else %}
    <b style="color:Tomato;"> ❌  Not Healthy<b>
    {% endif %}
    ;;
  }

  dimension: des_figma {
    type: string
    label: "DES Figma"
    sql: ${TABLE}."DES_FIGMA_STATUS" ;;
    html: {% if value == 'Done'%}
    <b style="color:MediumSeaGreen;">✅ Done <b>
    {% else %}
    <b style="color:Tomato;"> ❌ Not Done<b>
    {% endif %}
    ;;
  }

  dimension: des_deel_ui {
    type: string
    label: "DES Deel UI"
    sql: ${TABLE}."DES_DEEL_UI_STATUS" ;;
    html: {% if value == 'Done'%}
    <b style="color:MediumSeaGreen;">✅ Done <b>
    {% else %}
    <b style="color:Tomato;"> ❌ Not Done<b>
    {% endif %}
    ;;
  }

  dimension: des_documentation {
    type: string
    label: "DES Documentation"
    sql: ${TABLE}."DES_DOCUMENTATION_STATUS" ;;
    html: {% if value == 'Done'%}
    <b style="color:MediumSeaGreen;">✅ Done <b>
    {% else %}
    <b style="color:Tomato;"> ❌ Not Done<b>
    {% endif %}
    ;;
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
    sql:  case when ${status_name} in ('Closed','Ready to Deploy','Done', 'Pending Merge') and ${issue_type} not in ('Epic') then ${issue_id} end;;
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



## custom metrics for Design system dashboard

## FIGMA tickets
  measure: figma_first_pass_tickets {
    type: count_distinct
    label: "Figma First Pass - Total tickets"
    sql: case when ${issues_label} like '%DES-Figma%' and ${issues_label} like '%DES-First_Pass%' then ${issue_id} end;;
  }

  measure: figma_first_pass_completed_tickets {
    type: count_distinct
    label: "Figma First Pass - Completed tickets"
    sql: case when ${issues_label} like '%DES-Figma%' and ${issues_label} like '%DES-First_Pass%' and ${status_name} in ('Resolved','Closed') then ${issue_id} end;;
  }

  measure: figma_first_pass_completion {
    type: number
    value_format_name: percent_2
    label: "Figma First Pass Completion"
    sql: ifnull(${figma_first_pass_completed_tickets} / nullif(${figma_first_pass_tickets},0),0) ;;
  }

## FIGMA epics
  measure: figma_first_pass_epics {
    type: count_distinct
    label: "Figma First Pass Epics - Total"
    sql: case when ${issues_label} like '%DES-Figma%' and ${issues_label} like '%DES-First_Pass%' then ${epic_issue_id} end;;
  }

  measure: figma_first_pass_completed_epics {
    type: count_distinct
    label: "Figma First Pass Epics - Completed"
    sql: case when ${issues_label} like '%DES-Figma%' and ${issues_label} like '%DES-First_Pass%' and ${status_name} in ('Resolved','Closed') then ${epic_issue_id} end;;
  }

  measure: figma_first_pass_completion_epics {
    type: number
    value_format_name: percent_2
    label: "Figma First Pass Epics - Completion"
    sql: ifnull(${figma_first_pass_completed_epics} / nullif(${figma_first_pass_epics},0),0) ;;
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
    sql: case when ${issues_label} like '%DES-Storybook%' and ${issues_label} like '%DES-First_Pass%' and ${status_name} in ('Resolved','Closed') then ${issue_id} end;;
  }

  measure: storybook_first_pass_completion {
    type: number
    value_format_name: percent_2
    label: "Storybook First Pass Completion"
    sql: ifnull(${storybook_first_pass_completed_tickets} / nullif(${storybook_first_pass_tickets},0),0) ;;
  }

### STORYBOOK Epics
  measure: storybook_first_pass_epics {
    type: count_distinct
    label: "Storybook First Pass Epics - Total"
    sql: case when ${issues_label} like '%DES-Storybook%' and ${issues_label} like '%DES-First_Pass%' then ${epic_issue_id} end;;
  }

  measure: storybook_first_pass_completed_epics {
    type: count_distinct
    label: "Storybook First Pass Epics - Completed"
    sql: case when ${issues_label} like '%DES-Storybook%' and ${issues_label} like '%DES-First_Pass%' and ${status_name} in ('Resolved','Closed') then ${epic_issue_id} end;;
  }

  measure: storybook_first_pass_completion_epics {
    type: number
    value_format_name: percent_2
    label: "Storybook First Pass Epics - Completion"
    sql: ifnull(${storybook_first_pass_completed_epics} / nullif(${storybook_first_pass_epics},0),0) ;;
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
    sql: case when ${issues_label} like '%DES-Documentation%' and ${issues_label} like '%DES-First_Pass%' and ${status_name} in ('Resolved','Closed') then ${issue_id} end;;
  }

  measure: documentation_first_pass_completion {
    type: number
    value_format_name: percent_2
    label: "Documentation First Pass Completion"
    sql: ifnull(${documentation_first_pass_completed_tickets} / nullif(${documentation_first_pass_tickets},0),0) ;;
  }

### DOCUMENTATION Epics
  measure: documentation_first_pass_epics {
    type: count_distinct
    label: "Documentation First Pass Epics - Total"
    sql: case when ${issues_label} like '%DES-Documentation%' and ${issues_label} like '%DES-First_Pass%' then ${epic_issue_id} end;;
  }

  measure: documentation_first_pass_completed_epics {
    type: count_distinct
    label: "Documentation First Pass Epics - Completed"
    sql: case when ${issues_label} like '%DES-Documentation%' and ${issues_label} like '%DES-First_Pass%' and ${status_name} in ('Resolved','Closed') then ${epic_issue_id} end;;
  }

  measure: documentation_first_pass_completion_epics {
    type: number
    value_format_name: percent_2
    label: "Documentation First Pass Epics - Completion"
    sql: ifnull(${documentation_first_pass_completed_epics} / nullif(${documentation_first_pass_epics},0),0) ;;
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
    sql: case when ${issues_label} like '%DES-Refactoring%' and ${status_name} in ('Resolved','Closed') then ${issue_id} end;;
  }

  measure: refactoring_first_pass_completion {
    type: number
    value_format_name: percent_2
    label: "Refactoring tickets Completion"
    sql: ifnull(${refactoring_first_pass_completed_tickets} / nullif(${refactoring_first_pass_tickets},0),0) ;;
  }

### REFACTORING Epics
  measure: refactoring_first_pass_epics {
    type: count_distinct
    label: "Refactoring Epics - Total "
    sql: case when ${issues_label} like '%DES-Refactoring%' then ${epic_issue_id} end;;
  }

  measure: refactoring_first_pass_completed_epics {
    type: count_distinct
    label: "Refactoring Epics - Completed"
    sql: case when ${issues_label} like '%DES-Refactoring%' and ${status_name} in ('Resolved','Closed') then ${epic_issue_id} end;;
  }

  measure: refactoring_first_pass_completion_epics {
    type: number
    value_format_name: percent_2
    label: "Refactoring Epics - Completion"
    sql: ifnull(${refactoring_first_pass_completed_epics} / nullif(${refactoring_first_pass_epics},0),0) ;;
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
    sql: case when ${issues_label} like '%DES-Consolidation%' and ${status_name} in ('Resolved','Closed') then ${issue_id} end;;
  }

  measure: consolidation_completion {
    type: number
    value_format_name: percent_2
    label: "Consolidation tickets Completion"
    sql: ifnull(${consolidation_completed_tickets} / nullif(${consolidation_tickets},0),0) ;;
  }

### CONSOLIDATION Epics
  measure: consolidation_epics {
    type: count_distinct
    label: "Consolidation Epics - Total"
    sql: case when ${issues_label} like '%DES-Consolidation%' then ${epic_issue_id} end;;
  }

  measure: consolidation_completed_epics {
    type: count_distinct
    label: "Consolidation Epics - Completed"
    sql: case when ${issues_label} like '%DES-Consolidation%' and ${status_name} in ('Resolved','Closed') then ${epic_issue_id} end;;
  }

  measure: consolidation_completion_epics {
    type: number
    value_format_name: percent_2
    label: "Consolidation Epics - Completion"
    sql: ifnull(${consolidation_completed_epics} / nullif(${consolidation_epics},0),0) ;;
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
    sql: case when ${issues_label} like '%DES-Implementation%' and ${status_name} in ('Resolved','Closed') then ${issue_id} end;;
  }

  measure: implementation_completion {
    type: number
    value_format_name: percent_2
    label: "Implementation tickets Completion"
    sql: ifnull(${implementation_completed_tickets} / nullif(${implementation_tickets},0),0) ;;
  }

    measure: implementation_completion_target_5 {
    type: number
    value_format_name: percent_0
    label: "Implementation tickets Completion - Target 5"
    sql: ifnull(${implementation_completed_tickets} / 5,0) ;;
  }

#### Health metrics - Epic level
  measure: count_total_component_health_epics {
    type: count_distinct
    label: "Health - Count Total Health Epics"
    sql: case when ${components_health} is not null then ${epic_issue_id} end;;
  }

  measure: count_healthy_component_epics {
    type: count_distinct
    label: "Health - Count Healthy Component Epics"
    sql: case when ${components_health} = 'Healthy' then ${epic_issue_id} end;;
  }

  measure: healthy_component_ratio {
    type: number
    value_format_name: percent_0
    label: "Health - Healthy Components Ratio"
    sql: ifnull(${count_healthy_component_epics} / nullif(${count_total_component_health_epics},0),0) ;;
  }


#### DES Design - Ticket level

  measure: des_design_tickets {
    type: count_distinct
    label: "DES Design - Total tickets"
    sql: case when ${issues_label} like '%DES-Design%' then ${issue_id} end;;
  }

  measure: des_design_completed_tickets {
    type: count_distinct
    label: "DES Design - Completed tickets"
    sql: case when ${issues_label} like '%DES-Design%' and ${status_name} in ('Resolved','Closed') then ${issue_id} end;;
  }

  measure: des_design_completion {
    type: number
    value_format_name: percent_2
    label: "DES Design - Tickets completion"
    sql: ifnull(${des_design_completed_tickets} / nullif(${des_design_tickets},0),0) ;;
  }

#### DES Development - Ticket level

  measure: des_development_tickets {
    type: count_distinct
    label: "DES Development - Total tickets"
    sql: case when ${issues_label} like '%DES-Development%' then ${issue_id} end;;
  }

  measure: des_development_completed_tickets {
    type: count_distinct
    label: "DES Development - Completed tickets"
    sql: case when ${issues_label} like '%DES-Development%' and ${status_name} in ('Resolved','Closed') then ${issue_id} end;;
  }

  measure: des_development_completion {
    type: number
    value_format_name: percent_2
    label: "DES Development - Tickets completion"
    sql: ifnull(${des_development_completed_tickets} / nullif(${des_development_tickets},0),0) ;;
  }

#### DES Refactoring - Ticket level

  measure: des_refactoring_tickets {
    type: count_distinct
    label: "DES Refactoring - Total tickets"
    sql: case when ${issues_label} like '%DES-Refactoring%' then ${issue_id} end;;
  }

  measure: des_refactoring_completed_tickets {
    type: count_distinct
    label: "DES Refactoring - Completed tickets"
    sql: case when ${issues_label} like '%DES-Refactoring%' and ${status_name} in ('Resolved','Closed') then ${issue_id} end;;
  }

  measure: des_refactoring_completion {
    type: number
    value_format_name: percent_2
    label: "DES Refactoring - Tickets completion"
    sql: ifnull(${des_refactoring_completed_tickets} / nullif(${des_refactoring_tickets},0),0) ;;
  }

#### DES Figma Refactoring - Ticket level

  measure: des_figma_refactoring_tickets {
    type: count_distinct
    label: "DES Figma Refactoring - Total tickets"
    sql: case when ${issues_label} like '%DES-Figma-Refactor%' then ${issue_id} end;;
  }

  measure: des_figma_refactoring_completed_tickets {
    type: count_distinct
    label: "DES Figma Refactoring - Completed tickets"
    sql: case when ${issues_label} like '%DES-Figma-Refactor%' and ${status_name} in ('Resolved','Closed') then ${issue_id} end;;
  }

  measure: des_figma_refactoring_completion {
    type: number
    value_format_name: percent_2
    label: "DES Figma Refactoring - Tickets completion"
    sql: ifnull(${des_figma_refactoring_completed_tickets} / nullif(${des_figma_refactoring_tickets},0),0) ;;
  }

#### DES Figma Restructure - Ticket level

  measure: des_figma_restructure_tickets {
    type: count_distinct
    label: "DES Figma Restructure - Total tickets"
    sql: case when ${issues_label} like '%DES-Figma-Restructure%' then ${issue_id} end;;
  }

  measure: des_figma_restructure_completed_tickets {
    type: count_distinct
    label: "DES Figma Restructure - Completed tickets"
    sql: case when ${issues_label} like '%DES-Figma-Restructure%' and ${status_name} in ('Resolved','Closed') then ${issue_id} end;;
  }

  measure: des_figma_restructure_completion {
    type: number
    value_format_name: percent_2
    label: "DES Figma Restructure - Tickets completion"
    sql: ifnull(${des_figma_restructure_completed_tickets} / nullif(${des_figma_restructure_tickets},0),0) ;;
  }

  ### TOTAL DESIGN SYSTEM METRICS

  measure: total_completions {
    type: number
    value_format_name: percent_2
    label: "Total Completion"
    sql: (${figma_first_pass_completion} + ${storybook_first_pass_completion} + ${documentation_first_pass_completion} + ${implementation_completion})/4 ;;
  }


}
