view: fact_jira_issues {
    sql_table_name: "DBT_JIRA"."FACT_JIRA_ISSUES"

      ;;

  dimension_group: created_day{
    type: time
    timeframes: [
      raw,
      time,
      hour,
      hour_of_day,
      date,
      day_of_week,
      week,
      month,
      quarter,
      year
    ]
    #convert_tz: no
    #datatype: date
    sql: ${TABLE}."CREATED_AT" ;;
    description: "Issue Creation"
  }

dimension_group: sla_start_timer{
  type: time
  timeframes: [
    raw,
    time,
    hour,
    hour_of_day,
    date,
    week,
    month,
    quarter,
    year
  ]
  #convert_tz: no
  #datatype: date
  sql: ${TABLE}."SLA_STARTING_TIMER" ;;
  description: "Considers latest Creation/Reopening Date to start timing SLA Calculation"
}

  dimension: sla_start_timer_category {
    type: string
    sql: ${TABLE}."SLA_STARTING_TIMER_CATEGORY" ;;
    description: "SLA Start Date for the last 30days or 30 days +"
  }


 dimension_group: first_response_time{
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
   #convert_tz: no
   #datatype: date
   sql: ${TABLE}."FIRST_RESPONSE_TIME" ;;
   description: "First Response in Ticket used for FRT SLA Calculation"
 }

  dimension_group: first_assigned {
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
    #convert_tz: no
    #datatype: date
    sql: ${TABLE}."FIRST_ASSIGNED_AT" ;;
    description: "Issue First time Assigned Timestamp"
  }

  dimension_group: resolution_day{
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
    #convert_tz: no
    #datatype: date
    sql: ${TABLE}."RESOLVED_AT" ;;
    description: "Issue Resolution Timestamp"
  }

  dimension_group: due_date{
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
    #convert_tz: no
    #datatype: date
    sql: ${TABLE}."DUE_DATE" ;;
    description: "Issue Due Date Timestamp"
  }

    dimension: id {
      type: number
      primary_key: yes
      sql: ${TABLE}."ISSUE_ID" ;;
      description: "JIRA Issue Identifier"
    }


 dimension: issue_project_key {
   type: string
   sql: ${TABLE}."PROJECT_KEY" ;;
  description: "JIRA Project Key Identifier"
 }


  dimension: jira_issue_link {
    type: string
    sql: ${TABLE}."ISSUE_KEY"  ;;
      html: <a href="http://letsdeel.atlassian.net/browse/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.atlassian.com" height=16 width=16> {{ value }}</a> ;;
      label: "View in Jira"
    description: "JIRA Issue Hyperlink"
  }

  dimension: jira_epic_link {
    type: string
    sql: ${TABLE}."EPIC_KEY"  ;;
      html: <a href="http://letsdeel.atlassian.net/browse/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.atlassian.com" height=16 width=16> {{ value }}</a> ;;
      label: "View EPIC in Jira"
    description: "JIRA Epic Hyperlink"
  }

  dimension: issue_key {
    type: string
    sql: ${TABLE}."ISSUE_KEY"  ;;
    description: "Issue Key identifier in Jira"
  }

  dimension: fincrime_type_of_review_requested {
    type: string
    sql: ${TABLE}."FINCRIME_TYPE_OF_REVIEW_REQUESTED"  ;;
    description: "Categorical field which indicates the type of fincrime review requested on a ticket"
  }

    dimension: fincrime_type_of_fraud_incident {
    type: string
    sql: ${TABLE}."FINCRIME_TYPE_OF_FRAUD_INCIDENT"  ;;
    description: "Categorical field which indicates the type of fincrime fraud incident on a ticket"
  }

  dimension: fincrime_accounts_count {
    type: number
    sql: ${TABLE}."FINCRIME_ACCOUNTS_COUNT"  ;;
    description: "Numerical field which indicates the number of accounts being reviewed in the ticket"
  }

  dimension: team_name {
      type: string
      sql: ${TABLE}."PROJECT_NAME" ;;
      description: "Indicates Team/Project Name"
    }

  dimension: label_tag {
    type: string
    sql: array_to_string(${TABLE}."LABELS_ARRAY", ', ') ;;
    description: "Label tag"
  }

  dimension: priority {
      type: string
      sql: ${TABLE}."PRIORITY" ;;
      description: "Urgent, high, medium, low or no priority"
      group_label: "Priority dimensions"
  }

  dimension: priority_order {
      type: string
      sql: ${TABLE}."PRIORITY_ORDER" ;;
      description: "1) Urgent, 2) High, 3) Medium, 4) Low, 5) No priority"
      group_label: "Priority dimensions"
  }

  measure: max_priority_order {
    type: string
    sql: min(${TABLE}."PRIORITY_ORDER");;
    group_label: "Priority metrics"
  }

  measure: avg_priority_order {
    type: average
    value_format: "0.0"
    sql: split_part(${TABLE}."PRIORITY_ORDER", ')', 1)::number;;
    group_label: "Priority metrics"
  }

  dimension: project_category {
    type: string
    sql: ${TABLE}."PROJECT_CATEGORY" ;;
    description: "If project is related to product."
  }

  dimension: status_category {
    type: string
    sql: ${TABLE}."STATUS_CATEGORY" ;;
    description: "To Do, In Progress, Done."
  }

  dimension: status_sop_category {
    type: string
    sql:
        case
            when ${status_name} in ('New', 'In Progress') then 'In Progress'
            when ${status_name} in ('Pending Another Team', 'Pending External Party') then 'Another Team'
            when ${status_name} in ('Pending Requestor', 'Pending Customer') then 'Pending Requestor/Client'
            end ;;
    description: "In Progress (New + In progress), Another Team (Pending Another Team + Pending External Party), Pending Requestor/Client ( Pending Requestor + Pending Customer) ."
  }

  dimension: epic_name {
    type: string
    sql: ${TABLE}."EPIC_NAME" ;;
    description: "Epic Issue name"
  }

  dimension: epic_key {
    type: string
    sql: ${TABLE}."EPIC_KEY" ;;
    description: "Epic key"
  }

  dimension: top_epic_name {
    type: string
    sql: ${TABLE}."TOP_EPIC_NAME" ;;
    description: "Top epic name"
  }

   dimension: top_epic_key {
    type: string
    sql: ${TABLE}."TOP_EPIC_KEY" ;;
    description: "Top epic key"
  }

   dimension: top_epic_issue_id {
    type: string
    sql: ${TABLE}."TOP_EPIC_ISSUE_ID" ;;
    description: "Top epic issue id"
  }

  dimension: epic_issue_id {
    type: string
    sql: ${TABLE}."EPIC_ISSUE_ID" ;;
    description: "Epic / task issue id"
  }

  dimension: team_handling {
    type: string
    sql: coalesce(${TABLE}."OSHD_TEAM_HANDLING",${TABLE}."TEAM_HANDLING") ;;
    description: "Team Handling the Request"
  }

  dimension: team_handling_group {
    type: string
    sql: case
          when ${team_handling} in ('Contract Team', 'Contracts Extra Team', 'EOR Team', 'Global Payroll', 'Growth Team', 'HRIS Team', 'Infra', 'Integrations Team', 'Onboarding Team', 'Platform Team', 'Payments Team', 'Payroll Team', 'Sorted Team', 'Payments Engineering Team') then 'Engineering'
          when ${team_handling} in ('Technical Operations', 'Technical Operations Team') then 'Technical Operations'
          else 'Group Undefined'
        end
    ;;
    description: "Team group handling the request"
  }

  dimension: status_name {
    type: string
    sql: ${TABLE}."STATUS_NAME" ;;
    description: "Open, Escalated, Backlog, To Do, In Progress, Others."
  }

  dimension: issue_type {
    type: string
    sql: ${TABLE}."ISSUE_TYPE" ;;
    description: "Task, Epic, Story, Bug, Others."
  }

  dimension: resolution_comment {
    type: string
    sql: ${TABLE}."RESOLUTION" ;;
    description: "Comment on resolution"
  }

  dimension: assignee {
    type: string
    sql: ${TABLE}."ASSIGNEE_NAME" ;;
    description: "Person Assigned."
  }

  dimension: assignee_email {
    type: string
    sql: substring(${TABLE}."ASSIGNEE_EMAIL", 0, position('@' in ${TABLE}."ASSIGNEE_EMAIL") - 1) || '@deel.com' ;;
    description: "Assignee Email."
  }

  dimension: team_lead {
    type: string
    sql: ${TABLE}."LEAD_NAME" ;;
    description: "Assignee Lead."
  }

  dimension: project_name {
    type: string
    sql: ${TABLE}."PROJECT_NAME" ;;
    description: "Project Name defined in JIRA."
  }

  dimension: issue_type_is_task {
    type: yesno
    sql: ${TABLE}."ISSUE_TYPE" = 'Task' ;;
    description: "Filter Tasks Issue Type."
  }

  dimension: issue_type_is_bug {
    type: yesno
    sql: ${TABLE}."ISSUE_TYPE" = 'Bug' ;;
    description: "Filter Bug Issue Type."
  }

  dimension: issue_type_is_task_subtask {
    type: yesno
    sql: ${TABLE}."ISSUE_TYPE" in ('Task', 'Subtask');;
    description: "Filter Tasks&Subtasks Issue Type."
  }

  dimension: issue_category {
    type: string
    sql: ${TABLE}."ISSUE_CATEGORY";;
    description: "Issue Category defined in JIRA."
  }

  dimension: issue_description {
    type: string
    sql: ${TABLE}."ISSUE_DESCRIPTION";;
    description: "Issue description"
  }

  dimension: issue_summary {
    type: string
    sql: ${TABLE}."ISSUE_SUMMARY";;
    description: "Issue Summary"
  }

  dimension: bug_discovered_on {
    type: string
    sql: ${TABLE}."BUG_DISCOVERED_ON";;
    description: "Indicates the environment where the bug was found"
  }

  dimension: has_code_changes {
    type: yesno
    sql: ${TABLE}."HAS_CODE_CHANGES" = 1   ;;
    description: "Is true if Issue has any pull request linked in Jira"
  }

  dimension: was_escalated {
    type: yesno
    sql: ${TABLE}."WAS_ESCALATED" = 'Escalated'   ;;
    description: "Is true if issue had Escalated status in Jira"
  }

  dimension_group: was_escalated_at{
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
    sql: ${TABLE}."WAS_ESCALATED_AT" ;;
    description: "Escalation timestamp"
  }

  dimension_group: time_from_created_to_escalated {
    type: duration
    intervals: [minute,hour,day]
    sql_start: ${created_day_raw} ;;
    sql_end: ${was_escalated_at_raw};;
    description: "Time from ticket was created to escalated"
  }

  measure: avg_minutes_from_created_to_escalated {
    type: average
    label: "Avg minutes from created to escalated"
    group_label: "Time since created"
    value_format: "0.0"
    sql: datediff('minute', ${sla_start_timer_raw}, ${was_escalated_at_raw}) ;;
    description: "Average Minutes from ticket was created to escalated"
    drill_fields: [issue_detail*]
  }

  measure: median_minutes_from_created_to_escalated {
    type: number
    label: "Median minutes from created to escalated"
    group_label: "Time since created"
    value_format: "0.0"
    sql: median(datediff('minute', ${sla_start_timer_raw}, ${was_escalated_at_raw})) ;;
    description: "Median Minutes from ticket was created to escalated"
    drill_fields: [issue_detail*]
  }

  dimension: story_points {
    type: number
    sql: ${TABLE}."STORY_POINTS" ;;
    description: "Story Points assigned to the Issue"
  }

  dimension: times_reopened {
    type: number
    sql: ${TABLE}."TIMES_REOPENED" ;;
    description: "Indicates the number of times an Issue was Reoponed"
  }

  dimension: is_reopened {
    type: yesno
    sql: ${TABLE}."TIMES_REOPENED" > 0  ;;
    description: "Yes if issues were reopened"
  }

  dimension: issue_reopened {
    type: string
    sql: case when ${is_reopened} = 'Yes' then TRUE end   ;;
    description: "Indicates if issues were reopened"
  }

  dimension: is_cs_dev_bug {
    type: yesno
    sql: ${TABLE}."PRODUCTION_BUG" in ('CS Production Bug')   ;;
    description: "Yes for issues_type = 'Bug', with Code Changes/PR in Github and assigned to CS-Dev"
  }

  dimension: hs_to_resolution {
    type: number
    sql: ${TABLE}."HOURS_TO_RESOLUTION" ;;
    description: "Hours from ticket creation to resolution"
  }

  dimension: user_is_dev {
    type: yesno
    sql: ${TABLE}."USER_GROUP_DEV" in ('dev')  ;;
    description: "Yes if user is from dev group"
  }

  dimension: client_name_requester {
    type: string
    sql: ${TABLE}."CLIENT_NAME_REQUESTER"  ;;
    description: "Client name of the requester from Legal Customfield"
  }

  dimension: legal_request_type {
    type: string
    sql: ${TABLE}."LEGAL_REQUEST_TYPE"  ;;
    description: "Type of request from Legal Customfield"
  }

  dimension: days_open {
    type: number
    sql: ${TABLE}."DAYS_OPEN"  ;;
    description: "# of days since ticket was created"
  }

  dimension: region_legal {
    type: string
    sql: ${TABLE}."ASSIGNED_REGION_LEGAL"  ;;
    description: "Ticket Region from Legal Customfield"
  }

  dimension: created_date_category {
    type: string
    sql: ${TABLE}."CREATED_DATE_CATEGORY" ;;
    description: "Creation Date for the last 30days or 30 days +"
  }

  #dimension: sla_start_timer_category {
  #  type: string
  #  sql: ${TABLE}."SLA_STARTING_TIMER_CATEGORY" ;;
  #}

    dimension: contractor_email {
    type: string
    sql: ${TABLE}."CONTRACTOR_EMAIL" ;;
    description: "Contractor email defined inside the Issue"
  }

  dimension: OPS_SD_SubCategory {
    type: string
    sql: ${TABLE}."OPS_SERVICE_HELP_DESK_SUBGROUP" ;;
  description: "Categorized based on Issue Type"
  }

  dimension: team_owning_the_request {
    type: string
    sql: ${TABLE}."TEAM_OWNING_THE_REQUEST" ;;
    description: "Team Owner defined inside Issue"
  }

  dimension: number_of_assignees {
    type: number
    sql: ${TABLE}."NUMBER_OF_ASSIGNEES"  ;;
    description: "# of users that have been assigned to the issue"
  }

  dimension: number_of_comments {
    type: number
    sql: ${TABLE}."NUMBER_OF_COMMENTS"  ;;
    description: "# of comments on jira issue"
  }

  dimension: oshd_main_or_escalated_type {
    type: string
    sql: ${TABLE}."OSHD_MAIN_OR_ESCALATED"  ;;
    description: "Is OSHD main issue or escalated one"
  }

  dimension: oshd_number_of_escalated_tickets {
    type: number
    sql: ${TABLE}."OSHD_NUMBER_OF_ESCALATED_TICKETS"  ;;
    description: "Number of tickets that has been escalated to other teams"
  }

  dimension: oshd_duration_min_of_escalated_tickets {
    type: number
    sql: ${TABLE}."OSHD_DURATION_MIN_OF_ESCALATED_TICKETS"  ;;
    description: "How much time did it take to resolve escalated issues (in minutes)?"
  }

  dimension: oshd_duration_hours_of_escalated_tickets {
    type: number
    sql: coalesce(${TABLE}."OSHD_DURATION_MIN_OF_ESCALATED_TICKETS",0)/60 ;;
    description: "How much time did it take to resolve escalated issues (in hours)?"
  }

  dimension_group: last_comment_date {
    type: time
    timeframes: [
      raw,
      time,
      date
    ]
    #convert_tz: no
    #datatype: date
    sql: ${TABLE}."LAST_COMMENT_DATE" ;;
    description: "Last Comment Timestamp"
  }

  dimension_group: last_field_update_date {
    type: time
    timeframes: [
      raw,
      time,
      date
    ]
    #convert_tz: no
    #datatype: date
    sql: ${TABLE}."LAST_FIELD_UPDATE_DATE" ;;
    description: "Last Field Update Timestamp"
  }

  dimension: oshd_tier {
    type: string
    sql: ${TABLE}."OSHD_TIER" ;;
    description: "Indicates the tier of an OSHD ticket."
  }

  dimension: oshd_subcategory {
    type: string
    sql: ${TABLE}."OSHD_SUBCATEGORY" ;;
    description: "Indicates the type of request from OSHD subcategory customfield."
  }

  dimension: oshd_subcategory_2 {
    type: string
    sql: ${TABLE}."OSHD_SUBCATEGORY_2" ;;
    description: "Indicates the type of request from OSHD subcategory 2 customfield - level below subcategory."
  }

  dimension: oshd_request_type {
    type: string
    sql: ${TABLE}."OSHD_REQUEST_TYPE2" ;;
    description: "Indicates the request type of Jira ticket."
  }

  dimension: oshd_gap_type {
    type: string
    sql: ${TABLE}."OSHD_GAP_TYPE" ;;
    description: "Indicates the type of gap - product, ops, knowledge or none that keeps agent from resolving the ticket."
  }

  dimension: oshd_is_bug {
    type: string
    sql: ${TABLE}."OSHD_IS_BUG" ;;
  description: "Field in OSHD to determine if issue is a Bug"
  }

  dimension: payments_oshd_tier {
    type: string
    sql: ${TABLE}."PAYMENTS_OSHD_TIER";;
    description: "Payments OSHD Tier"
  }

  dimension: incorrectly_requested_where_should_have_been_created_instead {
    label: "Incorrectly Requested - Which Team should have received it instead"
    type: string
    sql: ${TABLE}."INCORRECTLY_REQUESTED" ;;
    description: "When ticket is declined, indicates to which team should have been requested instead"
  }

  dimension: is_incorrectly_requested {
    label: "Incorrectly Requested (Yes/No)"
    type: yesno
    sql: ${corresponding_type_of_this_request} in ('Incorrectly Requested')   ;;
    description: "When ticket is declined, and should have been requested to another team is True"
  }

  dimension: corresponding_type_of_this_request {
    type: string
    sql: ${TABLE}."CORRESPONDING_TYPE_OF_THIS_REQUEST" ;;
    description: "Type of Request defined in Issue"
  }

  dimension: decline_reason {
    type: string
    sql: ${TABLE}."DECLINE_REASON" ;;
  description: "Reason for Declining the issue"
  }

  dimension: high_value {
    type: string
    sql: ${TABLE}."HIGH_VALUE" ;;
  description: "Value: Internal or External"
  }

  dimension: assignees {
    type: string
    sql: ${TABLE}."ASSIGNEES" ;;
    description: "List of all assignees the Issue Had"
  }

  dimension_group: first_status_update_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week
    ]
    sql: ${TABLE}."FIRST_STATUS_UPDATE_AT" ;;
    description: "First Status Update Timestamp"
  }

  dimension: first_status_update {
    type: string
    sql: ${TABLE}."FIRST_STATUS_UPDATE" ;;
    description: "First Status selected"
  }

  dimension: first_status_updated_by_user {
    type: string
    sql: ${TABLE}."FIRST_STATUS_UPDATED_BY_USER" ;;
    description: "User who selected the first Status"
  }

  dimension: last_status_updated_by_user {
    type: string
    sql: ${TABLE}."LAST_STATUS_UPDATED_BY_USER" ;;
    description: "User who selected the Last Status"
  }

  dimension: reporter {
    type: string
    sql: ${TABLE}."REPORTER_NAME" ;;
    description: "Reporter Name"
  }

  # Dummy fields added so that a single dashboard can be used to filter by 3 different user types
  dimension: reporter_dummy1 {
    type: string
    hidden:  yes
    sql: ${TABLE}."REPORTER_NAME" ;;
  }

  dimension: reporter_dummy2 {
    type: string
    hidden:  yes
    sql: ${TABLE}."REPORTER_NAME" ;;
  }
  # ----------------------------------------
  # ----------------------------------------

  dimension: reporter_groups {
    type: string
    sql: ${TABLE}."REPORTER_GROUPS" ;;
    description: "All Groups Reporter Belongs To"
  }

  dimension:   is_reporter_team_employee_experience {
    type: yesno
    sql: ${TABLE}."IS_REPORTER_EMPLOYEE_EXPERIENCE" ;;
    description: "Yes if Reporter is from EX group"
  }

  dimension: ops_sd_country {
    type: string
    sql: ${TABLE}."OSHD_COUNTRY" ;;
    description: "Merged Country field for all OPS SD (COHD, OSHD)"
  }

  dimension: employment_country {
    type: string
    sql: ${TABLE}."EMPLOYMENT_COUNTRY" ;;
    description: "Employment Country Customfield"
  }

  dimension: standardised_employment_country {
    type: string
    sql: case
            when ${TABLE}."EMPLOYMENT_COUNTRY" = 'Cyprus - Affiliate' then 'Cyprus'
            when ${TABLE}."EMPLOYMENT_COUNTRY" = 'Czech Republic' then 'Czechia'
            when ${TABLE}."EMPLOYMENT_COUNTRY" = 'South Korea' then 'Korea, Republic of'
            when ${TABLE}."EMPLOYMENT_COUNTRY" = 'Taiwan' then 'Taiwan, Province of China'
            when ${TABLE}."EMPLOYMENT_COUNTRY" = 'United States of America' then 'United States'
            when ${TABLE}."EMPLOYMENT_COUNTRY" = 'Vietnam' then 'Viet Nam'
            else ${TABLE}."EMPLOYMENT_COUNTRY"
        end;;
  }

  dimension: withdrawal_provider {
    type: string
    sql: ${TABLE}."WITHDRAWAL_PROVIDER" ;;
    description: "Withdrawal Provider - JIRA Project Customfield"
  }

  dimension: eor_main_category {
    type: string
    sql: ${TABLE}."EOR_MAIN_CATEGORY" ;;
    description: "EOR Main Category - JIRA Project Customfield"
  }

  dimension: withdrawal_currency {
    type: string
    sql: ${TABLE}."WITHDRAWAL_CURRENCY" ;;
    description: "Withdrawal Currency - JIRA Project Customfield"
  }

  dimension: what_is_lacking_escalation_reason {
    type: string
    sql: ${TABLE}."WHAT_IS_LACKING_ESCALATION_REASON" ;;
  description: "What is Lacking Escalation Reason - JIRA Project Customfield"
  }

  dimension: what_is_lacking_author_name {
    type: string
    sql: ${TABLE}."WHAT_IS_LACKING_AUTHOR_NAME" ;;
    description: "User who completed What is Lacking - JIRA Project Customfield"
  }

  dimension: what_type_of_access_is_required {
    type: string
    sql: ${TABLE}."WHAT_TYPE_OF_ACCESS_IS_REQUIRED" ;;
    description: "What Type of Access is Required - JIRA Project Customfield"
  }

  dimension: what_type_of_access_is_required_author_name {
    type: string
    sql: ${TABLE}."WHAT_TYPE_OF_ACCESS_IS_REQUIRED_AUTHOR_NAME" ;;
    description: "User who Compelted What Type of Access is Required - JIRA Project Customfield"
  }

  dimension: reasons_for_handover {
    type: string
    sql: ${TABLE}."REASONS_FOR_HANDOVER" ;;
  description: "Reasons for Handover - JIRA Project Customfield"

  }

  dimension: reasons_for_handover_author_name {
    type: string
    sql: ${TABLE}."REASONS_FOR_HANDOVER_AUTHOR_NAME" ;;
  description: "User who completed Reasons for Handover - JIRA Project Customfield"
  }

  dimension: payroll_product_area {
    type: string
    sql: ${TABLE}."PAYROLL_PRODUCT_AREA" ;;
  description: "Payroll Product Area - JIRA Project Customfield"
  }

  dimension: global_payroll_area {
    type: string
    sql: ${TABLE}."GLOBAL_PAYROLL_AREA" ;;
    description: "Global Payroll Area - JIRA Project Customfield"
  }

  dimension: main_category_global_payroll {
    type: string
    sql: ${TABLE}."MAIN_CATEGORY_GLOBAL_PAYROLL" ;;
  description: "Main Category Global Payroll - JIRA Project Customfield"
  }

  dimension: does_the_fix_require_deployment {
    type: string
    sql: ${TABLE}."DOES_THE_FIX_REQUIRE_DEPLOYMENT" ;;
  description: "Main Category Global Payroll - JIRA Project Customfield"
  }

  dimension: was_escalated_to_enginnering {
    label: "Was Escalated to Engineering"
    type: yesno
    sql: ${TABLE}."LABEL_WAS_ESCALATED_TO_ENGINEERING";;
    description: "Yes When ticket labeled as escalated to Engineering Team"
  }

  dimension: was_escalated_to_fintechops {
    label: "Was Escalated to Fintechops"
    type: yesno
    sql: ${TABLE}."LABEL_WAS_ESCALATED_TO_FINTECHOPS";;
    description: "Yes When ticket labeled as escalated to Fintechops"
  }

  dimension: was_escalated_to_techops {
    label: "Was Escalated to Techops"
    type: yesno
    sql: ${TABLE}."LABEL_WAS_ESCALATED_TO_TECHOPS";;
    description: "Yes When ticket labeled as escalated to Techops"
  }

  dimension: was_declined {
    label: "Was Declined?"
    type: yesno
    sql: ${TABLE}."RESOLUTION" = 'Declined';;
    description: "Yes When ticket labeled as declined"
  }

  measure: count_declined {
    label: "Count Declined"
    type: count_distinct
    sql: case
          when ${was_declined} = true then ${id}
    end;;
    description: "Counts when ticket labeled as declined"
    filters: {
      field: was_declined
      value: "Yes"
    }
    drill_fields: [issue_detail*]
  }

  measure: count_perc_declined {
    label: "% Declined"
    type: number
    value_format: "0.0%"
    description: "% of tickets labeled as declined over total"
    sql: ${count_declined}* 1.0 /NULLIF(${count},0);;
    drill_fields: [issue_detail*]
  }

  dimension: was_reopened {
    label: "Was Reopened"
    type: yesno
    sql: ${TABLE}."LABEL_WAS_REOPENED";;
    description: "Yes when ticket labeled as re-opened"
  }

  measure: count_reopened {
    label: "Count Reopened"
    type: count_distinct
    sql: case
          when ${was_reopened} = true then ${id}
    end;;
    description: "Counts tickets labeled as re-opened"
    filters: {
      field: was_reopened
      value: "Yes"
    }
    drill_fields: [issue_detail*]
  }

  measure: count_perc_reopened {
    label: "% Reopened"
    type: number
    value_format: "0.0%"
    sql: ${count_reopened}* 1.0 /NULLIF(${count},0);;
    description: "% of tickets labeled as re-opened Over total"
    drill_fields: [issue_detail*]
  }

  dimension: contractor_name {
    type: string
    sql: ${TABLE}."CONTRACTOR_NAME" ;;
    description: "Contractor Name - JIRA Project Customfield"
  }

  dimension: amount_to_be_refunded {
    type: string
    sql: ${TABLE}."AMOUNT_TO_BE_REFUNDED" ;;
    description: "Amount to be Refunded - JIRA Project Customfield"
  }

  dimension: deel_user_profile_id {
    type: string
    sql: ${TABLE}."DEEL_USER_PROFILE_ID" ;;
    description: "Deel User Profile ID - JIRA Project Customfield"
  }

  dimension: admin_link_to_the_profile {
    type: string
    sql: ${TABLE}."ADMIN_LINK_TO_THE_PROFILE" ;;
    description: "Admin Link to the profile ID - JIRA Project Customfield"
    link: {
      label: "Go to admin"
      url: "{{ value }}"
    }

  }

  dimension: product_line_assignment {
    type: string
    sql: ${TABLE}."PRODUCT_LINE_ASSIGNMENT";;
    description: "Product Line Assignement - JIRA Project Customfield"

  }

  dimension: payroll_month {
    type: string
    sql: ${TABLE}."PAYROLL_MONTH";;
  description: "Payroll Month - JIRA Project Customfield"
  }

  dimension: payroll_year {
    type: string
    sql: ${TABLE}."PAYROLL_YEAR";;
  description: "Payroll Year - JIRA Project Customfield"
  }

  dimension: was_this_false_alarm {
    type: string
    sql: ${TABLE}."WAS_THIS_FALSE_ALARM";;
    description: "Was this False Alamar - JIRA Project Customfield"
  }

  dimension: zd_escalator {
    type: string
    sql: ${TABLE}."ZD_ESCALATOR";;
    description: "User who Escalated Zendesk Ticket - JIRA Project Customfield"
  }

  dimension: zd_escalator_team {
    type: string
    sql: ${TABLE}."ZD_ESCALATOR_TEAM";;
    description: "Team of user who Escalated Zendesk Ticket - JIRA Project Customfield"
  }

  dimension: zd_escalator_pod {
    type: string
    sql: ${TABLE}."ZD_ESCALATOR_POD";;
    description: "POD of user who Escalated Zendesk Ticket - JIRA Project Customfield"
  }

  dimension: zd_escalator_age {
    type: string
    sql: ${TABLE}."ZD_ESCALATOR_AGE";;
    description: "Months working at deel of the user who Escalated Zendesk Ticket - JIRA Project Customfield"
  }

  dimension: release_date {
    label: "GTM Release Date"
    type: date
    sql: ${TABLE}."CURRENT_RELEASE_DATE";;
    description: "GTM Release Date - JIRA Project Customfield"
  }

    dimension_group: latest_release_date_group{
    type: time
    datatype: datetime
    label: "GTM Latest Release Date"
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    #convert_tz: no
    sql: ${TABLE}."CURRENT_RELEASE_DATE" ;;
  description: "GTM Latest Release Date - JIRA Project Customfield"
  }

  dimension_group: first_release_date_group{
    type: time
    datatype: datetime
    label: "GTM Original Release Date"
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    #convert_tz: no
    sql: ${TABLE}."FIRST_RELEASE_DATE" ;;
  description: "GTM First original Release Date - JIRA Project Customfield"
  }

  dimension: release_date_change {
    label: "Change in release date - days"
    type: number
    sql: datediff(day,${latest_release_date_group_date},${first_release_date_group_date});;
  description: "GTM Changed Release Date - Latest Date between original release & Latest"
  }

  dimension: release_pm {
    label: "GTM Release PM"
    type: string
    sql: ${TABLE}."RELEASE_PM";;
  }

  dimension: product_ops {
    label: "GTM Product Ops"
    type: string
    sql: ${TABLE}."PRODUCT_OPS";;
  }

  dimension: release_tier {
    label: "GTM Release Tier"
    type: string
    sql: ${TABLE}."RELEASE_TIER";;
  }

  dimension: release_product_area {
    label: "GTM Release Product Area"
    type: string
    sql: array_to_string(${TABLE}."RELEASE_PRODUCT_AREA", ', ') ;;
  }

  dimension: release_type {
    label: "GTM Release Type"
    type: string
    sql: array_to_string(${TABLE}."RELEASE_TYPE", ', ') ;;
  }

  dimension: gtm_item {
    type: yesno
    sql: ${TABLE}."GTM_ITEM";;
  }

  dimension: financial_implications {
    hidden:yes
    type: string
    sql: ${TABLE}."FINANCIAL_IMPLICATIONS";;
  }

  dimension: caused_by_issue_financial_implications {
    label: "GTM Financial Implications"
    type: string
    sql: ${TABLE}."CAUSED_BY_ISSUE_FINANCIAL_IMPLICATIONS";;
  }

  dimension: gtm_product_vertical {
    label: "GTM Product Vertical"
    type: string
    sql: ${TABLE}."GTM_PRODUCT_VERTICAL";;
  }

  dimension: gtm_stakeholders {
    label: "GTM Stakeholders"
    type: string
    sql: array_to_string(${TABLE}."STAKEHOLDERS", ', ') ;;
  }

  dimension: caused_by_issue_ids {
    type: string
    sql: ${TABLE}."CAUSED_BY_ISSUE_IDS";;
  }

  dimension: caused_by_issue_keys {
    type: string
    sql: ${TABLE}."CAUSED_BY_ISSUE_KEYS";;
  }

  dimension: caused_by_issue_statuses {
    type: string
    sql: ${TABLE}."CAUSED_BY_ISSUE_STATUSES";;
  }

  dimension: ea_redlines {
    type: string
    sql: ${TABLE}."EA_REDLINES";;
  }

  dimension: customer_tier {
    type: string
    sql: ${TABLE}."CUSTOMER_TIER";;
  }

  dimension: redlining_type {
    type: string
    sql: ${TABLE}."REDLINING_TYPE";;
  }

  dimension: ea_redlining_organization_id {
    type: string
    sql: ${TABLE}."EA_REDLINING_ORGANIZATION_ID";;
  }

  dimension: ea_redlining_contract_oid {
    type: string
    sql: ${TABLE}."EA_REDLINING_CONTRACT_OID";;
  }

  dimension: admin_contract_link {
    type: string
    sql: ${TABLE}."ADMIN_CONTRACT_LINK";;
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}."CONTRACT_OID";;
  }

  dimension: issue_domain {
    type: string
    sql: ${TABLE}."ISSUE_DOMAIN";;
  }

  dimension: is_l3_escalated {
    type: yesno
    sql: ${TABLE}."IS_L3_ESCALATED";;
  }

  dimension: gtm_issue_link {
    type: string
    sql: array_to_string(${TABLE}."CAUSED_BY_ISSUE_KEYS", ', ')  ;;
    html: <a href="http://letsdeel.atlassian.net/browse/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.atlassian.com" height=16 width=16> {{ value }}</a> ;;
    label: "View GTM project issue in Jira"
  }

  dimension: all_countries {
    type: string
    sql: ${TABLE}."ALL_COUNTRIES";;
  }

  dimension: is_customer_request {
    type: yesno
    sql: ${TABLE}."IS_CUSTOMER_REQUEST";;
  }

  dimension: is_coreops_sla_response_breached {
    type: yesno
    label: "SLA CoreOps - Is time to response breached?"
    group_label: "SLAs - Core OPS"
    sql: ${TABLE}."IS_COREOPS_SLA_RESPONSE_BREACHED";;
    description: "Calculate if ticket first response SLA is breached."
  }

  dimension: is_coreops_sla_resolution_breached {
    type: yesno
    label: "SLA CoreOps - Is time to resolution breached?"
    group_label: "SLAs - Core OPS"
    sql: ${TABLE}."IS_COREOPS_SLA_RESOLUTION_BREACHED";;
    description: "Calculate if ticket time to resolution SLA is breached."
  }

  dimension: is_any_coreops_sla_breached {
    type: yesno
    label: "SLA CoreOps - Is any SLA breached?"
    group_label: "SLAs - Core OPS"
    sql: ${TABLE}."IS_ANY_COREOPS_SLA_BREACHED";;
    description: "Calculate if any CoreOps SLA is breached."
  }

  dimension: is_this_for_eor_or_gp {
    type: string
    sql: ${TABLE}."IS_THIS_FOR_EOR_OR_GP";;
    description: "Output: null, gp or eor"
  }

  dimension: escalation_onhold_on_other_team {
    type: string
    label: "Risk Probability"
    group_label: "L3 Escalations"
    sql: ${TABLE}.escalation_onhold_on_other_team ;;
  }

  dimension_group: target_end {
    type: time
    timeframes: [
      raw,
      date
    ]
    sql: ${TABLE}.sla_target_end ;;
  }

  dimension: is_resolved_before_target_end  {
    type: yesno
    sql:  case
      when ${resolution_day_raw} < (${target_end_raw} + interval '1 day') then true end;;
  }

  dimension: on_hold_on_other_team {
    type: string
    sql: ${TABLE}.onhold_on_other_team ;;
  }

  dimension: was_ever_onhold_on_3rd_party  {
    type: yesno
    sql:  ${TABLE}.was_ever_onhold_on_3rd_party;;
  description: "To Flag issues that were ever on-hold on 3rd party (NIUM)."
  }

  dimension: was_ever_on_3rd_party_enquiry_status  {
    type: yesno
    sql:  ${TABLE}.was_ever_on_3rd_party_enquiry_status;;
    description: "To Flag issues that were ever on Enquiry Status (PSP)."
  }

  dimension: form_name {
    type: string
    sql: ${TABLE}.form_name ;;
  }

  dimension: size {
    type: string
    sql: ${TABLE}.ticket_size ;;
  }

  dimension: manual_redlines_ea_change_required {
    type: string
    sql: ${TABLE}.manual_redlines_ea_change_required ;;
  }

  dimension: off_platform_redlining_level {
    type: string
    sql: ${TABLE}.off_platform_redlining_level ;;
  }

  dimension: l2_and_l3_main_or_sub_category {
    type: string
    sql: ${TABLE}.l2_and_l3_main_or_sub_category ;;
  }

  dimension: team {
    type: string
    sql: ${TABLE}.sop_team ;;
  }

  dimension: escalate_to {
    type: string
    sql: ${TABLE}.sop_escalate_to ;;
  }

  dimension: cxaa_request_type {
    type: string
    label: "Automations Request Type"
    group_label: "Automations Team"
    sql: ${TABLE}.cxaa_request_type ;;
  }

  dimension: cxaa_root_cause {
    type: string
    label: "Automations Root Cause"
    group_label: "Automations Team"
    sql: ${TABLE}.cxaa_root_cause ;;
  }

  dimension: cxaa_root_cause_comment {
    type: string
    label: "Automations Root Cause Comment"
    group_label: "Automations Team"
    sql: ${TABLE}.cxaa_root_cause_comment ;;
  }

  dimension: count_linked_hoesd_issues {
    type: number
    sql: ${TABLE}.count_linked_hoesd_issues ;;
    description: "How many HOESD tickets ae linked to the issue?"
  }

  dimension: has_linked_hoesd_issues {
    type: yesno
    sql: ${TABLE}.has_linked_hoesd_issues ;;
    description: "Flag (Y/N) - are there any linked HOESD issues?"
  }

################################
#  GLOBAL MOBILITY DIMENSIONS  #
################################

  dimension: gm_contract_id {
    type: string
    label: "GM Contract ID"
    group_label: "Global Mobility"
    sql: ${TABLE}."GM_CONTRACT_ID" ;;
    description: "Contract ID for visa being serviced by GM"
  }

  dimension: gm_country {
    type: string
    label: "Visa Country"
    group_label: "Global Mobility"
    sql: ${TABLE}."GM_COUNTRY" ;;
    description: "Country for visa being serviced by GM"
  }

  dimension: gm_visa_type_array {
    type: string
    label: "Visa Type"
    group_label: "Global Mobility"
    sql: ${TABLE}."GM_VISA_TYPE_ARRAY" ;;
    description: "Type of visa being serviced by GM"
  }

  dimension: gm_internal_visa {
    type: yesno
    label: "Internal Visa"
    group_label: "Global Mobility"
    sql: ${TABLE}."GM_INTERNAL_VISA" ;;
    description: "Indicates whether ther visa being serviced by GM is for an internal employee"
  }

  dimension_group: gm_visa_issuance_date {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    label: "Visa Issuance Date"
    group_label: "Global Mobility"
    sql: ${TABLE}."GM_VISA_ISSUANCE_DATE" ;;
    description: "Date the visa was issued by country to beneficiary"
  }

  dimension_group: gm_visa_expiration_date {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    label: "Visa Expiration Date"
    group_label: "Global Mobility"
    sql: ${TABLE}."GM_VISA_EXPIRATION_DATE" ;;
    description: "Date the visa expires"
  }

  dimension_group: gm_primary_applicant_fee_invoice_issued_date {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    label: "Primary Applicant Fee - Invoice Issued Date"
    group_label: "Global Mobility"
    sql: ${TABLE}."GM_PA_FEE_INVOICE_ISSUED_DATE" ;;
    description: "Date invoice was issued for the primary applicant fee"
  }

  dimension_group: gm_dependent_fee_invoice_issued_date {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    label: "Per Dependent Fee - Invoice Issued Date"
    group_label: "Global Mobility"
    sql: ${TABLE}."GM_DEP_FEE_INVOICE_ISSUED_DATE" ;;
    description: "Date invoice was issued for the per dependent fee"
  }

  dimension_group: gm_documentation_fee_invoice_issued_date {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    label: "Documentation Fee - Invoice Issued Date"
    group_label: "Global Mobility"
    sql: ${TABLE}."GM_DOC_FEE_INVOICE_ISSUED_DATE" ;;
    description: "Date invoice was issued for the documentation fee"
  }

  dimension_group: gm_cancellation_fee_invoice_issued_date {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    label: "Cancellation Fee - Invoice Issued Date"
    group_label: "Global Mobility"
    sql: ${TABLE}."GM_CANCELLATION_FEE_INVOICE_ISSUED_DATE" ;;
    description: "Date invoice was issued for the cancellation fee"
  }

  dimension_group: gm_days_until_visa_expiration {
    type: duration
    label: "Days until visa expiration"
    group_label: "Global Mobility"
    intervals: [day]
    sql_start: CURRENT_TIMESTAMP::TIMESTAMP ;;
    sql_end: ${gm_visa_expiration_date_date};;
    description: "Days until visa expiry"
  }

################################
#  GLOBAL MOBILITY MEASURES    #
################################

measure: count_qualified_leads {
  group_label: "GM Measures"
  type: sum
  sql:
    case
      when ${status_name} in ('Visa To Do', 'Solved', 'Done') then 1
      else 0
    end ;;
  drill_fields: [issue_detail*]
}





################################
#  RISK REPORTING DIMENSIONS  #
################################

  dimension: rr_department {
    type: string
    label: "Department (RR)"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_department ;;
  }

  dimension: rr_what_kind_of_op_risk {
    type: string
    label: "What kind of operational risk has occurred?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_what_kind_of_op_risk ;;
  }

  dimension: rr_data_breach_has_occured {
    type: string
    label: "Is data breach has occurred?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_data_breach_has_occured ;;
  }

  dimension: rr_kind_of_third_party_risk {
    type: string
    label: "What kind of third party risk has occurred?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_kind_of_third_party_risk ;;
  }

  dimension: rr_kind_of_tech_risk {
    type: string
    label: "What kind of technology risk has occurred?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_kind_of_tech_risk ;;
  }

  dimension: rr_kind_of_data_risk {
    type: string
    label: "What kind of data risk has occurred?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_kind_of_data_risk ;;
  }

  dimension: rr_kind_of_regulotaroy_risk {
    type: string
    label: "What kind of regulatory risk has occurred?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_kind_of_regulotaroy_risk ;;
  }

  dimension: rr_kind_of_data_breach {
    type: string
    label: "What kind of data breach has occurred?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_kind_of_data_breach ;;
  }

  dimension: rr_description_of_impact {
    type: string
    label: "Description of Impact"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_description_of_impact ;;
  }

  dimension: rr_usd_amount_financial_impact {
    type: string
    label: "Do you know the approximate amount in USD for this financial impact?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_usd_amount_financial_impact ;;
  }

  dimension: rr_number_of_users_affected {
    type: string
    label: "Do you know the approximate number of users affected by this incident?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_number_of_users_affected ;;
  }

  dimension: rr_impact_type {
    type: string
    label: "Select the impact type/s that caused by this incident"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_impact_type ;;
  }

  dimension: rr_risk_severity {
    type: string
    label: "Risk Severity"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_risk_severity ;;
  }

  dimension: rr_risk_probability {
    type: string
    label: "Risk Probability"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_risk_probability ;;
  }

  dimension: rr_actions_taken_to_remedy {
    type: string
    label: "Have actions been taken to remedy the risk?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_actions_taken_to_remedy ;;
  }

  dimension: rr_describe_actions_taken {
    type: string
    label: "Please describe what actions have been taken"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_describe_actions_taken ;;
  }

  dimension: rr_describe_planned_actions {
    type: string
    label: "Please describe any planned actions to be taken"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_describe_planned_actions ;;
  }

  dimension: rr_final_risk_event_score {
    type: string
    label: "Final Risk Event Score"
    group_label: "Risk Reporting"
    sql: case
            when ${TABLE}.rr_final_risk_event_score = 'Major' then '1.Major'
            when ${TABLE}.rr_final_risk_event_score = 'Significant' then '2.Significant'
            when ${TABLE}.rr_final_risk_event_score = 'Minor' then '3.Minor'
        end;;
  }

  dimension: rr_risk_manager_name {
    type: string
    label: "Risk Manager Name"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_risk_manager_name ;;
  }

  dimension: rr_risk_owner_name {
    type: string
    label: "Risk Owner Name"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_risk_owner_name ;;
  }

  dimension: rr_mass_terminations {
    type: string
    label: "Risk - mass termination"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_mass_terminations ;;
  }

  dimension: rr_risk_type {
    type: string
    label: "Risk Type"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_risk_type ;;
  }

  dimension: rr_product_area {
    type: string
    label: "Risk Product Area"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_product_area ;;
  }

  dimension: rr_team {
    type: string
    label: "Risk Team"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_team ;;
  }

  dimension: rr_slack_channel {
    type: string
    label: "Risk Slack Channel"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_slack_channel ;;
  }

  dimension: rr_due_date {
    type: string
    label: "Risk Due Date"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_due_date ;;
  }

################################
#  PRODUCT FEEDBACK DIMENSIONS  #
################################

    dimension: pf_client {
        type: string
        label: "Client"
        group_label: "Product Feedback"
        sql: ${TABLE}.pf_client ;;
      }

    dimension: pf_client_admin_link {
        type: string
        label: "Client Admin Link"
        group_label: "Product Feedback"
        sql: ${TABLE}.pf_client_admin_link ;;
      }

    dimension: pf_client_tier {
        type: string
        label: "Client Tier"
        group_label: "Product Feedback"
        sql: ${TABLE}.pf_client_tier ;;
      }

    dimension: pf_client_arr {
        type: string
        label: "Client ARR"
        group_label: "Product Feedback"
        sql: ${TABLE}.pf_client_arr ;;
      }

    dimension: pf_churn_risk_score {
        type: string
        label: "Churn Risk Score"
        group_label: "Product Feedback"
        sql: ${TABLE}.pf_churn_risk_score ;;
      }

    dimension: pf_churn_risk_justification {
        type: string
        label: "Churn Risk Justification"
        group_label: "Product Feedback"
        sql: ${TABLE}.pf_churn_risk_justification ;;
      }

    dimension: pf_description {
        type: string
        label: "Description"
        group_label: "Product Feedback"
        sql: ${TABLE}.pf_description ;;
      }

    dimension: pf_desired_solution {
        type: string
        label: "Desired Solution"
        group_label: "Product Feedback"
        sql: ${TABLE}.pf_desired_solution ;;
      }

    dimension: pf_csm_piority_score {
        type: string
        label: "CSM Priority Score"
        group_label: "Product Feedback"
        sql: ${TABLE}.pf_csm_piority_score ;;
      }

    dimension: pf_csm_piority_justification {
        type: string
        label: "CSM Priority Justification"
        group_label: "Product Feedback"
        sql: ${TABLE}.pf_csm_piority_justification ;;
      }

    dimension: pf_product_vertical {
        type: string
        label: "Product Vertical"
        group_label: "Product Feedback"
        sql: ${TABLE}.pf_product_vertical ;;
      }

    dimension: pf_business_unit {
        type: string
        label: "Business Unit"
        group_label: "Product Feedback"
        sql: ${TABLE}.pf_business_unit ;;
      }

    dimension: pf_feature_location {
        type: string
        label: "Feature location/page/link"
        group_label: "Product Feedback"
        sql: ${TABLE}.pf_feature_location ;;
      }

    dimension: pf_possible_disadvantages {
        type: string
        label: "Possible Disadvantages"
        group_label: "Product Feedback"
        sql: ${TABLE}.pf_possible_disadvantages ;;
      }

    dimension: pf_jira_zd_link {
        type: string
        label: "JIRA/ZD/Slack/Loom link"
        group_label: "Product Feedback"
        sql: ${TABLE}.pf_jira_zd_link ;;
      }

    dimension: pf_growth_opp {
        type: string
        label: "Growth opportunity"
        group_label: "Product Feedback"
        sql: ${TABLE}.pf_growth_opp ;;
      }

    dimension_group: pf_due_date {
      type: time
        timeframes: [
          raw,
          time,
          hour,
          hour_of_day,
          date,
          day_of_week,
          week,
          month,
          quarter,
          year
        ]
        label: "Due Date"
        group_label: "Product Feedback"
        sql: ${TABLE}.pf_due_date ;;
      }

    dimension_group: pf_timestamp {
      type: time
        timeframes: [
          raw,
          time,
          hour,
          hour_of_day,
          date,
          day_of_week,
          week,
          month,
          quarter,
          year
        ]
        label: "Timestamp"
        group_label: "Product Feedback"
        sql: ${TABLE}.pf_timestamp ;;
      }

    dimension: pf_product_category {
        type: string
        label: "Product Category"
        group_label: "Product Feedback"
        sql: ${TABLE}.pf_product_category ;;
      }

      dimension: pf_reporter_team {
        type: string
        label: "Reporter Team"
        group_label: "Product Feedback"
        sql: ${TABLE}.pf_reporter_team ;;
      }

      dimension: pf_status_grouping {
        type: string
        label: "Status Grouping"
        group_label: "Product Feedback"
        sql: case
                  when ${status_name} in ('Open', 'Incorrect vertical') then '1 - Open'
                  when ${status_name} in ('Initial review', 'Review by PM', 'Getting more info from reporter', 'Scoping with the team') then '2 - Review in progress'
                  when ${status_name} in ('This / next sprint') then '3 - Coming out this/next sprint'
                  when ${status_name} in ('On the roadmap', 'Recorded for future', 'Parked', 'Alternative solution') then '4 - Reviewed & added to the roadmap'
                  when ${status_name} in ('Complete') then '5 - Completed'
                  when ${status_name} in ('Declined') then '6 - Declined'
              end;;
  }

################################
#  PRODUCT FEEDBACK DIMENSIONS  #
################################

    dimension: post_client_name {
        type: string
        label: "Client Name"
        group_label: "Issue Log"
        sql: ${TABLE}.post_client_name ;;
      }

################################
#  OPS FEEDBACK DIMENSIONS  #
################################

    dimension: opsf_business_unit {
        type: string
        label: "Business Unit/Functional Team"
        group_label: "OPS Feedback"
        sql: ${TABLE}.opsf_business_unit ;;
      }

    dimension: opsf_churn_risk_score {
        type: string
        label: "Churn Risk Score"
        group_label: "OPS Feedback"
        sql: ${TABLE}.opsf_churn_risk_score ;;
      }

    dimension: opsf_type_of_issue {
        type: string
        label: "Type of Issue"
        group_label: "OPS Feedback"
        sql: ${TABLE}.opsf_type_of_issue ;;
      }

    dimension: opsf_issue_manager {
        type: string
        label: "Issue Manager"
        group_label: "OPS Feedback"
        sql: ${TABLE}.opsf_issue_manager ;;
      }

    dimension: opsf_issue_owner {
        type: string
        label: "Issue Owner"
        group_label: "OPS Feedback"
        sql: ${TABLE}.opsf_issue_owner ;;
      }

    dimension: opsf_program {
        type: string
        label: "Program"
        group_label: "OPS Feedback"
        sql: ${TABLE}.opsf_program ;;
      }

    dimension: opsf_simplesat_id {
        type: string
        label: "Simplesat ID"
        group_label: "OPS Feedback"
        sql: ${TABLE}.opsf_simplesat_id ;;
      }

    dimension: opsf_nps_issue_type {
        type: string
        label: "NPS Issue Type"
        group_label: "OPS Feedback"
        sql: ${TABLE}.opsf_nps_issue_type ;;
      }

    dimension: opsf_nps_score {
        type: string
        label: "NPS Score"
        group_label: "OPS Feedback"
        sql: ${TABLE}.opsf_nps_score ;;
      }

    dimension: opsf_nps_status {
        type: string
        label: "NPS Status"
        group_label: "OPS Feedback"
        sql: ${TABLE}.opsf_nps_status ;;
      }

    dimension: opsf_nps_user_comment {
        type: string
        label: "NPS User Comment"
        group_label: "OPS Feedback"
        sql: ${TABLE}.opsf_nps_user_comment ;;
      }

#####################################
#  Payroll Service Desk DIMENSIONS  #
#####################################
    dimension: psd_payroll_root_cause {
        type: string
        label: "Payroll Root Cause"
        group_label: "Payroll Service Desk"
        sql: ${TABLE}.psd_payroll_root_cause ;;
      }

    dimension: psd_initial_ticket_quality {
        type: string
        label: "Initial Ticket Quality"
        group_label: "Payroll Service Desk"
        sql: ${TABLE}.psd_initial_ticket_quality ;;
    }

    dimension: psd_quality_label_reason {
        type: string
        label: "Quality label reason"
        group_label: "Payroll Service Desk"
        sql: ${TABLE}.psd_quality_label_reason ;;
    }
#######################
#  CUSTOM DIMENSIONS  #
#######################

  dimension: sample_trigger {
    sql: random()
      ;;
  }



  dimension_group: time_since_created {
    type: duration
    intervals: [minute,hour,day]
    sql_start: ${created_day_raw} ;;
    sql_end: CURRENT_TIMESTAMP::TIMESTAMP;;
    description: "Time since ticket was created"
  }

  dimension: custom_cx_level_category {
    label: "CX Level Category"
    type: string
    sql: case
          when ${team_handling} in ('Technical Operations', 'Technical Operations Team', 'Fintech Customer Operations Team') then 'L2'
          else 'L3'
        end
    ;;
    description: "CX Current SOP Level for JIRA issues"
  }

# dimension_group: time_since_sla_started {
#   type: duration
#   hidden:yes
#   intervals: [minute,hour,day]
#   sql_start: ${sla_start_timer_day_raw} ;;
#   sql_end: CURRENT_TIMESTAMP::TIMESTAMP;;
#   description: "Time since ticket SLA timer started"
# }

# dimension_group: first_response_time_calculation {
#   type: duration
#   hidden: yes
#   intervals: [minute,hour,day]
#   sql_start: ${sla_start_timer_day_raw} ;;
#   sql_end: coalesce(${first_response_time_raw},CURRENT_TIMESTAMP::TIMESTAMP);;
#   description: "Time since ticket SLA timer started until FRT"
# }

  dimension_group: time_since_assigned {
    type: duration
    intervals: [minute,hour,day]
    sql_start: ${created_day_raw} ;;
    sql_end: CURRENT_TIMESTAMP::TIMESTAMP;;
    description: "Time since ticket was created"
  }

  dimension: status_category_modified {
    type: string
    sql: case
          when ${status_name} = 'Ops Queue' then 'B) In Progress'
          when ${status_name} = 'Pre-Onboarding' then 'B) In Progress'
          when ${status_name} = 'Service OPs reviewing' then 'B) In Progress'
          when ${status_name} = 'Updating Fields' then 'B) In Progress'
          when ${status_category} = 'To Do' then 'A) To Do'
          when ${status_category} = 'In Progress' then 'B) In Progress'
          when ${status_category} = 'Done' then 'C) Done'
          else ${status_category}
        end;;
    description: "Status category field modified in order to be used in Looker dashboards. A) To Do, B) In Progress, C) Done"
    html: {% if value == 'A) To Do' %}
    <div style="color: #cc0000; font-size:100%; text-align:center">{{ rendered_value }}</div>
    {% elsif value == 'B) In Progress' %}
    <div style="color: #e1ae14; font-size:100%; text-align:center">{{ rendered_value }}</div>
    {% elsif value == 'C) Done' %}
    <div style="color: #58933f; font-size:100%; text-align:center">{{ rendered_value }}</div>
    {% else %}
    <div style="color: black; font-size:100%; text-align:center">{{ rendered_value }}</div>
    {% endif %}
    ;;
  }


  dimension: sla_calculation_time_to_resolution {
    type: string
    label: "SLA Time to Resolution"
    sql: case
          when  (${issue_project_key} = 'CD' AND ${issue_category} = 'Mass Update' and ${days_time_since_created} > 4)
                then 'Outside SLA'
          when  (${issue_project_key} = 'CD' AND ${priority} = 'Urgent' AND ${issue_category} <> 'Mass Update' AND ${hours_time_since_created} > 4)
                then 'Outside SLA'
          when  (${issue_project_key} = 'CD' AND ${priority} = 'High' AND ${issue_category} <> 'Mass Update' AND ${hours_time_since_created} > 12)
                then 'Outside SLA'
          when  (${issue_project_key} = 'CD' AND ${priority} = 'Medium' AND ${issue_category} <> 'Mass Update' AND ${hours_time_since_created} > 60)
                then 'Outside SLA'
          when  (${issue_project_key} = 'CD' AND ${priority} = 'Low' AND ${issue_category} <> 'Mass Update' AND ${days_time_since_created} > 7)
                then 'Outside SLA'
          when  (${issue_project_key} in ('OSHD', 'COHD', 'CXAA') AND ${jira_slas.is_sla_breached} = 'Yes' AND ${jira_slas.sla_name} in ('Time to resolution','Time to Resolution - Ticket re-opened - SLA restarted'))
                then 'Outside SLA'
          when  (${issue_project_key} in ('OSHD', 'COHD', 'CXAA') AND ${jira_slas.is_sla_breached} = 'No' AND ${jira_slas.sla_name} in ('Time to resolution','Time to Resolution - Ticket re-opened - SLA restarted'))
                then 'Inside SLA'
          --else 'Inside SLA'
          end;;
    description: "Calculate if ticket resolution is inside/outside SLA"
  }

  dimension: sla_calculation_frt {
    type: string
    label: "SLA First Response"
    sql: case
          when  (${issue_project_key} = 'CD' AND ${issue_category} = 'Mass Update' and ${days_time_since_created} > 4)
                then 'Outside SLA'
          when  (${issue_project_key} = 'CD' AND ${priority} = 'Urgent' AND ${issue_category} <> 'Mass Update' AND ${hours_time_since_created} > 4)
                then 'Outside SLA'
          when  (${issue_project_key} = 'CD' AND ${priority} = 'High' AND ${issue_category} <> 'Mass Update' AND ${hours_time_since_created} > 12)
                then 'Outside SLA'
          when  (${issue_project_key} = 'CD' AND ${priority} = 'Medium' AND ${issue_category} <> 'Mass Update' AND ${hours_time_since_created} > 60)
                then 'Outside SLA'
          when  (${issue_project_key} = 'CD' AND ${priority} = 'Low' AND ${issue_category} <> 'Mass Update' AND ${days_time_since_created} > 7)
                then 'Outside SLA'
          when  (${issue_project_key} in ('OSHD', 'COHD', 'CXAA') AND ${jira_slas.is_sla_breached} = 'Yes' AND ${jira_slas.sla_name} in ('Time to first response','Time to response - Ticket re-opened - SLA restarted'))
                then 'Outside SLA'
          when  (${issue_project_key} in ('OSHD', 'COHD', 'CXAA') AND ${jira_slas.is_sla_breached} = 'No' AND ${jira_slas.sla_name} in ('Time to first response','Time to response - Ticket re-opened - SLA restarted'))
                then 'Inside SLA'
          --else 'Inside SLA'
          end;;
    description: "Calculate if ticket resolution is inside/outside SLA"
  }

  dimension: sla_calculation {
    type: string
    label: "SLA Status"
    sql: case
          when  (${issue_project_key} = 'CD' AND ${issue_category} = 'Mass Update' and ${days_time_since_created} > 4)
                then 'Outside SLA'
          when  (${issue_project_key} = 'CD' AND ${priority} = 'Urgent' AND ${issue_category} <> 'Mass Update' AND ${hours_time_since_created} > 4)
                then 'Outside SLA'
          when  (${issue_project_key} = 'CD' AND ${priority} = 'High' AND ${issue_category} <> 'Mass Update' AND ${hours_time_since_created} > 12)
                then 'Outside SLA'
          when  (${issue_project_key} = 'CD' AND ${priority} = 'Medium' AND ${issue_category} <> 'Mass Update' AND ${hours_time_since_created} > 60)
                then 'Outside SLA'
          when  (${issue_project_key} = 'CD' AND ${priority} = 'Low' AND ${issue_category} <> 'Mass Update' AND ${days_time_since_created} > 7)
                then 'Outside SLA'
          when  (${issue_project_key} in ('OSHD', 'COHD') AND ${jira_slas.is_sla_breached} = 'Yes' AND ${jira_slas.sla_name} in ('Time to resolution','Time to Resolution - Ticket re-opened - SLA restarted'))
                then 'Outside SLA'
          when  (${issue_project_key} in ('OSHD', 'COHD') AND ${jira_slas.is_sla_breached} = 'Yes' AND ${jira_slas.sla_name} in ('Time to first response','Time to response - Ticket re-opened - SLA restarted'))
                then 'Outside SLA'
          else 'Inside SLA'
          end;;
    description: "Calculate if ticket resolution is inside/outside SLA"
  }

  dimension: sla_calculation_temporary {
    type: string
    label: "SLA Status Time to Resolution (Questions & Issues/ Customer Requests)"
    sql: case
           when  (${issue_project_key} in ('OSHD') AND ${jira_slas.is_sla_breached} = 'Yes' AND ${jira_slas.sla_name} in ('Time to Resolution SLA - For Questions & Issues'))
                then 'Outside SLA'
          when  (${issue_project_key} in ('OSHD') AND ${jira_slas.is_sla_breached} = 'Yes' AND ${jira_slas.sla_name} in ('Time to Resolution SLA - For Customer Requests'))
                then 'Outside SLA'
          when  (${issue_project_key} in ('OSHD') AND ${jira_slas.is_sla_breached} = 'No' AND ${jira_slas.sla_name} in ('Time to Resolution SLA - For Customer Requests'))
                then 'Inside SLA'
          --else 'Inside SLA'
          end;;
    description: "Calculate if ticket resolution is inside/outside SLA for OSHD (Questions & Issues/ Customer Requests)"
  }

  dimension: sla_calculation_total_processing_time {
    type: string
    label: "SLA Status for 'Total Processing Time'"
    sql: iff(${jira_slas.is_sla_breached} = 'Yes' AND ${jira_slas.sla_name} in ('Total Processing Time'), 'Outside SLA', 'Inside SLA');;
    description: "Calculate if ticket resolution is inside/outside SLA for 'Total Processing Time'"
  }

  dimension: sla_calculation_total_resolution_time {
    type: string
    label: "SLA Status for 'Total Resolution Time'"
    sql: iff(${jira_slas.is_sla_breached} = 'Yes' AND ${jira_slas.sla_name} in ('Total Resolution Time'), 'Outside SLA', 'Inside SLA');;
    description: "Calculate if ticket resolution is inside/outside SLA for 'Total Resolution Time'"
  }

  dimension: sla_calculation_pending_requestor_sla {
    type: string
    label: "SLA Status for 'Pending Requestor SLA'"
    sql: iff(${jira_slas.is_sla_breached} = 'Yes' AND ${jira_slas.sla_name} in ('Pending Requestor SLA'), 'Outside SLA', 'Inside SLA');;
    description: "Calculate if ticket resolution is inside/outside SLA for 'Pending Requestor SLA'"
  }

  dimension: sla_calculation_l3_processing_time {
    type: string
    label: "SLA Status for 'Escalation SLA'"
    sql: iff(${jira_slas.is_sla_breached} = 'Yes' AND ${jira_slas.sla_name} in ('L3 Processing Time'), 'Outside SLA', 'Inside SLA');;
    description: "Calculate if ticket resolution is inside/outside SLA for 'L3 Processing Time'"
  }

# dimension: sla_frt {
#   type: string
#   label: "SLA First Response Time"
#   sql: case
#         when  (${issue_project_key} in ('OSHD','ESD','FSD','CSD','EEXEOR','FRSD','IPO','LSD') AND ${priority} = 'Urgent' AND ${hours_first_response_time_calculation} > 1)
#               then 'Outside SLA'
#         when  (${issue_project_key} in ('OSHD','ESD','FSD','CSD','EEXEOR','FRSD','IPO','LSD') AND ${priority} = 'High' AND ${hours_first_response_time_calculation} > 4)
#               then 'Outside SLA'
#         when  (${issue_project_key} in ('OSHD','ESD','FSD','CSD','EEXEOR','FRSD','IPO','LSD') AND ${priority} = 'Medium' AND ${hours_first_response_time_calculation} > 12)
#               then 'Outside SLA'
#         when  (${issue_project_key} in ('OSHD','ESD','FSD','CSD','EEXEOR','FRSD','IPO','LSD') AND ${priority} = 'Low' AND ${days_first_response_time_calculation} > 1)
#               then 'Outside SLA'
#         else 'Inside SLA'
#         end;;
#   description: "Calculate if ticket FRT is inside/outside SLA"
# }
#
  dimension: created_month_half {
    type: string
    sql:  case
           when extract(day from ${created_day_raw}) between 1 and 15 then '1st half'
           else '2nd half' end  ;;
    description: "Specify if issue was created in 1st or 2nd half of the month."
  }

  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

  dimension: dynamic_timeframe_created {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${sla_start_timer_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${sla_start_timer_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${sla_start_timer_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${sla_start_timer_quarter})
    END ;;
  }

  dimension: dynamic_timeframe_resolved {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${resolution_day_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${resolution_day_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${resolution_day_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${resolution_day_quarter})
    END ;;
  }

  dimension: dynamic_timeframe_firt_assigned {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${first_assigned_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${first_assigned_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${first_assigned_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${first_assigned_quarter})
    END ;;
  }

  dimension: dynamic_timeframe_ticket_created {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${created_day_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${created_day_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${created_day_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${created_day_quarter})
    END ;;
  }

  dimension: is_resolved_before_due_date  {
    type: yesno
    sql:  case
              when ${resolution_day_raw} < ${due_date_raw} then true end;;
  }


  dimension: is_resolved_before_or_on_due_date  {
    type: yesno
    sql:  case
            when ${created_day_date} = ${due_date_date} and ${resolution_day_date} = ${due_date_date}
              then true
            when ${resolution_day_date} < ${due_date_date}
              then true
          end;;
  description: "Custom definition for PSD. True if resolved before due date, or resolved on due date when created on due date"
  }

  dimension: hrx_daily_tasks_category {
    type: string
    group_label: "HRX dimensions"
    sql: case
          -- verif letter
            when ${issue_type} = 'HRX - Verification Letter' and ${status_category} in ('In Progress', 'To Do') and ${status_name} != 'Pending Another Team' and ${has_linked_hoesd_issues} = 'No'
              then 'HRX - Verification Letter - Actionable'
            when ${issue_type} = 'HRX - Verification Letter' and ${status_category} in ('In Progress', 'To Do') and ${status_name} = 'Pending Another Team' and ${has_linked_hoesd_issues} = 'No'
              then 'HRX - Verification Letter - Not Actionable'

          -- redlines
            when ${issue_type} = 'Subtask' and ${issue_summary} ilike '%HR to Execute%' and ${team} = 'HR Experience' and ${status_category} in ('In Progress', 'To Do') and ${status_name} != 'Pending Another Team'
              then 'HRX - Redlines - Actionable'
            when ${redlining_type} in ('off_plaform', 'on_platform') and ${issue_description} not ilike '%admin.deel.training%' and ${issue_description} not ilike '%Deel QA%' and ${status_category} in ('In Progress', 'To Do')
              then 'HRX - Redlines - Not Actionable'

          -- terminations
            when ${issue_type} = 'Legal - Terminations' and ${status_name} in ('HRX Review', 'Client Approval', 'EOR Signing', 'Pending wet ink', 'Pending affiliate', 'Pending end date') and ${status_category} in ('In Progress', 'To Do')
              then 'HRX - Terminations - Actionable'
            when ${issue_type} = 'Legal - Terminations' and ${status_category} in ('In Progress', 'To Do')
              then 'HRX - Terminations - Not Actionable'

          -- resignations
            when ${issue_type} = 'HRX - Resignations' and ${status_name} in ('HRX Review', 'Client Approval', 'EOR Signing', 'Pending wet ink', 'Pending affiliate', 'Pending end date') and ${status_category} in ('In Progress', 'To Do')
              then 'HRX - Resignations - Actionable'
            when ${issue_type} = 'HRX - Resignations' and ${status_category} in ('In Progress', 'To Do')
              then 'HRX - Resignations - Not Actionable'

          -- GSC Requests
            when ${issue_project_key} in ('HRX', 'COHD', 'OSHD') and ${issue_type} = 'QES Request' and ${status_category} in ('In Progress', 'To Do')
              then 'HRX - GSC Request - Actionable'
            when ${issue_type} = 'HRX - Verification Letter' and ${status_category} in ('In Progress', 'To Do') and ${status_name} != 'Pending Another Team' and ${has_linked_hoesd_issues} = 'Yes'
              then 'HRX - GSC Request - Actionable'
            when ${issue_type} = 'HRX - Verification Letter' and ${status_category} in ('In Progress', 'To Do') and ${status_name} = 'Pending Another Team' and ${has_linked_hoesd_issues} = 'Yes'
              then 'HRX - GSC Request - Not Actionable'

          -- other
            when ${OPS_SD_SubCategory} = 'Employee Experience Service Desk' and ${status_category} in ('In Progress', 'To Do') and ${status_name} != 'Pending Another Team'
              then 'HRX - Other - Actionable'
            when ${OPS_SD_SubCategory} = 'Employee Experience Service Desk' and ${status_category} in ('In Progress', 'To Do') and ${status_name} = 'Pending Another Team'
              then 'HRX - Other - Not Actionable'
          end
    ;;
  }

  dimension: is_created_over_14d_ago_aged_or_expired {
    type: yesno
    group_label: "HRX dimensions"
    label: "Is aged or expired - created over 14d ago"
    sql: datediff('minute', ${created_day_time}, current_timestamp()) / 60 / 24 > 14 ;;
  }

  dimension: is_created_day_between_5_days_end_of_month {
    type: yesno
    sql: case
              when ${created_day_date} > last_day(${created_day_date}::date) - interval '5 days'
              or ${created_day_date} < last_day(dateadd(month, -1,${created_day_date})::date) + interval '6 days'
            then true
          end ;;
  }

#######################
#      MEASURES       #
#######################


  measure: count_incorrectly_requested {
    type: count_distinct
    sql: case when ${is_incorrectly_requested} = 'Yes' then ${id} end ;;
    drill_fields: [issue_detail*]
  }

  measure: incorrectly_requested_percentage {
    type: number
    value_format: "0.0%"
    sql: ${count_incorrectly_requested}* 1.0 /NULLIF(${count},0) ;;
    drill_fields: [issue_detail*]
  }

  measure: bug_percentage {
    type: number
    value_format: "0.0%"
    sql: ${count_bugs}* 1.0 /NULLIF(${count},0) ;;
    drill_fields: [issue_detail*]
  }


  measure: count_cs_dev_bug {
    type: count_distinct
    sql: case when ${is_cs_dev_bug} = 'Yes' then ${id} end ;;
  }

  measure: count_cs_dev_tickets {
    type: count_distinct
    sql: case
            when ${project_name} = 'CS-DEV' then ${id}
            when ${OPS_SD_SubCategory} = 'TechOps - Product Bug Reporting & Technical Operations Request' then ${id}
        end ;;
    #filters: {
    #  field: project_name
    #  value: "CS-DEV"
    #}
    drill_fields: [csdev_detail*]
  }




  measure: cs_dev_tickets_rate {
    type: number
    value_format: "0.0%"
    sql: ${count_cs_dev_tickets}* 1.0 /NULLIF(${count},0) ;;
    drill_fields: [csdev_detail*]
  }

  measure: cs_dev_production_bug_rate {
    type: number
    value_format: "0.0%"
    sql: ${count_cs_dev_bug}* 1.0 /NULLIF(${count},0) ;;
    drill_fields: [csdev_detail*]
  }


  measure: count_bugs {
    type: count_distinct
    sql: case when ${issue_type_is_bug} = 'Yes' then ${id} end ;;
    drill_fields: [issue_detail*]
  }


#  measure: count_reopened {
#    type: count_distinct
#    sql: case when ${is_reopened} = 'Yes' then ${id} end ;;
#    filters: {
#      field: is_reopened
#      value: "yes"
#    }
#    drill_fields: [reopen_detail*]
#  }

  measure: reopen_rate {
    type: number
    value_format: "0.0%"
    sql: ${count_reopened}* 1.0 /NULLIF(${count},0) ;;

  }

  measure: count_distinct_dates {
    label: "Count Distinct Dates Created"
    type: count_distinct
    sql: ${created_day_date} ;;
    drill_fields: [issue_detail* ]
  }


#
#measure: count_reopened {
#  type: sum
#  sql: CASE
#          WHEN times_reopened is not null THEN 1
#          ELSE 0
#       END;;
#  drill_fields: [issue_detail*]
#}
#
#


  measure: count {
    type: count
    drill_fields: [issue_detail*]
    link: {label: "HRX Daily Tasks - detailed list"  url: "{{ HRX_daily_tasks._link }}&sorts=jira_status_duration.total_business_hours_processing_by_ex+desc"}
    link: {label: "EA Redlining - detailed list"  url: "{{ ea_redlining_drill_down._link }}&sorts=fact_jira_issues.created_day_time+asc"}
  }

  measure: count_off_platform_redlining_level_1 {
    type: count
    drill_fields: [issue_detail*]
    filters: [off_platform_redlining_level: "Level 1 - Manual redline request, Level 2 - EA change required, Level 3 - Escalated to HRX"]
    link: {label: "HRX Daily Tasks - detailed list"  url: "{{ HRX_daily_tasks._link }}&sorts=jira_status_duration.total_business_hours_processing_by_ex+desc"}
  }

  measure: count_off_platform_redlining_level_2 {
    type: count
    drill_fields: [issue_detail*]
    filters: [off_platform_redlining_level: "Level 2 - EA change required, Level 3 - Escalated to HRX"]
    link: {label: "HRX Daily Tasks - detailed list"  url: "{{ HRX_daily_tasks._link }}&sorts=jira_status_duration.total_business_hours_processing_by_ex+desc"}
  }

   measure: count_off_platform_redlining_level_3 {
    type: count
    drill_fields: [issue_detail*]
    filters: [off_platform_redlining_level: "Level 3 - Escalated to HRX"]
    link: {label: "HRX Daily Tasks - detailed list"  url: "{{ HRX_daily_tasks._link }}&sorts=jira_status_duration.total_business_hours_processing_by_ex+desc"}
  }

  measure: total_story_points {
    type: sum
    sql: ${TABLE}."STORY_POINTS" ;;
  }

  measure: count_outside_sla {
    label: "Count Outside Time To Resolution SLA"
    type: count_distinct
    sql: case
          when ${sla_calculation_time_to_resolution} = 'Outside SLA' then ${id}
    end;;
    filters: {
      field: sla_calculation_time_to_resolution
      value: "Outside SLA"
    }
    drill_fields: [issue_detail*]
  }

  measure: count_outside_sla_frt {
    label: "Count Outside First Response SLA"
    type: count_distinct
    sql: case
          when ${sla_calculation_frt} = 'Outside SLA' then ${id}
    end;;
    filters: {
      field: sla_calculation_frt
      value: "Outside SLA"
    }
    drill_fields: [issue_detail*]
  }

  measure: count_outside_sla_frt_ttr {
    label: "Count Outside SLA"
    type: count_distinct
    sql: case
          when ${sla_calculation} = 'Outside SLA' then ${id}
    end;;
    filters: {
      field: sla_calculation
      value: "Outside SLA"
    }
    drill_fields: [issue_detail*]
  }

  measure: count_outside_sla_temporary {
    type: count_distinct
    label: "Count Outside SLA OSHD (Questions & Issues/ Customer Requests) "
    sql: case
          when ${sla_calculation_temporary} = 'Outside SLA' then ${id}
    end;;
    filters: {
      field: sla_calculation_temporary
      value: "Outside SLA"
    }
    drill_fields: [issue_detail*]
  }

  measure: count_outside_sla_total_processing_time {
    type: count_distinct
    label: "Count Outside SLA 'Total Processing Time' "
    sql: case
          when ${sla_calculation_total_processing_time} = 'Outside SLA' then ${id}
    end;;
    filters: {
      field: sla_calculation_total_processing_time
      value: "Outside SLA"
    }
    drill_fields: [issue_detail*]
  }

  measure: count_outside_sla_total_resolution_time {
    type: count_distinct
    label: "Count Outside SLA 'Total Resolution Time' "
    sql: case
          when ${sla_calculation_total_resolution_time} = 'Outside SLA' then ${id}
    end;;
    filters: {
      field: sla_calculation_total_resolution_time
      value: "Outside SLA"
    }
    drill_fields: [issue_detail*]
  }

  measure: count_outside_sla_pending_requestor_sla {
    type: count_distinct
    label: "Count Outside SLA 'Pending Requestor SLA' "
    sql: case
          when ${sla_calculation_pending_requestor_sla} = 'Outside SLA' then ${id}
    end;;
    filters: {
      field: sla_calculation_pending_requestor_sla
      value: "Outside SLA"
    }
    drill_fields: [issue_detail*]
  }

  measure: count_outside_l3_processing_time {
    type: count_distinct
    label: "Count Outside SLA 'L3 Processing Time' "
    sql: case
          when ${sla_calculation_l3_processing_time} = 'Outside SLA' then ${id}
    end;;
    filters: {
      field: sla_calculation_l3_processing_time
      value: "Outside SLA"
    }
    drill_fields: [issue_detail*]
  }

  measure: count_is_any_coreops_sla_breached {
    label: "Count any CoreOps SLA breached"
    group_label: "SLAs - Core OPS"
    type: count_distinct
    sql: case
          when ${is_any_coreops_sla_breached} = 'Yes' then ${id}
    end;;
    filters: {
      field: is_any_coreops_sla_breached
      value: "Yes"
    }
    drill_fields: [issue_detail*]
  }

  measure: count_is_coreops_sla_response_breached {
    label: "Count CoreOps response SLA breached"
    group_label: "SLAs - Core OPS"
    type: count_distinct
    sql: case
          when ${is_coreops_sla_response_breached} = 'Yes' then ${id}
    end;;
    filters: {
      field: is_coreops_sla_response_breached
      value: "Yes"
    }
    drill_fields: [issue_detail*]
  }

  measure: count_is_coreops_sla_resolution_breached {
    label: "Count CoreOps resolution SLA breached"
    group_label: "SLAs - Core OPS"
    type: count_distinct
    sql: case
          when ${is_coreops_sla_resolution_breached} = 'Yes' then ${id}
    end;;
    filters: {
      field: is_coreops_sla_resolution_breached
      value: "Yes"
    }
    drill_fields: [issue_detail*]
  }

  measure: count_and_percentage_hovering {
    type: count
    drill_fields: [issue_detail*]
    html: {{ rendered_value }} ({{ count_percent._rendered_value }});;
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
    type: count

    filters: {
      field: status_category
      value: "Done"
    }
    drill_fields: [issue_detail*]
  }

  measure: distinct_issues {
    type: count_distinct
    sql: ${id} ;;
    drill_fields: [issue_detail*]
  }

  measure: count_l3_escalated {
    type: count_distinct
    sql: case when ${is_l3_escalated} = 'Yes' then ${id} end;;
    filters: {
      field: is_l3_escalated
      value: "yes"
    }
    drill_fields: [issue_detail*]
  }

  measure: l3_escalated_pct {
    label: "L3 Escalated %"
    group_label: "CX Custom Measures"
    type: number
    value_format: "0.0%"
    sql: ${count_l3_escalated}* 1.0 /NULLIF(${count},0) ;;
    drill_fields: [issue_detail*]
  }

### TIME FROM NEW TO RESOLUTION (excluding escalated tickets) - TEAM PERFORMANCE MEASURE ###
  measure: avg_minutes_to_resolve_from_new_excl_escalations {
    type: average
    label: "Avg minutes to resolve (escalations excluded)"
    group_label: "Time from new to resolved (escalations excluded)"
    value_format: "0.0"
    sql: datediff('minute', ${sla_start_timer_raw}, ${resolution_day_raw}) - coalesce(${oshd_duration_min_of_escalated_tickets},0) ;;
    drill_fields: [issue_detail*]
  }

  measure: median_minutes_to_resolve_from_new_excl_escalations {
    type: number
    label: "Median minutes to resolve (escalations excluded)"
    group_label: "Time from new to resolved (escalations excluded)"
    value_format: "0.0"
    sql: median(datediff('minute', ${sla_start_timer_raw}, ${resolution_day_raw}) - coalesce(${oshd_duration_min_of_escalated_tickets},0)) ;;
    drill_fields: [issue_detail*]
  }

  measure: avg_hours_to_resolve_from_new_excl_escalations {
    type: average
    label: "Avg hours to resolve"
    group_label: "Time from new to resolved (escalations excluded)"
    value_format: "0.0"
    sql: datediff('minute', ${sla_start_timer_raw}, ${resolution_day_raw})/60 - coalesce(${oshd_duration_min_of_escalated_tickets},0)/60 ;;
    drill_fields: [issue_detail*]
  }

  measure: median_hours_to_resolve_from_new_excl_escalations {
    type: number
    label: "Median hours to resolve"
    group_label: "Time from new to resolved (escalations excluded)"
    value_format: "0.0"
    sql: median(datediff('minute', ${sla_start_timer_raw}, ${resolution_day_raw})/60 - coalesce(${oshd_duration_min_of_escalated_tickets},0)/60) ;;
    drill_fields: [issue_detail*]
  }

  measure: count_fincrime_accounts {
    type: sum
    sql: ${fincrime_accounts_count} ;;
    description: "Numerical field which indicates the number of accounts being reviewed in the ticket"
  }

### TIME FROM NEW TO RESOLUTION (including escalated tickets) - GENERAL MEASURE ###
  measure: avg_minutes_to_resolve_from_new_incl_escalations {
    type: average
    label: "Avg minutes to resolve"
    group_label: "Time from new to resolved (escalations included)"
    value_format: "0.0"
    sql: datediff('minute', ${sla_start_timer_raw}, ${resolution_day_raw});;
    drill_fields: [issue_detail*]
  }

  measure: median_minutes_to_resolve_from_new_incl_escalations {
    type: number
    label: "Median minutes to resolve"
    group_label: "Time from new to resolved (escalations included)"
    value_format: "0.0"
    sql: median(datediff('minute', ${sla_start_timer_raw}, ${resolution_day_raw})) ;;
    drill_fields: [issue_detail*]
  }

  measure: avg_hours_to_resolve_from_new_incl_escalations {
    type: average
    label: "Avg hours to resolve"
    group_label: "Time from new to resolved (escalations included)"
    value_format: "0.0"
    sql: datediff('minute', ${sla_start_timer_raw}, ${resolution_day_raw})/60 ;;
    drill_fields: [issue_detail*]
  }

  measure: avg_days_to_resolve_from_new_incl_escalations {
    type: average
    label: "Avg days to resolve"
    group_label: "Time from new to resolved (escalations included)"
    value_format: "0.0"
    sql: datediff('day', ${sla_start_timer_raw}, ${resolution_day_raw}) ;;
    drill_fields: [issue_detail*]
  }

  measure: median_hours_to_resolve_from_new_incl_escalations {
    type: number
    label: "Median hours to resolve"
    group_label: "Time from new to resolved (escalations included)"
    value_format: "0.0"
    sql: median(datediff('minute', ${sla_start_timer_raw}, ${resolution_day_raw})/60) ;;
    drill_fields: [issue_detail*]
  }

### TIME FROM NEW TO FIRST RESPONSE ###
  measure: avg_minutes_to_response_from_new {
    type: average
    label: "Avg minutes to first response"
    group_label: "Time to first response"
    value_format: "0.0"
    sql: datediff('minute', ${sla_start_timer_raw}, ${first_response_time_raw}) ;;
    drill_fields: [issue_detail*]
  }

  measure: median_minutes_to_response_from_new {
    type: number
    label: "Median minutes to first response"
    group_label: "Time to first response"
    value_format: "0.0"
    sql: median(datediff('minute', ${sla_start_timer_raw}, ${first_response_time_raw})) ;;
    drill_fields: [issue_detail*]
  }

  measure: avg_hours_to_response_from_new {
    type: average
    label: "Avg hours to first response"
    group_label: "Time to first response"
    value_format: "0.0"
    sql: datediff('minute', ${sla_start_timer_raw}, ${first_response_time_raw})/60 ;;
    drill_fields: [issue_detail*]
  }

  measure: median_hours_to_response_from_new {
    type: number
    label: "Median hours to first response"
    group_label: "Time to first response"
    value_format: "0.0"
    sql: median(datediff('minute', ${sla_start_timer_raw}, ${first_response_time_raw})/60) ;;
    drill_fields: [issue_detail*]
  }

### TIME FROM FIRST RESPONSE TO RESOLUTION (excluding escalated tickets) - TEAM PERFORMANCE MEASURE ###
  measure: avg_minutes_to_resolve_from_first_response_excl_escalations {
    type: average
    label: "Avg minutes to resolve"
    group_label: "Time from first response to resolved (escalations excluded)"
    value_format: "0.0"
    sql: datediff('minute', ${first_response_time_raw}, ${resolution_day_raw}) - coalesce(${oshd_duration_min_of_escalated_tickets},0) ;;
    drill_fields: [issue_detail*]
  }

  measure: median_minutes_to_resolve_from_first_response_excl_escalations {
    type: number
    label: "Median minutes to resolve"
    group_label: "Time from first response to resolved (escalations excluded)"
    value_format: "0.0"
    sql: median(datediff('minute', ${first_response_time_raw}, ${resolution_day_raw}) - coalesce(${oshd_duration_min_of_escalated_tickets},0)) ;;
    drill_fields: [issue_detail*]
  }

  measure: avg_hours_to_resolve_from_first_response_excl_escalations {
    type: average
    label: "Avg hours to resolve"
    group_label: "Time from first response to resolved (escalations excluded)"
    value_format: "0.0"
    sql: datediff('minute', ${first_response_time_raw}, ${resolution_day_raw})/60 - coalesce(${oshd_duration_min_of_escalated_tickets},0)/60 ;;
    drill_fields: [issue_detail*]
  }

  measure: median_hours_to_resolve_from_first_response_excl_escalations {
    type: number
    label: "Median hours to resolve"
    group_label: "Time from first response to resolved (escalations excluded)"
    value_format: "0.0"
    sql: median(datediff('minute', ${first_response_time_raw}, ${resolution_day_raw})/60 - coalesce(${oshd_duration_min_of_escalated_tickets},0)/60) ;;
    drill_fields: [issue_detail*]
  }

### TIME FROM FIRST RESPONSE TO RESOLUTION (including escalated tickets) - GENERAL MEASURE ###
  measure: avg_minutes_to_resolve_from_first_response_incl_escalations {
    type: average
    label: "Avg minutes to resolve"
    group_label: "Time from first response to resolved (escalations included)"
    value_format: "0.0"
    sql: datediff('minute', ${first_response_time_raw}, ${resolution_day_raw}) ;;
    drill_fields: [issue_detail*]
  }

  measure: median_minutes_to_resolve_from_first_response_incl_escalations {
    type: number
    label: "Median minutes to resolve"
    group_label: "Time from first response to resolved (escalations included)"
    value_format: "0.0"
    sql: median(datediff('minute', ${first_response_time_raw}, ${resolution_day_raw})) ;;
    drill_fields: [issue_detail*]
  }

  measure: avg_hours_to_resolve_from_first_response_incl_escalations {
    type: average
    label: "Avg hours to resolve"
    group_label: "Time from first response to resolved (escalations included)"
    value_format: "0.0"
    sql: datediff('minute', ${first_response_time_raw}, ${resolution_day_raw})/60 ;;
    drill_fields: [issue_detail*]
  }

  measure: median_hours_to_resolve_from_first_response_incl_escalations {
    type: number
    label: "Median hours to resolve"
    group_label: "Time from first response to resolved (escalations included)"
    value_format: "0.0"
    sql: median(datediff('minute', ${first_response_time_raw}, ${resolution_day_raw})/60)  ;;
    drill_fields: [issue_detail*]
  }

### TIME FROM NEW TO FIRST ASSIGNED ###
  measure: avg_minutes_to_assign {
    type: average
    label: "Avg minutes to assign"
    group_label: "Time from new to first assigned"
    value_format: "0.0"
    sql: datediff('minute', ${created_day_raw}, ${first_assigned_time}) ;;
    drill_fields: [issue_detail*]
  }

  measure: median_minutes_to_assign {
    type: number
    label: "Median minutes to assign"
    group_label: "Time from new to first assigned"
    value_format: "0.0"
    sql: median(datediff('minute', ${created_day_raw}, ${first_assigned_time})) ;;
    drill_fields: [issue_detail*]
  }

  measure: avg_hours_to_assign {
    type: average
    label: "Avg hours to assign"
    group_label: "Time from new to first assigned"
    value_format: "0.0"
    sql: datediff('minute', ${created_day_raw}, ${first_assigned_time})/60 ;;
    drill_fields: [issue_detail*]
  }

  measure: median_hours_to_assign {
    type: number
    label: "Median hours to assign"
    group_label: "Time from new to first assigned"
    value_format: "0.0"
    sql: median(datediff('minute', ${created_day_raw}, ${first_assigned_time})/60) ;;
    drill_fields: [issue_detail*]
  }

### TIME FROM NEW TO NOW (FOR UNRESOLVED TICKETS) ###
  measure: avg_minutes_from_created_to_now {
    type: average
    label: "Avg minutes since created"
    group_label: "Time since created"
    value_format: "0.0"
    sql: case when ${resolution_day_raw} is null then datediff('minute', ${sla_start_timer_raw}, CURRENT_TIMESTAMP::TIMESTAMP) end ;;
    drill_fields: [issue_detail*]
  }

  measure: median_minutes_from_created_to_now {
    type: number
    label: "Median minutes since created"
    group_label: "Time since created"
    value_format: "0.0"
    sql: median(case when ${resolution_day_raw} is null then datediff('minute', ${sla_start_timer_raw}, CURRENT_TIMESTAMP::TIMESTAMP) end) ;;
    drill_fields: [issue_detail*]
  }

  measure: avg_hours_from_created_to_now {
    type: average
    label: "Avg hours since created"
    group_label: "Time since created"
    value_format: "0.0"
    sql: (case when ${resolution_day_raw} is null then datediff('minute', ${sla_start_timer_raw}, CURRENT_TIMESTAMP::TIMESTAMP) end)/60 ;;
    drill_fields: [issue_detail*]
  }

  measure: median_hours_from_created_to_now {
    type: number
    label: "Median hours since created"
    group_label: "Time since created"
    value_format: "0.0"
    sql: median((case when ${resolution_day_raw} is null then datediff('minute', ${sla_start_timer_raw}, CURRENT_TIMESTAMP::TIMESTAMP) end)/60)  ;;
    drill_fields: [issue_detail*]
  }

  ### TIME FROM LAST UPDATE TO NOW OR RESOLVED ###

  dimension: hours_since_last_update {
    type: number
    label: "Hours since last update"
    group_label: "Time since last update"
    value_format: "0.0"
    sql: datediff('minute', greatest(${last_field_update_date_raw},${last_comment_date_raw}), coalesce(${resolution_day_raw},CURRENT_TIMESTAMP::TIMESTAMP))/60 ;;
    drill_fields: [issue_detail*]
    description: "Hours since last issue update - last field update or comment."
  }

  dimension: days_since_last_update {
    type: number
    label: "Days since last update"
    group_label: "Time since last update"
    value_format: "0.0"
    sql: datediff('hour', greatest(${last_field_update_date_raw},${last_comment_date_raw}), coalesce(${resolution_day_raw},CURRENT_TIMESTAMP::TIMESTAMP))/24 ;;
    drill_fields: [issue_detail*]
    description: "Days since last issue update - last field update or comment."
  }

  measure: avg_hours_since_last_update {
    type: average
    label: "Avg hours since last update"
    group_label: "Time since last update"
    value_format: "0.0"
    sql: ${hours_since_last_update} ;;
    drill_fields: [issue_detail*]
  }

  measure: median_hours_since_last_update {
    type: number
    label: "Median hours since last update"
    group_label: "Time since last update"
    value_format: "0.0"
    sql: median(${hours_since_last_update}) ;;
    drill_fields: [issue_detail*]
  }

  measure: avg_days_since_last_update {
    type: average
    label: "Avg days since last update"
    group_label: "Time since last update"
    value_format: "0.0"
    sql: ${days_since_last_update} ;;
    drill_fields: [issue_detail*]
  }

  measure: median_days_since_last_update {
    type: number
    label: "Median days since last update"
    group_label: "Time since last update"
    value_format: "0.0"
    sql: median(${days_since_last_update}) ;;
    drill_fields: [issue_detail*]
  }

  measure: handled_by_service_ops {
    type: sum
    sql: case
          when ${team_handling} = 'Service Ops' then 1
          else 0
        end;;
    drill_fields: [issue_detail*]
  }

  measure: count_escalated {
    type: sum
    sql: case
          when ${was_escalated} = true then 1
          else 0
        end;;
    drill_fields: [issue_detail*]
  }

  measure: escalated_pct {
    label: "Escalated %"
    type: number
    value_format: "0.0%"
    sql: ${count_escalated}* 1.0 /NULLIF(${count},0) ;;
    drill_fields: [issue_detail*]
    description: "% tickets ever were in Escalated Status"
  }

  measure: count_escalated_to_payments_team {
    type: sum
    sql: case
          when ${was_escalated} = true and ${team_handling} = 'Payments Team' then 1
          else 0
        end;;
    drill_fields: [issue_detail*]
  }

  measure: number_of_tasks {
    type: count_distinct
    sql:
      CASE WHEN ${issue_type} = 'Task'
      THEN ${id}
      END ;;
    drill_fields: [issue_detail*]
  }

  measure: done_vs_total_issues {
    type: number
    value_format: "0.0%"
    sql:${number_of_closed_issues}/NULLIF(${distinct_issues},0);;
    drill_fields: [issue_detail*]
  }

  measure: closed_vs_open_rate {
    type: number

  }

  measure: count_percent {
    type: percent_of_total
    sql: ${count} ;;
    drill_fields: [issue_detail*]
  }

  measure: avg_hs_to_resolution {
    type: average
    precision: 2
    value_format: "0.00"
    sql: ${hs_to_resolution} ;;
    drill_fields: [issue_detail*]
  }

  measure: median_hs_to_resolution {
    type: number
    value_format: "0.00"
    sql: median(${hs_to_resolution}) ;;
    drill_fields: [issue_detail*]
  }

  measure: avg_number_of_assignees {
    type: average
    precision: 2
    value_format: "0.0"
    sql: ${number_of_assignees} ;;
    drill_fields: [issue_detail*]
  }

  measure: avg_number_of_comments {
    type: average
    precision: 2
    value_format: "0.0"
    sql: ${number_of_comments} ;;
    drill_fields: [issue_detail*]
  }

  measure: avg_number_of_escalated_issues_oshd {
    type: average
    precision: 2
    value_format: "0.0"
    sql: ${oshd_number_of_escalated_tickets} ;;
    drill_fields: [issue_detail*]
  }

  measure: count_resolved_before_target_end {
    label: "Count Resolved before Target End"
    type: count_distinct
    sql: case
          when ${is_resolved_before_target_end} = true then ${id}
    end;;
    filters: {
      field: is_resolved_before_target_end
      value: "Yes"
    }
    drill_fields: [issue_detail*]
  }

  measure: count_perc_resolved_before_target_end {
    label: "% Resolved before Target End (Inside Custom SLA)"
    type: number
    value_format: "0.0%"
    sql: ${count_resolved_before_target_end}* 1.0 /NULLIF(${count},0);;
    drill_fields: [issue_detail*]
  }

  measure: count_created_near_eom {
    type: count_distinct
    label: "Count Created near EOM (±5 days)"
    sql: case when ${is_created_day_between_5_days_end_of_month} = true then ${id} end ;;
    filters: [is_created_day_between_5_days_end_of_month: "Yes"]
    drill_fields: [issue_detail*]
  }

  measure: count_created_mtd {
    type: count_distinct
    label: "Count Created MTD"
    sql: CASE WHEN
      date_part('day', CURRENT_TIMESTAMP) >= date_part('day', ${created_day_raw})
      THEN ${id} ELSE NULL END ;;
    drill_fields: [issue_detail*]
  }

  # DUMMY MEASURES FOR DRILL DOWN

  measure: ea_redlining_drill_down {
    drill_fields: [ea_redlining_detail*]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: HRX_daily_tasks {
    drill_fields: [hrx_daily_tasks_details*]
    hidden:yes
    sql: 1=1 ;;
  }

  # SETS

  set: csdev_detail {
    fields: [jira_issue_link, created_day_date, times_reopened, status_name,status_category, priority,issue_category,team_handling, assignee,issue_type, project_name, issue_summary ]

  }


  set: reopen_detail {
    fields: [jira_issue_link, created_day_date,issue_reopened, times_reopened, status_name,status_category, priority,issue_category,team_handling, assignee,issue_type, project_name, issue_summary ]

  }


  set: issue_detail {
    fields: [jira_issue_link, issue_summary, OPS_SD_SubCategory, issue_type, status_name, status_category, priority, issue_category, team_handling, assignee, project_name, created_day_time, first_assigned_time, resolution_day_time, avg_hours_to_response_from_new, avg_hours_to_resolve_from_first_response_excl_escalations, avg_hours_to_resolve_from_new_excl_escalations, oshd_number_of_escalated_tickets, oshd_duration_hours_of_escalated_tickets, avg_number_of_comments]
  }

  set: ea_redlining_detail {
    fields: [jira_issue_link, issue_summary, OPS_SD_SubCategory, issue_type, status_name, assignee, project_name, reporter, reporter_groups, created_day_time, contract_organization.company_name, contract_organization.csm]
  }

  set: hrx_daily_tasks_details {
    fields: [
      fact_jira_issues.issue_key,
      fact_jira_issues.jira_issue_link,
      fact_jira_issues.assignee,
      fact_jira_issues.standardised_employment_country,
      fact_jira_issues.issue_type,
      fact_jira_issues.sla_start_timer_raw,
      fact_jira_issues.resolution_day_raw,
      fact_jira_issues.sla_start_timer_raw,
      fact_jira_issues.days_since_last_update,
      fact_jira_issues.number_of_comments,
      jira_status_duration.total_hours_processing_by_ex,
      jira_status_duration.total_business_hours_processing_by_ex
    ]
  }

  set: issues_view_pure_set {
    fields: [created_day_raw, sla_start_timer_raw, first_response_time_raw , first_assigned_raw , resolution_day_raw , due_date_raw , issue_project_key, jira_issue_link , jira_epic_link, issue_key, team_name, label_tag, priority, priority_order, project_category, status_category, status_sop_category, epic_name, epic_key, top_epic_name, top_epic_key, top_epic_issue_id, epic_issue_id, team_handling, team_handling_group, status_name, issue_type, resolution_comment, assignee, assignee_email, team_lead, project_name, issue_type_is_task, issue_type_is_bug, issue_type_is_task_subtask, issue_category, issue_description, issue_summary, bug_discovered_on, has_code_changes, was_escalated, story_points, times_reopened, is_reopened, issue_reopened, is_cs_dev_bug, hs_to_resolution, client_name_requester, legal_request_type, days_open, region_legal, created_date_category, sla_start_timer_category, contractor_email, OPS_SD_SubCategory, team_owning_the_request, number_of_assignees, number_of_comments , oshd_main_or_escalated_type , oshd_number_of_escalated_tickets, oshd_duration_min_of_escalated_tickets , oshd_duration_hours_of_escalated_tickets, last_comment_date_raw, last_field_update_date_raw, oshd_tier, oshd_subcategory, oshd_subcategory_2, oshd_request_type, oshd_gap_type, oshd_is_bug, payments_oshd_tier, incorrectly_requested_where_should_have_been_created_instead, is_incorrectly_requested, corresponding_type_of_this_request, decline_reason, assignees, reporter, reporter_groups, employment_country, standardised_employment_country, withdrawal_provider, eor_main_category, withdrawal_currency, what_is_lacking_escalation_reason, what_is_lacking_author_name, what_type_of_access_is_required, what_type_of_access_is_required_author_name, reasons_for_handover, reasons_for_handover_author_name, payroll_product_area, global_payroll_area, main_category_global_payroll, does_the_fix_require_deployment, was_escalated_to_enginnering, was_escalated_to_fintechops, was_escalated_to_techops, contractor_name, amount_to_be_refunded, deel_user_profile_id, admin_link_to_the_profile, product_line_assignment, payroll_month, was_this_false_alarm, zd_escalator,zd_escalator_team, zd_escalator_pod, zd_escalator_age, release_date, release_pm, product_ops, release_tier, release_product_area, release_type, gtm_item, financial_implications, caused_by_issue_financial_implications, gtm_stakeholders, caused_by_issue_ids, caused_by_issue_keys, caused_by_issue_statuses, ea_redlines, customer_tier, redlining_type, ea_redlining_organization_id, ea_redlining_contract_oid,admin_contract_link, contract_oid, issue_domain, is_l3_escalated, gtm_issue_link, all_countries, is_customer_request, is_coreops_sla_response_breached,is_coreops_sla_resolution_breached,is_any_coreops_sla_breached, is_this_for_eor_or_gp, escalation_onhold_on_other_team, target_end_raw,is_resolved_before_target_end, on_hold_on_other_team,was_ever_onhold_on_3rd_party,was_ever_on_3rd_party_enquiry_status, form_name, size, manual_redlines_ea_change_required, off_platform_redlining_level,l2_and_l3_main_or_sub_category, team, escalate_to,cxaa_request_type, cxaa_root_cause, cxaa_root_cause_comment,count_linked_hoesd_issues, has_linked_hoesd_issues
      ,gm_contract_id, gm_country, gm_visa_type_array, gm_internal_visa,gm_visa_issuance_date_raw, gm_visa_expiration_date_raw,gm_primary_applicant_fee_invoice_issued_date_raw,gm_dependent_fee_invoice_issued_date_raw, gm_documentation_fee_invoice_issued_date_raw,gm_cancellation_fee_invoice_issued_date_raw,days_gm_days_until_visa_expiration, rr_department, rr_what_kind_of_op_risk, rr_data_breach_has_occured , rr_kind_of_third_party_risk, rr_kind_of_tech_risk, rr_kind_of_data_risk,rr_kind_of_regulotaroy_risk, rr_kind_of_data_breach,rr_description_of_impact, rr_usd_amount_financial_impact,rr_number_of_users_affected, rr_impact_type, rr_risk_severity , rr_risk_probability, rr_actions_taken_to_remedy, rr_describe_actions_taken,rr_describe_planned_actions, rr_final_risk_event_score,rr_risk_manager_name, rr_risk_owner_name, rr_mass_terminations, rr_risk_type, rr_product_area, rr_team, rr_slack_channel, rr_due_date, pf_client,pf_client_admin_link, pf_client_tier, pf_client_arr, pf_churn_risk_score,pf_churn_risk_justification, pf_description, pf_desired_solution,pf_csm_piority_score, pf_csm_piority_justification, pf_product_vertical, pf_business_unit, pf_feature_location, pf_possible_disadvantages, pf_jira_zd_link,pf_growth_opp, pf_due_date_raw, pf_timestamp_raw, pf_product_category, pf_reporter_team, pf_status_grouping, opsf_business_unit, opsf_churn_risk_score, opsf_type_of_issue, opsf_issue_manager, opsf_issue_owner, opsf_program, opsf_simplesat_id , opsf_nps_issue_type, opsf_nps_score, opsf_nps_status, opsf_nps_user_comment,psd_payroll_root_cause, psd_initial_ticket_quality,psd_quality_label_reason, days_time_since_created ,custom_cx_level_category, days_time_since_assigned, status_category_modified,created_month_half, is_resolved_before_due_date, is_resolved_before_or_on_due_date, hrx_daily_tasks_category, total_story_points, count_is_any_coreops_sla_breached,count_is_coreops_sla_response_breached, count_is_coreops_sla_resolution_breached, count_and_percentage_hovering, number_of_open_issues, number_of_closed_issues, distinct_issues , count_l3_escalated,count
]
  }

}
