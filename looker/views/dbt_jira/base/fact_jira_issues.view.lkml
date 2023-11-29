view: fact_jira_issues {
    sql_table_name: "DBT_JIRA"."FACT_JIRA_ISSUES"

      ;;

  dimension_group: created_day{
    type: time
    label: "Created At"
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
    description: "This dimension represents the timestamp when an issue was created. It provides information about the exact date and time an issue was initially reported or registered within the system. The dimension offers various timeframes for analysis, from raw timestamp to higher-level time units like hour, day, week, month, quarter, and year. This information is valuable for understanding the distribution of issue creation over different time intervals and identifying any patterns or trends over time."
  }

dimension_group: sla_start_timer{
  type: time
  label: "SLA Started At"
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
  description: "Timestamp when the SLA (Service Level Agreement) calculation for an issue started. The field considers the issue creation or latest reopening as the SLA starting timestamp. The dimension offers various timeframes for analysis, from raw timestamp to higher-level time units like hour, day, week, month, quarter, and year. This information is valuable for understanding the distribution of issue sla starting time over different time intervals and identifying any patterns or trends over time."
}

  dimension: sla_start_timer_category {
    type: string
    label: "SLA Started at Category"
    sql: ${TABLE}."SLA_STARTING_TIMER_CATEGORY" ;;
    description: "Defines categories to classify the starting point for Service Level Agreement (SLA). It consider as categories the events that have occurred within the past 30 days  or a separate category for events older than 30 days +"
  }


 dimension_group: first_response_time{
   type: time
   label: "First Response at"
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
    label: "First Assigned at"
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
    label: "Resolved at"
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
    label: "Due Date at"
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

  dimension: parent_id {
    type: number
    hidden: yes
    sql: ${TABLE}."PARENT_ID" ;;
    description: "JIRA Issue Parent Issue Identifier"
  }

 dimension: issue_project_key {
   label: "Project Key"
   type: string
   sql: ${TABLE}."PROJECT_KEY" ;;
  description: "JIRA Project Key Identifier"
 }

  dimension: issue_key {
    label: "Issue Key"
    type: string
    sql: ${TABLE}."ISSUE_KEY"  ;;
    description: "Issue Key identifier in Jira"
  }

  dimension: fincrime_type_of_review_requested {
    label: "Fincrime Type of Review Requested"
    type: string
    sql: ${TABLE}."FINCRIME_TYPE_OF_REVIEW_REQUESTED"  ;;
    description: "Categorical field which indicates the type of fincrime review requested on a ticket"
  }

    dimension: fincrime_type_of_fraud_incident {
    type: string
      label: "Fincrime Type of Fraud Incident"
    sql: ${TABLE}."FINCRIME_TYPE_OF_FRAUD_INCIDENT"  ;;
    description: "Categorical field which indicates the type of fincrime fraud incident on a ticket"
  }

  dimension: fincrime_accounts_count {
    label: "Fincrime Account Count"
    type: number
    sql: ${TABLE}."FINCRIME_ACCOUNTS_COUNT"  ;;
    description: "Numerical field which indicates the number of accounts being reviewed in the ticket"
  }

  dimension: team_name {
      label: "Team Name"
      type: string
      sql: ${TABLE}."PROJECT_NAME" ;;
      description: "Indicates Team/Project Name"
    }

  dimension: priority {
      label: "Priority"
      type: string
      sql: ${TABLE}."PRIORITY" ;;
      description: "Urgent, high, medium, low or no priority"
      group_label: "Priority dimensions"
  }

  dimension: priority_order {
      label: "Priority Order"
      type: string
      sql: ${TABLE}."PRIORITY_ORDER" ;;
      description: "1) Urgent, 2) High, 3) Medium, 4) Low, 5) No priority"
      group_label: "Priority dimensions"
  }

  dimension: project_category {
    label: "Priority Category"
    type: string
    sql: ${TABLE}."PROJECT_CATEGORY" ;;
    description: "If project is related to product."
  }

  dimension: status_category {
    label: "Status Category"
    type: string
    sql: ${TABLE}."STATUS_CATEGORY" ;;
    description: "To Do, In Progress, Done."
  }

  dimension: epic_name {
    label: "Epic Name"
    type: string
    sql: ${TABLE}."EPIC_NAME" ;;
    description: "Epic Issue name"
  }

  dimension: epic_key {
    label: "Epic Key"
    type: string
    sql: ${TABLE}."EPIC_KEY" ;;
    description: "Epic key"
  }

  dimension: top_epic_name {
    label: "Top Epic Name"
    type: string
    sql: ${TABLE}."TOP_EPIC_NAME" ;;
    description: "Top epic name"
  }

   dimension: top_epic_key {
    label: "Top Epic Key"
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

  dimension: team_lead {
    type: string
    sql: ${TABLE}."LEAD_NAME" ;;
    description: "Assignee Lead."
  }

  dimension: assignee_department {
    label: "Assignee Department"
    group_label: "Deel Org Chart"
    type: string
    sql: ${TABLE}.assignee_department ;;
    description: "Asignee Department defined in the Deel platform"
  }

  dimension: assignee_direct_manager_email {
    label: "Assignee Direct Manager Email"
    group_label: "Deel Org Chart"
    type: string
    sql: ${TABLE}.assignee_direct_manager_email ;;
    description: "Direct Manager email defined in the Deel platform"
  }

  dimension: assignee_direct_manager_name {
    label: "Assignee Direct Manager Name"
    group_label: "Deel Org Chart"
    type: string
    sql: ${TABLE}.assignee_direct_manager_name ;;
    description: "Direct Manager Name defined in the Deel platform"
  }

  dimension: project_name {
    type: string
    sql: ${TABLE}."PROJECT_NAME" ;;
    description: "Project Name defined in JIRA."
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

  dimension_group: epic_start_date_issues{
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
    sql: ${TABLE}."EPIC_CHILD_EARLIEST_START_DATE" ;;
    description: "The first time an epic issue was picked up"
  }

  dimension_group: epic_end_date_issues{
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
    sql: ${TABLE}."EPIC_CHILD_LATEST_END_DATE" ;;
    description: "The last time an epic issue was closed"
  }

  dimension_group: first_sprint_added_time{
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
    sql: ${TABLE}."FIRST_SPRINT_ADDED_TIME" ;;
    description: "The first time an issue was added to a sprint"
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

  dimension: hs_to_resolution {
    type: number
    sql: ${TABLE}."HOURS_TO_RESOLUTION" ;;
    description: "Hours from ticket creation to resolution"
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

  dimension: fintech_and_connectivity_team {
    type: string
    sql: ${TABLE}."FINTECH_AND_CONNECTIVITY_TEAM";;
    description: "Fintech & Connectivity Teams"
  }

  dimension: fintech_and_connectivity_oshd_tier {
    type: string
    sql: ${TABLE}."FINTECH_AND_CONNECTIVITY_OSHD_TIER";;
    description: "Fintech & Connectivity OSHD Tier"
  }

  dimension: incorrectly_requested_where_should_have_been_created_instead {
    label: "Incorrectly Requested - Which Team should have received it instead"
    type: string
    sql: ${TABLE}."INCORRECTLY_REQUESTED" ;;
    description: "When ticket is declined, indicates to which team should have been requested instead"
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

  dimension: reporter_email {
    type: string
    sql: ${TABLE}."REPORTER_EMAIL" ;;
    description: "Reporter Email"
  }

  dimension: reporter_department {
    label: "Reporter Department"
    group_label: "Deel Org Chart"
    type: string
    sql: ${TABLE}.reporter_department ;;
    description: "Reporter Department defined in the Deel platform"
  }

  dimension: reporter_direct_manager_email {
    label: "Reporter Direct Manager Email"
    group_label: "Deel Org Chart"
    type: string
    sql: ${TABLE}.reporter_direct_manager_email ;;
    description: "Reporter Direct Manager email defined in the Deel platform"
  }

  dimension: reporter_direct_manager_name {
    label: "Reporter Direct Manager Name"
    group_label: "Deel Org Chart"
    type: string
    sql: ${TABLE}.reporter_direct_manager_name ;;
    description: "Reporter Direct Manager Name defined in the Deel platform"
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

  dimension: customer_size {
    type: string
    sql: ${TABLE}.customer_size ;;
    description: "Customer_size, JIRA customfield customfield_11306"
  }

  dimension: eor_compliance_team {
    group_label: "EOR Compliance Team"
    label: "EC Team"
    type: string
    sql: ${TABLE}.ec_team ;;
    description: "EC Team for EC Project, JIRA customfield customfield_13780. Owner: Karl Hellström"
  }

  dimension: ec_legal_watch_team {
    group_label: "EOR Compliance Team"
    label: "Legal Watch - Team"
    type: string
    sql: ${TABLE}.ec_legal_watch_team ;;
    description: "EC Project: Legal Watch - Team -
                  label: Legal Watch - Team -
                  Source: JIRA  - customfield_13790 -
                  Business Owner: tiago@deel.com."
  }

  dimension: ec_kt_due_date {
    group_label: "EOR Compliance Team"
    label: "Due Date for Knowledge Team"
    type: date
    sql: ${TABLE}.ec_kt_due_date ;;
    description: "EC Project: Due Date for Knowledge Team -
                  label: Due Date for Knowledge Team -
                  Source: JIRA  - customfield_13977 -
                  Business Owner: tiago@deel.com."
  }

  dimension: ec_cfm_due_date {
    group_label: "EOR Compliance Team"
    label: "Due Date for CFM"
    type: date
    sql: ${TABLE}.ec_cfm_due_date ;;
    description: "EC Project: Due Date for CFM -
                  label: Due Date for CFM -
                  Source: JIRA  - customfield_13976 -
                  Business Owner: tiago@deel.com."
  }

  dimension: ec_prm_due_date {
    group_label: "EOR Compliance Team"
    label: "Due Date for Payroll Review"
    type: date
    sql: ${TABLE}.ec_prm_due_date ;;
    description: "EC Project: Due Date for Payroll Review -
                  label: Due Date for Payroll Review -
                  Source: JIRA  - customfield_13974 -
                  Business Owner: tiago@deel.com."
  }

  dimension: ec_legal_due_date {
    group_label: "EOR Compliance Team"
    label: "Due Date for Legal"
    type: date
    sql: ${TABLE}.ec_legal_due_date ;;
    description: "EC Project: Due Date for Legal -
                  label: Due Date for Legal -
                  Source: JIRA  - customfield_13975 -
                  Business Owner: tiago@deel.com."
  }

  dimension: ec_hrx_due_date {
    group_label: "EOR Compliance Team"
    label: "Due Date for HRX"
    type: date
    sql: ${TABLE}.ec_hrx_due_date ;;
    description: "EC Project: Due Date for HRX -
                  label: Due Date for HRX -
                  Source: JIRA  - customfield_13973 -
                  Business Owner: tiago@deel.com."
  }

  dimension: ec_effective_date {
    group_label: "EOR Compliance Team"
    label: "Effective Date"
    type: date
    sql: ${TABLE}.ec_effective_date ;;
    description: "EC Project: Effective Date -
                  label: Effective Date -
                  Source: JIRA  - customfield_13805 -
                  Business Owner: tiago@deel.com."
  }

  dimension: ec_what_is_the_update {
    group_label: "EOR Compliance Team"
    label: "Legal Watch - What is the update? "
    type: string
    sql: ${TABLE}.ec_what_is_the_update ;;
    description: "EC Project: Legal Watch - What is the update? -
                  label: Legal Watch - What is the update? -
                  Source: JIRA  - customfield_13800 -
                  Business Owner: tiago@deel.com."
  }

  dimension: ec_what_should_we_do {
    group_label: "EOR Compliance Team"
    label: "Legal Watch - What should we do about this? "
    type: string
    sql: ${TABLE}.ec_what_should_we_do ;;
    description: "EC Project: Legal Watch - What should we do about this? -
                  label: Legal Watch - What should we do about this? -
                  Source: JIRA  - customfield_13803 -
                  Business Owner: tiago@deel.com."
  }

  dimension: ec_what_is_the_source {
    group_label: "EOR Compliance Team"
    label: "Legal Watch - What is the source? "
    type: string
    sql: ${TABLE}.ec_what_is_the_source ;;
    description: "EC Project: Legal Watch - What is the source? -
                  label: Legal Watch - What is the source? -
                  Source: JIRA  - customfield_13801 -
                  Business Owner: tiago@deel.com."
  }

  dimension: ec_checklist {
    group_label: "EOR Compliance Team"
    label: "Checklist "
    type: string
    sql: ${TABLE}.ec_checklist ;;
    description: "EC Project: Checklist -
                  label: Checklist -
                  Source: JIRA  - customfield_10496-
                  Business Owner: tiago@deel.com."
  }

  dimension: ec_product_line_affected {
    group_label: "EOR Compliance Team"
    label: "Legal Watch - What Product Lines does this affect? "
    type: string
    sql: ${TABLE}.ec_product_line_affected ;;
    description: "EC Project: Legal Watch - What Product Lines does this affect? -
                  label: Legal Watch - What Product Lines does this affect? -
                  Source: JIRA  - customfield_13802 -
                  Business Owner: tiago@deel.com."
  }

  dimension: ec_legal_responsible {
    group_label: "EOR Compliance Team"
    label: "Responsible Legal"
    type: string
    sql: ${TABLE}.ec_legal_responsible ;;
    description: "EC Project: Legal Responsible -
                  label: Legal Responsible -
                  Source: JIRA  - customfield_13318 -
                  Business Owner: tiago@deel.com."
  }

  dimension: ec_hrx_responsible {
    group_label: "EOR Compliance Team"
    label: "Responsible HRX"
    type: string
    sql: ${TABLE}.ec_hrx_responsible ;;
    description: "EC Project: HRX Responsible -
                  label: HRX Responsible -
                  Source: JIRA  - customfield_12524 -
                  Business Owner: tiago@deel.com."
  }

  dimension: ec_prm_responsible {
    group_label: "EOR Compliance Team"
    label: "Responsible PRM"
    type: string
    sql: ${TABLE}.ec_prm_responsible ;;
    description: "EC Project: PRM Responsible -
                  label: PRM Responsible -
                  Source: JIRA  - customfield_11189 -
                  Business Owner: tiago@deel.com."
  }

  dimension: ec_cfm_responsible {
    group_label: "EOR Compliance Team"
    label: "Responsible CFM"
    type: string
    sql: ${TABLE}.ec_cfm_responsible ;;
    description: "EC Project: CFM Responsible -
                  label: CFM Responsible -
                  Source: JIRA  - customfield_11188 -
                  Business Owner: tiago@deel.com."
  }

  dimension: ec_kt_responsible {
    group_label: "EOR Compliance Team"
    label: "Responsible KT"
    type: string
    sql: ${TABLE}.ec_kt_responsible ;;
    description: "EC Project: Knowledge Team Responsible -
                  label: Knowledge Team Responsible -
                  Source: JIRA  - customfield_13984 -
                  Business Owner: tiago@deel.com."
  }

  dimension: goisd_additional_score_1 {
    group_label: "GOISD"
    label: "Additional Score 1"
    type: number
    value_format: "0.00\%"
    sql: ${TABLE}.goisd_additional_score_1 ;;
    description: "GSC Service Desk: Additional Score 1 -
                  label: Additional Score 1 -
                  Source: JIRA  - customfield_14092 -
                  Business Owner: abdur.siddiqui@deel.com."
  }

  dimension: goisd_additional_score_2{
    group_label: "GOISD"
    label: "Additional Score 2"
    type: number
    value_format: "0.00\%"
    sql: ${TABLE}.goisd_additional_score_2 ;;
    description: "GSC Service Desk: Additional Score 2 -
                  label: Additional Score 2 -
                  Source: JIRA  - customfield_14095 -
                  Business Owner: abdur.siddiqui@deel.com."
  }

  dimension: goisd_pto_start_date{
    group_label: "GOISD"
    label: "PTO Start Date"
    type: date
    sql: ${TABLE}.goisd_pto_start_date ;;
    description: "GOISD Service Desk: PTO Start Date -
                  label: GOISD - PTO Start Date -
                  Source: JIRA  - customfield_14025 -
                  Business Owner: marta.zyla@deel.com."
  }

  dimension: goisd_pto_end_date{
    group_label: "GOISD"
    label: "PTO End Date"
    type: date
    sql: ${TABLE}.goisd_pto_end_date ;;
    description: "GOISD Service Desk: PTO End Date -
                  label: GOISD - PTO End Date -
                  Source: JIRA  - customfield_14026 -
                  Business Owner: marta.zyla@deel.com."
  }

  dimension: goisd_pto_days_requested{
    group_label: "GOISD"
    label: "Number of days requested"
    type: number
    sql: ${TABLE}.goisd_pto_days_requested ;;
    description: "GOISD Service Desk: Total number of days requested -
                  label: GOISD - Total number of days requested -
                  Source: JIRA  - customfield_14028 -
                  Business Owner: marta.zyla@deel.com."
  }

  dimension: goisd_pto_category{
    group_label: "GOISD"
    label: "PTO Category"
    type: string
    sql: ${TABLE}.goisd_pto_category ;;
    description: "GOISD Service Desk: PTO Category -
                  label: GOISD - PTO Category -
                  Source: JIRA  - customfield_14027 -
                  Business Owner: marta.zyla@deel.com."
  }


  dimension: employment_country {
    type: string
    sql: ${TABLE}."EMPLOYMENT_COUNTRY" ;;
    description: "Employment Country Customfield"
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

  dimension: was_reopened {
    label: "Was Reopened"
    type: yesno
    sql: ${TABLE}."LABEL_WAS_REOPENED";;
    description: "Yes when ticket labeled as re-opened"
  }

  dimension: is_oshd_related_to_gp_onboarding_hris {
    label: "Is it related to GP Onboarding Integration (HRIS)?"
    type: yesno
    sql: ${TABLE}."IS_OSHD_RELATED_TO_GP_ONBOARDING_HRIS" = 'Yes';;
    description: "Value inserted in OSHD form to flag issues related to GP Onboarding- JIRA customfield_13819"
  }

  dimension: is_oshd_request_related_to_zd_ticket {
    label: "Is this request related to Zendesk ticket?"
    type: yesno
    sql: ${TABLE}."IS_OSHD_REQUEST_RELATED_TO_ZD_TICKET" = 'Yes';;
    description: "Value inserted in OSHD form to flag issues related to a Zendesk Ticket- JIRA customfield_10429"
  }

  dimension: oshd_select_type_of_ticket {
    label: "Select type of ticket:(Bug or Product Request)"
    type: string
    sql: ${TABLE}.oshd_select_type_of_ticket;;
    description: "Service Desk: Select Ticket Type: Bug or Product Request -
                  label: Please select type of ticket -
                  Source: JIRA  -customfield_13923-
                  Business Owner: Eugene Shulitskyi."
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

   dimension: gsc_okr_type {
    type: string
    label: "OKR Type"
    group_label: "GSC"
    sql: ${TABLE}.gsc_okr_type ;;
    description: "GSC Project: OKR Type  -
    Source: JIRA customfield_14013 -
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: gsc_weekly_score {
    type: number
    value_format: "0.00\%"
    label: "Weekly Score"
    group_label: "GSC"
    sql: ${TABLE}.gsc_weekly_score ;;
    description: "GSC Project: Weekly Score  -
    Source: JIRA customfield_14014 -
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: gsc_weekly_score_week {
    type: date_time
    label: "For which Week the score is provided"
    group_label: "GSC"
    sql: ${TABLE}.gsc_weekly_score_week ;;
    description: "GSC Project: For which Week the score is provided  -
    Source: JIRA customfield_14015 -
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: gsc_expense_decision {
    type: string
    label: "Expense Decision"
    group_label: "GSC"
    sql: ${TABLE}.gsc_expense_decision ;;
    description: "GSC Project: Expense Decision  -
    Source: JIRA customfield_14084 -
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: gsc_raised_by {
    type: string
    label: "Raised by"
    group_label: "GSC"
    sql: ${TABLE}.gsc_raised_by ;;
    description: "GSC Project: Raised by -
    Source: JIRA customfield_14078 -
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: gsc_country {
    type: string
    label: "Country"
    group_label: "GSC"
    sql: ${TABLE}.gsc_country ;;
    description: "GSC Project: Country -
    Source: JIRA customfield_12488 -
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: gsc_channel_raised {
    type: string
    label: "Channel in which it was raised"
    group_label: "GSC"
    sql: ${TABLE}.gsc_channel_raised ;;
    description: "GSC Project: Channel in which it was raised -
    Source: JIRA customfield_14079 -
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: gsc_link_to_slack {
    type: string
    label: "Link to slack channel"
    group_label: "GSC"
    sql: ${TABLE}.gsc_link_to_slack ;;
    description: "GSC Project: Link to slack channel -
    Source: JIRA customfield_14083 -
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: gsc_root_cause {
    type: string
    label: "Root cause of the request/escalation"
    group_label: "GSC"
    sql: ${TABLE}.gsc_root_cause ;;
    description: "GSC Project: Root cause of the request/escalation -
    Source: JIRA customfield_14080 -
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: gsc_team_to_action {
    type: string
    label: "Which team to action"
    group_label: "GSC"
    sql: ${TABLE}.gsc_team_to_action ;;
    description: "GSC Project: Which team to action -
    Source: JIRA customfield_14081 -
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: gsc_status_of_the_request {
    type: string
    label: "Status of the request"
    group_label: "GSC"
    sql: ${TABLE}.gsc_status_of_the_request ;;
    description: "GSC Project: Status of the request -
    Source: JIRA customfield_14082 -
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: gsc_request_is_related_to {
    type: string
    label: "What your request is related to"
    group_label: "GSC"
    sql: ${TABLE}.gsc_request_is_related_to ;;
    description: "GSC Project: What your request is related to -
    Source: JIRA customfield_12985 -
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: gsc_volumes_to_be_processed {
    type: string
    label: "Volumes to be processed"
    group_label: "GSC"
    sql: ${TABLE}.gsc_volumes_to_be_processed ;;
    description: "GSC Project: Volumes to be processed -
    Source: JIRA customfield_12986 -
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: gsc_contract_id {
    type: string
    label: "Contract ID"
    group_label: "GSC"
    sql: ${TABLE}.gsc_contract_id ;;
    description: "GSC Project: Contract ID -
    Source: JIRA customfield_11343 -
    Business Owner: abdur.siddiqui@deel.com"
  }

  dimension: gsc_peo_request_type {
    type: string
    label: "Request Type - PEO"
    group_label: "GSC"
    sql: ${TABLE}.gsc_peo_request_type ;;
    description: "GSC Project: What your request is related to? -
    Source: JIRA customfield_14172 -
    Business Owner: natalia.lukianenko@deel.com"
  }

  dimension: gsc_peo_case_chosen {
    type: string
    label: "Case Chosen"
    group_label: "GSC"
    sql: ${TABLE}.gsc_peo_case_chosen ;;
    description: "GSC Project: Case Chosen  -
    Source: JIRA customfield_14173 -
    Business Owner: natalia.lukianenko@deel.com"
  }

  dimension: gsc_peo_preferred_go_live_date {
    type: date_time
    label: "Preferred Start Date"
    group_label: "GSC"
    sql: ${TABLE}.gsc_peo_preferred_go_live_date ;;
    description: "GSC Project: Preferred Go-Live Date  -
    Source: JIRA customfield_14174 -
    Business Owner: natalia.lukianenko@deel.com"
  }

  dimension: gsc_client_name {
    type: string
    label: "Client Name"
    group_label: "GSC"
    sql: ${opsf_client_name};;
    description: "POST & GSC Project: Client Name  -
    Source: JIRA customfield_10577 -
    Business Owner: Jaafar Al Tell"
  }



  dimension: was_this_false_alarm {
    type: string
    sql: ${TABLE}."WAS_THIS_FALSE_ALARM";;
    description: "Was this False Alarm - JIRA Project Customfield"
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
    label: "Release Date"
    group_label: "GTM"
    type: date
    sql: ${TABLE}."CURRENT_RELEASE_DATE";;
    description: "GTM Release Date - JIRA Project Customfield"
  }

    dimension_group: latest_release_date_group{
    type: time
    datatype: datetime
    label: "Latest Release Date"
    group_label: "GTM"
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
    label: "Original Release Date"
    group_label: "GTM"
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

  dimension: release_pm {
    label: "Release PM"
    group_label: "GTM"
    type: string
    sql: ${TABLE}."RELEASE_PM";;
  description: "GTM Release PM"
  }

  dimension: product_ops {
    label: "Product Ops"
    group_label: "GTM"
    type: string
    sql: ${TABLE}."PRODUCT_OPS";;
    description: "GTM Product OPS"
  }

  dimension: release_tier {
    label: "Release Tier"
    group_label: "GTM"
    type: string
    sql: ${TABLE}."RELEASE_TIER";;
    description: "GTM Release Tier"
  }

  dimension: gtm_item {
    label: "Item"
    group_label: "GTM"
    type: string
    sql: ${TABLE}."GTM_ITEM";;
  description: " GTM Item customfield "
  }

  dimension: financial_implications {
    hidden:yes
    type: string
    sql: ${TABLE}."FINANCIAL_IMPLICATIONS";;
  description: "Indicates if Issue has Financial Implications"
  }

  dimension: caused_by_issue_financial_implications {
    label: "Financial Implications"
    group_label: "GTM"
    type: string
    sql: ${TABLE}."CAUSED_BY_ISSUE_FINANCIAL_IMPLICATIONS";;
    description: "GTM Financial Implications"
  }

  dimension: gtm_product_vertical {
    label: "Product Vertical"
    group_label: "GTM"
    type: string
    sql: ${TABLE}."GTM_PRODUCT_VERTICAL";;
    description: "GTM Product Vertical"
  }

  dimension: release_product_area {
    label: "Product Team"
    group_label: "GTM"
    type: string
    sql: ${TABLE}."GTM_PRODUCT_TEAM" ;;
    description: "The GTM Product team"
  }

  dimension: gtm_product_sla_compliance {
    label: "Product SLA Compliance"
    group_label: "GTM"
    type: string
    sql: ${TABLE}."GTM_PRODUCT_SLA_COMPLIANCE";;
    description: "This field is one out of three responsible to define the Successful GTM compliance epic. It relates to when product provids documentation, confirms and involves stakeholders on time as per process's mandatory notice periods."
  }

  dimension: gtm_product_governance_compliance {
    label: "Product Governance Compliance"
    group_label: "GTM"
    type: string
    sql: ${TABLE}."GTM_PRODUCT_GOVERNANCE_COMPLIANCE";;
    description: "This field is one out of three responsible to define the Successful GTM compliance epic. The logic for it is when product closed all product tickets before gtm epic went live and gtm epic transited into Live status without delay"
  }

  dimension: gtm_product_governance_epic_delays {
    label: "Product Governance Epic Delays"
    group_label: "GTM"
    type: string
    sql: ${TABLE}."GTM_PRODUCT_GOVERNANCE_EPIC_DELAYS";;
    description: "This dimension is one of the 2 which define the GTM_PRODUCT_GOVERNANCE_COMPLIANCE (check this one for more info)"
  }

  dimension: gtm_product_governance_closed_tickets {
    label: "Product Governance Closed Tickets"
    group_label: "GTM"
    type: string
    sql: ${TABLE}."GTM_PRODUCT_GOVERNANCE_CLOSED_TICKETS";;
    description: "This dimension is one of the 2 which define the GTM_PRODUCT_GOVERNANCE_COMPLIANCE (check this one for more info)"
  }

  dimension: gtm_release_type {
    label: "Release Type"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_release_type;;
    description: "GTM Project: Release Type  -
                  label: Release Type
                  Source: JIRA customfield_13863 -
                  Business Owner: Ivan Ivanko."
  }

  dimension: gtm_rollout_plan {
    label: "Rollout Plan"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_rollout_plan;;
    description: "GTM Project: Rollout Plan -
                  label: Rollout Plan
                  Source: JIRA customfield_13864 -
                  Business Owner: Ivan Ivanko."
  }

  dimension: gtm_product_director {
    label: "Product Director"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_product_director;;
    description: "GTM Project: Product Director -
                  label: Product Director
                  Source: JIRA customfield_13930 -
                  Business Owner: Ivan Ivanko."
  }

  dimension: gtm_product_ops_manager {
    label: "Product Ops Manager"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_product_ops_manager;;
    description: "GTM Project: Product Ops Manager -
                  label: Product Ops Manager
                  Source: JIRA customfield_13929 -
                  Business Owner: Ivan Ivanko."
  }

  dimension: gtm_success_metric {
    label: "Success Metric"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_success_metric;;
    description: "GTM Project: Success Metric -
                  label: Success Metric
                  Source: JIRA customfield_13840 -
                  Business Owner: Ivan Ivanko."
  }

  dimension: gtm_looker_metric {
    label: "Looker Metric"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_looker_metric;;
    description: "GTM Project: Looker Metric -
                  label: Looker Metric
                  Source: JIRA customfield_13844 -
                  Business Owner: Ivan Ivanko."
  }

  dimension: gtm_success_status {
    label: "Success Status "
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_success_status;;
    description: "GTM Project: Success Status -
                  label: Success Status
                  Source: JIRA customfield_13842 -
                  Business Owner: Ivan Ivanko."
  }

  dimension: flag_if_any_of_the_following_apply_to_your_release {
    label: "Flag if any of the following apply to your release "
    group_label: "GTM"
    type: string
    sql: ${TABLE}.flag_if_any_of_the_following_apply_to_your_release;;
    description: "GTM Project: GTM Project Flag if any of the following apply to your release details  -
                  label: Flag if any of the following apply to your release
                  Source: JIRA customfield_13878 -
                  Business Owner: Ivan Ivanko."
  }

  dimension: gtm_who_is_impacted {
    label: "Who is Impacted?   "
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_who_is_impacted;;
    description: "GTM Project: Who is Impacted? -
                  label: Who is Impacted?
                  Source: JIRA customfield_13868 -
                  Business Owner: Ivan Ivanko."
  }

  dimension: gtm_who_is_impacted_additional_details {
    label: "Who is Impacted Additional Details?   "
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_who_is_impacted_additional_details;;
    description: "GTM Project: Who is Impacted Additional Details -
                  label: Who is Impacted Additional Details
                  Source: JIRA customfield_13962 -
                  Business Owner: Ivan Ivanko."
  }

  dimension: gtm_who_is_not_impacted {
    label: "Who is not Impacted?   "
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_who_is_not_impacted;;
    description: "GTM Project: Who is not Impacted? -
                  label: Who is not Impacted?
                  Source: JIRA customfield_13869 -
                  Business Owner: Ivan Ivanko."
  }

  dimension: gtm_rollout_plan_details {
    label: "Rollout Plan Details"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_rollout_plan_details;;
    description: "GTM Project: Rollout Plan Details -
                  label: Rollout Plan Details
                  Source: JIRA customfield_13867 -
                  Business Owner: Ivan Ivanko."
  }

  dimension: gtm_confirm_if_any_implications_associated {
    label: "Confirm if any Finance/Legal/GDPR implications associated with this release?"
    group_label: "GTM"
    type: string
    sql: ${TABLE}.gtm_confirm_if_any_implications_associated;;
    description: "GTM Project: Confirm Implications Associated -
                  label: Confirm if any Finance/Legal/GDPR implications associated with this release
                  Source: JIRA customfield_13870 -
                  Business Owner: Ivan Ivanko."
  }

  dimension: gtm_stakeholder_governance_closed_tickets {
    label: "Stakeholder Governance Closed Tickets"
    group_label: "GTM"
    type: string
    sql: ${TABLE}."GTM_STAKEHOLDER_GOVERNANCE_CLOSED_TICKETS";;
    description: "This field is one out of three responsible to define the Successful GTM compliance epic. The logic for it is to track if stakeholder tickets were closed before the gtm epic went live."
  }

  dimension: gtm_successful_compliance {
    label: "Successful Compliance"
    group_label: "GTM"
    type: string
    sql: ${TABLE}."GTM_SUCCESSFUL_COMPLIANCE";;
    description: "This field defines if the GTM epic was compliant or not. It is defined based on the following fields : gtm_product_governance_compliance, gtm_product_governance_epic_delays and gtm_stakeholder_governance_closed_tickets"
  }

  dimension: gtm_stakeholder_ticket_type {
    label: "Stakeholder Ticket Type"
    group_label: "GTM"
    type: string
    sql: ${TABLE}."GTM_STAKEHOLDER_TICKET_TYPE";;
    description: "This filed is used to identify the type of stakeholder this ticket relates to. Currently used only for the GTM JIRA project."
  }

  dimension: gtm_stakeholder_governance_team_level_compliance {
    label: "Stakeholder Governance - Team Level Compliance"
    group_label: "GTM"
    type: string
    sql: ${TABLE}."GTM_STAKEHOLDER_GOVERNANCE_TEAM_LEVEL_COMPLIANCE";;
    description: "This field is used only in the GTM JIRA project and with it we can identify on ticket level, if the responsible stakeholder met the compliance criteria or not."
  }

  dimension: caused_by_issue_ids {
    group_label: "GTM"
    type: string
    sql: ${TABLE}."CAUSED_BY_ISSUE_IDS";;
    description: "GTM Caused by Issue IDs"
  }

  dimension: caused_by_issue_keys {
    group_label: "GTM"
    type: string
    sql: ${TABLE}."CAUSED_BY_ISSUE_KEYS";;
    description: "GTM Caused by Issue Keys"
  }

  dimension: caused_by_issue_statuses {
    group_label: "GTM"
    type: string
    sql: ${TABLE}."CAUSED_BY_ISSUE_STATUSES";;
    description: "GTM Cause by Issue Statuses"
  }

  dimension: ea_redlines {
    type: string
    sql: ${TABLE}."EA_REDLINES";;
  description: " EA Redlines"
  }

  dimension: customer_tier {
    type: string
    sql: ${TABLE}."CUSTOMER_TIER";;
  description: "Customer Tier"
  }

  dimension: redlining_type {
    type: string
    sql: ${TABLE}."REDLINING_TYPE";;
    description: " Redlining Type"
  }

  dimension: ea_redlining_organization_id {
    type: string
    sql: ${TABLE}."EA_REDLINING_ORGANIZATION_ID";;
    description: " Redlining Organization ID"
  }

  dimension: ea_redlining_contract_oid {
    type: string
    sql: ${TABLE}."EA_REDLINING_CONTRACT_OID";;
    description: " Redlining Contract OID"
  }

  dimension: admin_contract_link {
    type: string
    sql: ${TABLE}."ADMIN_CONTRACT_LINK";;
  description: " Admin Contract Link"
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}."CONTRACT_OID";;
  description: "Contract OID"
  }

  dimension: issue_domain {
    type: string
    sql: ${TABLE}."ISSUE_DOMAIN";;
    description: " Issue Domain - Inherited from Zendesk escalated Ticket or Manual Input"
  }

  dimension: is_l3_escalated {
    type: yesno
    sql: ${TABLE}."IS_L3_ESCALATED";;
  description: " Yes if is L3 escalated inside JIRA"
  }

  dimension: all_countries {
    type: string
    sql: ${TABLE}."ALL_COUNTRIES";;
  description: "All Countries Field"
  }

  dimension: is_customer_request {
    type: yesno
    sql: ${TABLE}."IS_CUSTOMER_REQUEST";;
    description: "Yes if is a Customer Request"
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
    description: "All Countries Field"
  }

  dimension_group: target_end {
    type: time
    timeframes: [
      raw,
      date
    ]
    sql: ${TABLE}.sla_target_end ;;
    description: "SLA Target End Customfield"
  }

  dimension: on_hold_on_other_team {
    type: string
    sql: ${TABLE}.onhold_on_other_team ;;
    description: "Team where the issue was escalated to (customfield_11025)"
  }

  dimension: was_ever_onhold_on_3rd_party  {
    type: yesno
    sql:  ${TABLE}.was_ever_onhold_on_3rd_party;;
  description: "Yes if issue was ever on-hold on 3rd party (Escalated to NIUM) = (when customfield_11025 = 3rd Party)"
  }

  dimension: was_ever_on_3rd_party_enquiry_status  {
    type: yesno
    sql:  ${TABLE}.was_ever_on_3rd_party_enquiry_status;;
    description: "Yes if issue was ever on 'Enquiry' Status (Escalated to PSP)."
  }

  dimension: form_name {
    type: string
    sql: ${TABLE}.form_name ;;
  description: "'Form Type' or 'Request Type' filled in when creating the Request."
  }

  dimension: size {
    type: string
    sql: ${TABLE}.ticket_size ;;
  description: "Ticket size (customfield_10390)"
  }

  dimension: manual_redlines_ea_change_required {
    type: string
    sql: ${TABLE}.manual_redlines_ea_change_required ;;
  description: "Manual Redlines EA Change Required (customfield_12411)"
  }

  dimension: off_platform_redlining_level {
    type: string
    sql: ${TABLE}.off_platform_redlining_level ;;
  description: "Hardcoded Field to indicate Redliling level (1 - Manual redline request, 2 - EA change required, 3 - Escalated to HRX)"
  }

  dimension: l2_and_l3_main_or_sub_category {
    type: string
    sql: ${TABLE}.l2_and_l3_main_or_sub_category ;;
  description: "Earliest Active SubCategory field inserted within ('customfield_10777', 'customfield_12443', 'customfield_10627', 'customfield_11213', 'customfield_12413', 'customfield_10779', 'customfield_10883', 'customfield_10980', 'customfield_10460', 'customfield_10461', 'customfield_10463', 'customfield_10675', 'customfield_10441', 'customfield_10788', 'customfield_10787', 'customfield_10438', 'customfield_10444', 'customfield_10442', 'customfield_10453', 'customfield_10454', 'customfield_10615', 'customfield_12456', 'customfield_10937', 'customfield_10611')"
  }

  dimension: team {
    type: string
    sql: ${TABLE}.sop_team ;;
  description: "Team Field (customfield_12657)"
  }

  dimension: escalate_to {
    type: string
    sql: ${TABLE}.sop_escalate_to ;;
    description: "Escalate to Field (customfield_12656)"
  }

  dimension: cxaa_request_type {
    type: string
    label: "Automations Request Type"
    group_label: "Automations Team"
    sql: ${TABLE}.cxaa_request_type ;;
    description: "CXAA Project Request Type (customfield_12692)"
  }

  dimension: cxaa_root_cause {
    type: string
    label: "Automations Root Cause"
    group_label: "Automations Team"
    sql: ${TABLE}.cxaa_root_cause ;;
    description: "CXAA Project Root Cause (customfield_12704)"
  }

  dimension: cxaa_root_cause_comment {
    type: string
    label: "Automations Root Cause Comment"
    group_label: "Automations Team"
    sql: ${TABLE}.cxaa_root_cause_comment ;;
    description: "CXAA Project Root Cause Comment (customfield_12705)"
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

  dimension: gm_request_type {
    type: string
    label: "GM Request Type"
    group_label: "Global Mobility"
    sql: ${TABLE}."GM_REQUEST_TYPE" ;;
    description: "Main-category for Mobility Tickets"
  }

  dimension: gm_request_subtype {
    type: string
    label: "GM Request Sub-Type"
    group_label: "Global Mobility"
    sql: ${TABLE}."GM_REQUEST_SUBTYPE" ;;
    description: "Sub-category for Mobility Tickets"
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

################################
#  RISK REPORTING DIMENSIONS  #
################################

  dimension: rr_department {
    type: string
    label: "Department (RR)"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_department ;;
    description: "Risk Reporting Project Department (customfield_10125)"
  }

  dimension: rr_what_kind_of_op_risk {
    type: string
    label: "What kind of operational risk has occurred?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_what_kind_of_op_risk ;;
    description: "Risk Reporting Project Kind of Risk (customfield_10288)"
  }

  dimension: rr_data_breach_has_occured {
    type: string
    label: "Is data breach has occurred?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_data_breach_has_occured ;;
    description: "Risk Reporting Project Data Breach (customfield_10294)"
  }

  dimension: rr_kind_of_third_party_risk {
    type: string
    label: "What kind of third party risk has occurred?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_kind_of_third_party_risk ;;
    description: "Risk Reporting Project Kind of 3rd Party Risk (customfield_10289)"
  }

  dimension: rr_kind_of_tech_risk {
    type: string
    label: "What kind of technology risk has occurred?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_kind_of_tech_risk ;;
    description: "Risk Reporting Project Kind of tech Risk (customfield_10290)"
  }

  dimension: rr_kind_of_data_risk {
    type: string
    label: "What kind of data risk has occurred?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_kind_of_data_risk ;;
    description: "Risk Reporting Project Kind of Data Risk (customfield_10291)"
  }

  dimension: rr_kind_of_regulotaroy_risk {
    type: string
    label: "What kind of regulatory risk has occurred?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_kind_of_regulotaroy_risk ;;
    description: "Risk Reporting Project Kind of Regulatory Risk (customfield_10293)"
  }

  dimension: rr_kind_of_data_breach {
    type: string
    label: "What kind of data breach has occurred?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_kind_of_data_breach ;;
    description: "Risk Reporting Project Kind of Data Breach (customfield_10295)"
  }

  dimension: rr_description_of_impact {
    type: string
    label: "Description of Impact"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_description_of_impact ;;
    description: "Risk Reporting Project Impact Description (customfield_10298)"
  }

  dimension: rr_usd_amount_financial_impact {
    type: string
    label: "Do you know the approximate amount in USD for this financial impact?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_usd_amount_financial_impact ;;
    description: "Risk Reporting Project USD Financial Impact (customfield_10299)"
  }

  dimension: rr_number_of_users_affected {
    type: string
    label: "Do you know the approximate number of users affected by this incident?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_number_of_users_affected ;;
    description: "Risk Reporting Project Number of Users Affected (customfield_10301)"
  }

  dimension: rr_impact_type {
    type: string
    label: "Select the impact type/s that caused by this incident"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_impact_type ;;
    description: "Risk Reporting Project Impact Type (customfield_10297)"
  }

  dimension: rr_risk_severity {
    type: string
    label: "Risk Severity"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_risk_severity ;;
    description: "Risk Reporting Project Risk Severity (customfield_10283)"
  }

  dimension: rr_risk_probability {
    type: string
    label: "Risk Probability"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_risk_probability ;;
    description: "Risk Reporting Project Risk Probability (customfield_11356)"
  }

  dimension: rr_actions_taken_to_remedy {
    type: string
    label: "Have actions been taken to remedy the risk?"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_actions_taken_to_remedy ;;
    description: "Risk Reporting Project Action taken to Remedy (customfield_10303)"
  }

  dimension: rr_describe_actions_taken {
    type: string
    label: "Please describe what actions have been taken"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_describe_actions_taken ;;
    description: "Risk Reporting Project Describe Action taken (customfield_10304)"
  }

  dimension: rr_describe_planned_actions {
    type: string
    label: "Please describe any planned actions to be taken"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_describe_planned_actions ;;
    description: "Risk Reporting Project Described Planned Action (customfield_10305)"
  }

  dimension: rr_risk_manager_name {
    type: string
    label: "Risk Manager Name"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_risk_manager_name ;;
    description: "Risk Reporting Project Risk Manager (customfield_12479)"

  }

  dimension: rr_risk_owner_name {
    type: string
    label: "Risk Owner Name"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_risk_owner_name ;;
    description: "Risk Reporting Project Risk Owner (customfield_12478)"
  }

  dimension: rr_mass_terminations {
    type: string
    label: "Risk - mass termination"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_mass_terminations ;;
    description: "Risk Reporting Project Mass Terminations (customfield_12436)"
  }

  dimension: rr_risk_type {
    type: string
    label: "Risk Type"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_risk_type ;;
    description: "Risk Reporting Project Risk Type (customfield_10282)"

  }

  dimension: rr_product_area {
    type: string
    label: "Risk Product Area"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_product_area ;;
    description: "Risk Reporting Project Risk Product Area (customfield_10204)"
  }

  dimension: rr_team {
    type: string
    label: "Risk Team"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_team ;;
    description: "Risk Reporting Project Risk Team (customfield_12655)"
  }

  dimension: rr_slack_channel {
    type: string
    label: "Risk Slack Channel"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_slack_channel ;;
    description: "Risk Reporting Project Risk Slack Channel (customfield_11088)"
  }

  dimension: rr_due_date {
    type: string
    label: "Risk Due Date"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_due_date ;;
    description: "RR Project: Risk Due Date  -
                  Source: JIRA customfield_10767 -
                  Business Owner: Jaafar Al Tell"
  }

  dimension: rr_number_of_due_date_extensions {
    type: string
    label: "Number of Due Date Extensions"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_number_of_due_date_extensions ;;
    description: "RR Project: Number of Due Date Extensions  -
                  Source: JIRA customfield_13678 -
                  Business Owner: Jaafar Al Tell"
  }

  dimension: rr_score_accuracy {
    type: string
    label: "Risk Score Accuracy"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_score_accuracy ;;
    description: "RR Project: Risk Score Accuracy  -
                  Source: JIRA customfield_13921 -
                  Business Owner: Jaafar Al Tell"
  }

  dimension: rr_quality_of_context {
    type: string
    label: "Quality of Context Provided on Risk"
    group_label: "Risk Reporting"
    sql: ${TABLE}.rr_quality_of_context ;;
    description: "RR Project: Quality of Context Provided on Risk  -
                  Source: JIRA customfield_13922 -
                  Business Owner: Jaafar Al Tell"
  }

################################
#  PRODUCT FEEDBACK DIMENSIONS  #
################################

  dimension: pf_client {
    type: string
    label: "Client"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_client ;;
    description: "PF Project: Client  -
                  Source: JIRA customfield_12721 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: pf_client_admin_link {
    type: string
    label: "Client Admin Link"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_client_admin_link ;;
    description: "PF Project: Client Admin Link  -
                  Source: JIRA customfield_12862 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: pf_client_tier {
    type: string
    label: "Client Tier"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_client_tier ;;
    description: "PF Project: Client Tier  -
                  Source: JIRA customfield_12722 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: pf_client_arr {
    type: string
    label: "Client ARR"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_client_arr ;;
    description: "POST Project: Client ARR  -
                  Source: JIRA customfield_12864 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: pf_churn_risk_score {
    type: string
    label: "Churn Risk Score"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_churn_risk_score ;;
    description: "PF Project: Churn Risk Score  -
                  Source: JIRA customfield_12730 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: pf_churn_risk_justification {
    type: string
    label: "Churn Risk Justification"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_churn_risk_justification ;;
    description: "PF Project: Churn Risk Justification  -
                  Source: JIRA customfield_12731 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: pf_description {
    type: string
    label: "Description"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_description ;;
    description: "PF Project: Description  -
                  Source: JIRA description -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: pf_desired_solution {
    type: string
    label: "Desired Solution"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_desired_solution ;;
    description: "PF Project: Desired Solution  -
                  Source: JIRA customfield_12726 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: pf_csm_priority_score {
    type: string
    label: "CSM Priority Score"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_csm_priority_score ;;
    description: "PF Project: Priority Score  -
                  Source: JIRA customfield_12725 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: pf_csm_priority_justification {
    type: string
    label: "CSM Priority Justification"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_csm_priority_justification ;;
    description: "PF Project: CSM Priority Justification  -
                  Source: JIRA customfield_12727 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: pf_product_vertical {
    type: string
    label: "Product Vertical"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_product_vertical ;;
    description: "PF Project: Product Vertical  -
                  Source: JIRA customfield_12732 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: pf_business_unit {
    type: string
    label: "Business Unit"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_business_unit ;;
    description: "PF Project: Business Unit  -
                  Source: JIRA customfield_12733 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: pf_feature_location {
    type: string
    label: "Feature location/page/link"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_feature_location ;;
    description: "PF Project: Feature Location  -
                  Source: JIRA customfield_12734 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: pf_possible_disadvantages {
    type: string
    label: "Possible Disadvantages"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_possible_disadvantages ;;
    description: "PF Project: Possible Disadvantages  -
                  Source: JIRA customfield_12735 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: pf_jira_zd_link {
    type: string
    label: "JIRA/ZD/Slack/Loom link"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_jira_zd_link ;;
    description: "PF Project: Jira or Zendesk Link  -
                  Source: JIRA customfield_12737 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: pf_growth_opp {
    type: string
    label: "Growth opportunity"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_growth_opp ;;
    description: "PF Project: Growth Opportunity  -
                  Source: JIRA customfield_12738 -
                  Business Owner: Jaafar Al Tell"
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
    description: "PF Project: Due Date  -
                  Source: JIRA duedate -
                  Business Owner: Jaafar Al Tell"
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
    description: "PF Project: Timestamp  -
                  Source: JIRA customfield_12894 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: pf_product_category {
    type: string
    label: "Product Category"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_product_category ;;
    description: "PF Project: Product Category  -
                  Source: JIRA customfield_12729 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: pf_reporter_team {
    type: string
    label: "Reporter Team"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_reporter_team ;;
    description: "PF Project: Reporter Team  -
                  Source: JIRA customfield_12915 -
                  Business Owner: Jaafar Al Tell"
  }

  dimension: pf_product_team {
    type: string
    label: "Product Team"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_product_team ;;
    description: "PF Project: Product Team  -
                  Source: JIRA customfield_12773 -
                  Business Owner: Jaafar Al Tell"
  }

  dimension: pf_closed_lost_deal_link {
    type: string
    label: "Closed lost deal link (PF)"
    group_label: "Product Feedback"
    sql: ${TABLE}.pf_closed_lost_deal_link ;;
    description: "PF Project: Closed lost deal link (PF)  -
                  Source: JIRA customfield_14058 -
                  Business Owner: Jaafar Al Tell"
  }

################################
#  OPS FEEDBACK DIMENSIONS  #
################################

  dimension: opsf_business_unit {
    type: string
    label: "Business Unit/Functional Team"
    group_label: "OPS Feedback"
    sql: ${TABLE}.opsf_business_unit ;;
    description: "POST Project: Business Unit  -
                  Source: JIRA customfield_12814 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: opsf_churn_risk_score {
    type: string
    label: "Churn Risk Score"
    group_label: "OPS Feedback"
    sql: ${TABLE}.opsf_churn_risk_score ;;
    description: "POST Project: Churn Risk Score  -
                  Source: JIRA customfield_12817 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: opsf_type_of_issue {
    type: string
    label: "Type of Issue"
    group_label: "OPS Feedback"
    sql: ${TABLE}.opsf_type_of_issue ;;
    description: "POST Project: Type of Issue  -
                  Source: JIRA customfield_12890 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: opsf_issue_manager {
    type: string
    label: "Issue Manager"
    group_label: "OPS Feedback"
    sql: ${TABLE}.opsf_issue_manager ;;
    description: "POST Project: Issue Manager  -
                  Source: JIRA customfield_12918 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: opsf_issue_owner {
    type: string
    label: "Issue Owner"
    group_label: "OPS Feedback"
    sql: ${TABLE}.opsf_issue_owner ;;
    description: "POST Project: Issue Owner  -
                  Source: JIRA customfield_12917 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: opsf_program {
    type: string
    label: "Program"
    group_label: "OPS Feedback"
    sql: ${TABLE}.opsf_program ;;
    description: "POST Project: Program  -
                  Source: JIRA customfield_12921 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: opsf_simplesat_id {
    type: string
    label: "Simplesat ID"
    group_label: "OPS Feedback"
    sql: ${TABLE}.opsf_simplesat_id ;;
    description: "POST Project: Simplesat ID  -
                  Source: JIRA customfield_12944 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: opsf_nps_issue_type {
    type: string
    label: "NPS Issue Type"
    group_label: "OPS Feedback"
    sql: ${TABLE}.opsf_nps_issue_type ;;
    description: "POST Project: NPS Issue Type  -
                  Source: JIRA customfield_12942 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: opsf_nps_score {
    type: string
    label: "NPS Score"
    group_label: "OPS Feedback"
    sql: ${TABLE}.opsf_nps_score ;;
    description: "POST Project: NPS Score  -
                  Source: JIRA customfield_12943 -
                  Business Owner: Jaafar Al Tell"

    }

  dimension: opsf_nps_status {
    type: string
    label: "NPS Status"
    group_label: "OPS Feedback"
    sql: ${TABLE}.opsf_nps_status ;;
    description: "POST Project: NPS Status  -
                  Source: JIRA customfield_12948 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: opsf_nps_user_comment {
    type: string
    label: "NPS User Comment"
    group_label: "OPS Feedback"
    sql: ${TABLE}.opsf_nps_user_comment ;;
    description: "POST Project: NPS User Comment  -
                  Source: JIRA customfield_12945 -
                  Business Owner: Jaafar Al Tell"
    }

  dimension: opsf_client_name {
    type: string
    label: "Client Name"
    group_label: "OPS Feedback"
    sql: ${TABLE}.opsf_client_name ;;
    description: "POST Project: Client Name  -
                  Source: JIRA customfield_10577 -
                  Business Owner: Jaafar Al Tell"
  }

  dimension: opsf_client_segment {
    type: string
    label: "Client Segment"
    group_label: "OPS Feedback"
    sql: ${TABLE}.opsf_client_segment ;;
    description: "POST Project: Client Segment  -
                  Source: JIRA customfield_13699 -
                  Business Owner: Jaafar Al Tell"
  }

  dimension: opsf_issue_category {
    type: string
    label: "Issue Category"
    group_label: "OPS Feedback"
    sql: ${TABLE}.opsf_issue_category ;;
    description: "POST Project: Issue Category  -
                  Source: JIRA customfield_13167 -
                  Business Owner: Jaafar Al Tell"
  }

  dimension: opsf_arr {
    type: number
    label: "ARR"
    group_label: "OPS Feedback"
    sql: ${TABLE}.opsf_arr ;;
    description: "POST Project: ARR  -
                  Source: JIRA customfield_12196 -
                  Business Owner: Jaafar Al Tell"
  }

  dimension: opsf_org_id {
    type: number
    label: "Org ID"
    group_label: "OPS Feedback"
    sql: ${TABLE}.opsf_org_id ;;
    description: "POST Project: Org ID  -
                  Source: JIRA customfield_12837 -
                  Business Owner: Jaafar Al Tell"
  }

  dimension: opsf_admin_org_link {
    type: number
    label: "Admin Organization Link"
    group_label: "OPS Feedback"
    sql: ${TABLE}.opsf_admin_org_link ;;
    description: "POST Project: Admin Organization Link  -
                  Source: JIRA customfield_12869 -
                  Business Owner: Jaafar Al Tell"
  }

  dimension: opsf_account_owner_manager {
    type: string
    label: "Account Owner/Manager"
    group_label: "OPS Feedback"
    sql: ${TABLE}.opsf_account_owner_manager ;;
    description: "POST Project: Account Owner/Manager  -
                  Source: JIRA customfield_13706 -
                  Business Owner: Jaafar Al Tell"
  }

  dimension: opsf_vitally_note_link {
    type: string
    label: "Vitally Note Link"
    group_label: "OPS Feedback"
    sql: ${TABLE}.opsf_vitally_note_link ;;
    description: "POST Project: Vitally Note Link  -
                  Source: JIRA customfield_13708 -
                  Business Owner: Jaafar Al Tell"
  }

  dimension: opsf_escalation_outcome {
    type: string
    label: "Escalation Outcome"
    group_label: "OPS Feedback"
    sql: ${TABLE}.opsf_escalation_outcome ;;
    description: "POST Project: Escalation Outcome  -
                  Source: JIRA customfield_13753 -
                  Business Owner: Jaafar Al Tell"
  }

  dimension: opsf_employee_full_name {
    type: string
    label: "Employee Full Name"
    group_label: "OPS Feedback"
    sql: ${TABLE}.opsf_employee_full_name ;;
    description: "POST Project: Employee Full Name  -
                  Source: JIRA customfield_10513 -
                  Business Owner: Jaafar Al Tell"
  }

  dimension: opsf_driver {
    type: string
    label: "Driver"
    group_label: "OPS Feedback"
    sql: ${TABLE}.opsf_driver ;;
    description: "POST Project: Driver  -
    Source: JIRA customfield_14167 -
    Business Owner: Jaafar Al Tell"
  }

#####################################
#  Payroll Service Desk DIMENSIONS  #
#####################################
  dimension: psd_payroll_root_cause {
    type: string
    label: "Payroll Root Cause"
    group_label: "Payroll Service Desk"
    sql: ${TABLE}.psd_payroll_root_cause ;;
    description: "PSD Project: Payroll Root Cause  -
                  Source: JIRA customfield_11210 -
                  Business Owner: Roman Kowalski"
    }

  dimension: psd_initial_ticket_quality {
    type: string
    label: "Initial Ticket Quality"
    group_label: "Payroll Service Desk"
    sql: ${TABLE}.psd_initial_ticket_quality ;;
    description: "PSD Project: Initial Ticket Quality  -
                  Source: JIRA customfield_10940 -
                  Business Owner: Roman Kowalski"
  }

  dimension: psd_quality_label_reason {
    type: string
    label: "Quality label reason"
    group_label: "Payroll Service Desk"
    sql: ${TABLE}.psd_quality_label_reason ;;
    description: "PSD Project: Quality Label Reason  -
                  Source: JIRA customfield_12981 -
                  Business Owner: Roman Kowalski"
  }


}
