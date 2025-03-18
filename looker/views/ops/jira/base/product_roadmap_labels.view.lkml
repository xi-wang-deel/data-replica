view: product_roadmap_labels {
  sql_table_name:
    -- if dev -- dev_analytics.jira.jira_roadmap
    -- if prod -- analytics.jira.jira_roadmap
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:12/14/23;;
## Updated date:12/14/23;;
## Description:'Custom Table for Product team showing JIRA Issues containing a Product Roadmap label (i.e: q4_2023) with their EPICs. The table only shows records since 2022-12-01';;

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


  dimension: issue_id {
    type: number
    sql: ${TABLE}.issue_id ;;
    description: "Is the Database Unique Identifier for each JIRA Issue."
  }

  dimension_group: created_at {
    type: time
    sql: ${TABLE}.created_at ;;
    description: "This dimension represents the timestamp when an issue was created. It provides information about the exact date and time an issue was initially reported or registered within the system. The dimension offers various timeframes for analysis, from raw timestamp to higher-level time units like hour, day, week, month, quarter, and year. This information is valuable for understanding the distribution of issue creation over different time intervals and identifying any patterns or trends over time."
  }

  dimension: issue_key {
    type: string
    sql: ${TABLE}.issue_key ;;
    description: "Issue key as display name inside JIRA UI."
  }

  dimension: issue_summary {
    type: string
    sql: ${TABLE}.issue_summary ;;
    description: "Issue summary description."
  }

  dimension: issue_description {
    type: string
    sql: ${TABLE}.issue_description ;;
    description: "Issue summary describing the problem."

  }

  dimension: resolution {
    type: string
    sql: ${TABLE}.resolution ;;
    description: "Resolution type when closing the issue."
  }

  dimension_group: resolved_at {
    type: time
    sql: ${TABLE}.resolved_at ;;
    description: "Timestamp for resolution time."
  }

  dimension: due_date {
    type: date
    sql: ${TABLE}.epic_due_date ;;
    description: "Timestamp for Epic due date."
  }

  dimension: ticket_start_date {
    type: date
    sql: ${TABLE}.epic_start_date ;;
    description: "Epic Start Date"
  }

  dimension: project_key {
    type: string
    sql: ${TABLE}.project_key ;;
    description: "The key of the project."
  }

  dimension: project_name {
    type: string
    sql: ${TABLE}.project_name ;;
    description: "The name of the project."
  }

  dimension: project_category {
    type: string
    sql: ${TABLE}.project_category ;;
    description: "The name of the project category. Required on create, optional on update."
  }

  dimension: assignee_name {
    type: string
    sql: ${TABLE}.assignee_name ;;
    description: "User Name assigned in JIRA."
  }

  dimension: epic_description {
    type: string
    sql: ${TABLE}.epic_description ;;
    description: "Description which belongs to the epic ticket"
  }

  dimension: epic_assignee_name {
    type: string
    sql: ${TABLE}.epic_assignee_name ;;
    description: "Name of the epic assignee"
  }



  dimension: lead_name {
    type: string
    sql: ${TABLE}.lead_name ;;
    description: "User Name assigned in JIRA."
  }

  dimension: is_user_group_dev {
    type: string
    sql: ${TABLE}.is_user_group_dev;;
    description: "Indicates if user is in DEV user group"
  }

  dimension: priority {
    type: string
    sql: ${TABLE}.priority ;;
    description: "Issue priority type."
  }

  dimension: status_category {
    type: string
    sql: ${TABLE}.status_category ;;
    description: "The category ID assigned to the status."
  }

  dimension: label_tag {
    type: string
    sql: ${TABLE}.label_tag ;;
    description: "Service Desk:  Array with all Labels -
    Source: JIRA  - labels aggregated in an array in issue_multiselect_history -
    Business Owner: ."

  }

  dimension: status_name {
    type: string
    sql: ${TABLE}.status_name ;;
    description: "The name of the status."
  }

  dimension: issue_type {
    type: string
    sql: ${TABLE}.issue_type ;;
    description: "Issue type assigned to the issue."
  }

  dimension: created_date_category {
    type: string
    sql: ${TABLE}.created_date_category ;;
    description: "Custom category that classifies an issue by: Creation Date for the last 30days or 30 days +."
  }

  dimension: bug_discovered_on {
    type: string
    sql: ${TABLE}.bug_discovered_on ;;
    description: "Service Desk: Bug Discovered On -
    label: Bug Discovered On: Indicates the environment where the bug was found -
    Source: JIRA  -customfield_10079 -
    Business Owner: ."

  }

  dimension: epic_name {
    type: string
    sql: ${TABLE}.epic_name ;;
    description: "Service Desk:  Combination of Epic Issue Name + Customization to retrieve gaps in JIRA proper usage -
    Source: JIRA  - Many -
    Business Owner: ."

  }

  dimension: epic_issue_id {
    type: number
    sql: ${TABLE}.epic_issue_id ;;
    description: "Service Desk:  Combination of Epic Issue ID + Customization to retrieve gaps in JIRA proper usage -
    Source: JIRA  - Many -
    Business Owner: ."

  }

  dimension: has_code_changes {
    type: number
    sql: ${TABLE}.has_code_changes ;;
    description: "Service Desk: True if it has a github commit/merge linked to the JIRA Issue -
    label: Has Code Changes? -
    Source: JIRA  -customfield_10000 -
    Business Owner: ."

  }

  dimension: issue_category {
    type: string
    sql: ${TABLE}.issue_category ;;
    description: "Service Desk: Issue Category -
    label: Issue Category -
    Source: JIRA  -customfield_10080-
    Business Owner: ."

  }

  dimension: team_handling {
    type: string
    sql: ${TABLE}.team_handling ;;
    description: "Service Desk:  Team Handling the Issue -
    Source: JIRA  -Team Handling field -
    Business Owner: ."

  }

  dimension: story_points {
    type: number
    sql: ${TABLE}.story_points ;;
    description: "Service Desk: Issue Story Points -
    label: Issue Story Points -
    Source: JIRA  -customfield_10026-
    Business Owner: ."

  }

  dimension: was_escalated {
    type: string
    sql: ${TABLE}.was_escalated ;;
    description: "True if ticket was escalated"
  }

  dimension: times_reopened {
    type: number
    sql: ${TABLE}.times_reopened ;;
    description: "Service Desk:  Indicates the number of times an Issue was  in Status Reopened -
    Source: JIRA  -int_jira_deel_changelogs_fields -
    Business Owner: ."

  }

  dimension_group: first_assigned_at {
    type: time
    sql: ${TABLE}.first_assigned_at ;;
    description: "Service Desk: First event where field_id = 'Assignee' -
    Source: JIRA  -assignee field first update from issue_field_history_fields -
    Business Owner: ."
  }

  dimension: hours_to_resolution {
    type: number
    sql: ${TABLE}.hours_to_resolution ;;
    description: "Custom calculation for resolved issues: hours between creation until resolved."

  }

  dimension: product_bug_type {
    type: string
    sql: ${TABLE}.product_bug_type ;;
    description: "Service Desk:  Custom field to determine deprecated product bug type -
    Source: JIRA  - Many -
    Business Owner: ."

  }

  dimension: production_bug {
    type: string
    sql: ${TABLE}.production_bug ;;
    description: "Service Desk:  Custom field to determine deprecated product bug type -
    Source: JIRA  - Many -
    Business Owner: ."

  }

  dimension: issue_link {
    type: string
    sql: ${TABLE}.issue_link;;
    html: <a href="{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.atlassian.com" height=16 width=16> {{ value }}</a> ;;
    label: "Issues - View in Jira"
  }

  dimension: epic_summary {
    type: string
    sql: ${TABLE}.epic_summary ;;
    description: "Issue summary description."

  }

  dimension: desired_epic {
    type: string
    sql: ${TABLE}.epic_name_needed;;
    description: "Service Desk:  Combination of Epic Issue Name + Customization to retrieve gaps in JIRA proper usage -
    Source: JIRA  - Many -
    Business Owner: ."

  }

  dimension: epic_project_name {
    type: string
    sql: CASE WHEN ${TABLE}.epic_project_name = 'Home' THEN 'Onboarding & Platform' ELSE ${TABLE}.epic_project_name END;;
    description: "The name of the project."

  }

  dimension: epic_link {
    type: string
    sql: ${TABLE}.epic_link;;
    html: <a href="{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.atlassian.com" height=16 width=16> {{ value }}</a> ;;
    label: "View Epic in Jira"
  }

  dimension: epic_summary_with_link {
    type: string
    sql: ${TABLE}.epic_summary;;
    html: <a href="{{ epic_link._value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.atlassian.com" height=16 width=16> {{ value }}</a> ;;
    label: "Epic Summary & JIRA Link"
  }

  dimension: epic_priority {
    type: string
    sql: ${TABLE}.epic_priority;;
    description: "Issue priority type."

  }

  dimension: epic_status {
    type: string
    sql: ${TABLE}.epic_status;;
    description: "The name of the status."

  }

  dimension: epic_label_tag {
    type: string
    sql: ${TABLE}.epic_label_tag ;;
    description: "Service Desk:  Array with all Labels -
    Source: JIRA  - labels aggregated in an array in issue_multiselect_history -
    Business Owner: ."

  }

  dimension: epic_impact_field {
    type: string
    sql: ${TABLE}.epic_impact_field ;;
    description: "Service Desk: Impact Field -
    label: Impact Field -
    Source: JIRA  -customfield_10393 -
    Business Owner: ."

  }

  dimension: epic_ticket_size {
    type: string
    sql: ${TABLE}.epic_ticket_size ;;
    description: "Service Desk: Ticket Size -
    label: Ticket Size -
    Source: JIRA  -customfield_10390 -
    Business Owner: ."
  }

  dimension: epic_target_kpi {
    type: string
    sql: ${TABLE}.epic_target_kpi ;;
    description: "Service Desk: Target KPI -
    label: Target KPI -
    Source: JIRA  -customfield_10391 -
    Business Owner: ."

  }

  dimension: epic_issues_closed {
    type: string
    sql: ${TABLE}.epic_are_issues_closed ;;
    description: "Flags if all epics issues are closed"

  }

  dimension: epic_label {
    type: string
    sql: ${TABLE}.epic_label ;;
    description: "Service Desk:  Array with all Labels -
    Source: JIRA  - labels aggregated in an array in issue_multiselect_history -
    Business Owner: ."

  }

  dimension: issues_label {
    type: string
    sql: ${TABLE}.issues_label ;;
    description: "Service Desk:  Array with all Labels -
    Source: JIRA  - labels aggregated in an array in issue_multiselect_history -
    Business Owner: ."
  }

  dimension: initiative_issue_id {
    type: string
    sql: ${TABLE}.initiative_issue_id ;;
    description: "Issue ID of the initiative of this issue"
  }

  dimension: initiative_issue_key {
    type: string
    sql: ${TABLE}.initiative_issue_key ;;
    description: "Issue Key of the initiative of this issue"
  }

  dimension: initiative_assignee_name {
    type: string
    sql: ${TABLE}.initiative_assignee_name ;;
    description: "Assignee of the initiative of this issue"
  }

  dimension: initiative_summary {
    type: string
    sql: ${TABLE}.initiative_summary ;;
    description: "Summary of the initiative of this issue"
  }

  dimension: initiative_description {
    type: string
    sql: ${TABLE}.initiative_description ;;
    description: "Description of the initiative of this issue"
  }

  dimension: initiative_link {
    label: "View Initiative in Jira"
    type: string
    sql: ${TABLE}.initiative_link ;;
    html: <a href="{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.atlassian.com" height=16 width=16> {{ value }}</a> ;;
  }

  dimension: components_health {
    type: string
    sql: ${TABLE}.components_health ;;
    html: {% if value == 'Healthy'%}
    <b style="color:MediumSeaGreen;"> ✅ Healthy <b>
    {% elsif value == 'Needs work' %}
    <b style="color:Orange;"> ⏳ Needs work <b>
    {% else %}
    <b style="color:Tomato;"> ❌  Not Healthy<b>
    {% endif %}
    ;;
    description: "Service Desk: Components Health -
    label: Components Health  -
    Source: JIRA  -customfield_12384-
    Business Owner: ."

  }

  dimension: des_figma {
    type: string
    label: "DES Figma"
    sql: ${TABLE}.des_figma_status ;;
    html: {% if value == 'Done'%}
    <b style="color:MediumSeaGreen;">✅ Done <b>
    {% else %}
    <b style="color:Tomato;"> ❌ Not Done<b>
    {% endif %}
    ;;
    description: "Service Desk: Figma Status -
    label: Figma Status  -
    Source: JIRA  -customfield_12452-
    Business Owner: ."

  }

  dimension: des_deel_ui {
    type: string
    label: "DES Deel UI"
    sql: ${TABLE}.des_deel_ui_status ;;
    html: {% if value == 'Done'%}
    <b style="color:MediumSeaGreen;">✅ Done <b>
    {% else %}
    <b style="color:Tomato;"> ❌ Not Done<b>
    {% endif %}
    ;;
    description: "Service Desk: Figma UI Status -
    label: Figma UI Status  -
    Source: JIRA  -customfield_12453-
    Business Owner: ."

  }

  dimension: des_documentation {
    type: string
    label: "DES Documentation"
    sql: ${TABLE}.des_documentation_status ;;
    html: {% if value == 'Done'%}
    <b style="color:MediumSeaGreen;">✅ Done <b>
    {% else %}
    <b style="color:Tomato;"> ❌ Not Done<b>
    {% endif %}
    ;;
    description: "Service Desk: Figma Documentation Status -
    label: Figma Documentation Status  -
    Source: JIRA  -customfield_12454-
    Business Owner: ."

  }

    dimension: customfield_10890_documentation_gtm {
    label: "Documentation GTM"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.customfield_10890_documentation_gtm;;
    description: "GTM Project: Documentation GTM -
                  label: Documentation GTM
                  Source: JIRA customfield_10890 &  customfield_11177-
                  Business Owner: Ivan Ivanko."
  }

#}


}
