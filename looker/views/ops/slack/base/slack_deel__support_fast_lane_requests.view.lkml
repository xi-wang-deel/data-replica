view: slack_deel__support_fast_lane_requests {
  sql_table_name:
    -- if dev -- dev_analytics.zendesk.gsheet_deel__help_support_fast_lane
    -- if prod -- analytics.zendesk.gsheet_deel__help_support_fast_lane
    ;;

    dimension: id {
      label: "ID"
      group_label: "1 - Requests Details"
      hidden:  yes
      primary_key: yes
      type: number
      sql: ${TABLE}.id_row  ;;
      description: "PK"
    }


    dimension_group: request_created_at{
      label: "Created"
      group_label: "2 - Created At Timeframes"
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
      sql: ${TABLE}.created_time ;;
    }

    dimension_group: request_approved_at{
      label: "Approved"
      group_label: "2 - Approved At Timeframes"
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
      sql: ${TABLE}.approval_time ;;
    }

    dimension: requester {
      group_label: "1 - Requests Details"
      type: string
      sql: ${TABLE}.requester  ;;
      description: "Requester in slack channel"
    }

    dimension: requester_department {
      group_label: "1 - Requests Details"
      type: string
      sql: ${TABLE}.requester_department  ;;
      description: "Requester department in slack channel"
    }

    dimension: reason_for_fast_lane {
      group_label: "1 - Requests Details"
      type: string
      #hidden:yes
      sql: ${TABLE}.reason_for_fast_lane  ;;
      description: "Reason to request a fast lane"
    }

    dimension: jira_issue_key {
      group_label: "1 - Requests Details"
      type: string
      sql: ${TABLE}.jira_issue_link  ;;
      description: "Project Key & Ticket ID number in Jira"
    }

    dimension: jira_issue_link {
      group_label: "1 - Requests Details"
      type: string
      sql: ${TABLE}.jira_issue_link  ;;
      html: <a href="http://letsdeel.atlassian.net/browse/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.atlassian.com" height=16 width=16> {{ value }}</a> ;;
      label: "View in Jira"
    }

    dimension: jira_link {
      group_label: "1 - Requests Details"
      type: string
      sql: ${TABLE}.jira_link  ;;
      description: "Jira link inserted in slack message"
    }

    dimension: zd_ticket_id {
      group_label: "1 - Requests Details"
      type: number
      #hidden: yes
      sql: ${TABLE}.zendesk_ticket_link  ;;
      description: "Ticket ID  in Slack Message"
    }

    dimension: zd_ticket_link {
      group_label: "1 - Requests Details"
      type: number
      sql: ${zd_ticket_id} ;;
      html: <a href="https://letsdeel.zendesk.com/agent/tickets/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.zendesk.com" height=16 width=16> {{ value }}</a> ;;
    }

    dimension: zendesk_link {
      group_label: "1 - Requests Details"
      type: string
      sql: ${TABLE}.zendesk_link  ;;
      description: "ZD link inserted in slack message"
    }

    dimension: jira_assignee {
      group_label: "1 - Requests Details"
      type: string
      sql: ${TABLE}.jira_assignee  ;;
      description: "JIRA Assignee in Message"
    }

    dimension: customer_email {
      group_label: "1 - Requests Details"
      type: string
      sql: ${TABLE}.customer_email  ;;
      description: "Customer email in Message"
    }

    dimension: issue_description {
      group_label: "1 - Requests Details"
      type: string
      sql: ${TABLE}.issue_description  ;;
      description: "Issue Description in Message"
    }

    dimension: approver {
      group_label: "1 - Requests Details"
      type: string
      sql: ${TABLE}.approver  ;;
      description: "Approver"
    }

    dimension: admin_contract_link {
      group_label: "1 - Requests Details"
      type: string
      sql: ${TABLE}.admin_contract_link  ;;
      html: <a href="{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.deel.com" height=16 width=16> {{ value }}</a> ;;
      label: "View Contract in Admin"
    }

    dimension: zd_ticket_assignee {
      group_label: "1 - Requests Details"
      type: string
      sql: ${TABLE}.zd_ticket_assignee  ;;
      description: "ZD Ticket Assigned Agent"
    }

    dimension: zd_status {
      group_label: "1 - Requests Details"
      type: string
      sql: ${TABLE}.zd_status  ;;
      description: "ZD Ticket Status"
    }

    dimension: zd_root_cause {
      group_label: "1 - Requests Details"
      type: string
      sql: ${TABLE}.zd_root_cause ;;
      description: "ZD ticket Root Cause"
    }

    dimension: zd_domain {
      group_label: "1 - Requests Details"
      type: string
      sql: ${TABLE}.zd_domain ;;
      description: "ZD ticket Domain"
    }

    dimension: zd_domain_product_team_mapping {
      group_label: "1 - Requests Details"
      type: string
      sql: ${TABLE}.zd_domain_product_team_mapping ;;
      description: "ZD ticket Product Team Mapped to the domain"
    }

    dimension: zd_country {
      group_label: "1 - Requests Details"
      type: string
      sql: ${TABLE}.zd_country  ;;
      description: "ZD Ticket Country"
    }

    dimension: zd_customer_tier {
      group_label: "1 - Requests Details"
      type: string
      sql: ${TABLE}.zd_customer_tier  ;;
      description: "ZD Ticket Customer Tier"
    }

    dimension: zd_admin_tags {
      group_label: "1 - Requests Details"
      type: string
      sql: ${TABLE}.zd_admin_tags  ;;
      description: "ZD Ticket Admin Tags"
    }


    dimension: zd_group_name {
      group_label: "1 - Requests Details"
      type: string
      sql: ${TABLE}.zd_group_name  ;;
      description: "ZD Ticket Group Assigned"
    }

    dimension_group: zd_ticket_solved_at{
      label: "ZD Resolved"
      group_label: "2 - Resolved At Timeframes"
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
      sql: ${TABLE}.zd_solved_at ;;
    }

    dimension: jira_status_category {
      group_label: "1 - Requests Details"
      type: string
      sql: ${TABLE}.ji_status_category  ;;
      description: "JIRA Issue status"
    }

    dimension_group: jira_issue_solved_at{
      label: "JIRA Resolved"
      group_label: "2 - Resolved At Timeframes"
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
      sql: ${TABLE}.ji_resolved_at ;;
    }

    dimension: zd_priority {
      group_label: "1 - Requests Details"
      type: string
      sql: ${TABLE}.zd_priority  ;;
      description: "ZD Ticket Priority"
    }

    dimension: oshd_request_type {
      group_label: "1 - Requests Details"
      type: string
      sql: ${TABLE}."REQUEST_TYPE_V2" ;;
      description: "Indicates the request type of Jira ticket."
    }

    dimension: oshd_subcategory {
      group_label: "1 - Requests Details"
      type: string
      sql: ${TABLE}."OSHD_SUBCATEGORY" ;;
      description: "Indicates the type of request from OSHD subcategory customfield."
    }

    dimension: support_category {
      group_label: "1 - Requests Details"
      type: string
      sql: ${TABLE}.support_category  ;;
      description: "Indicates if its Fastlane or Company Trust Category"
    }

    dimension: company_trust_source {
      group_label: "1 - Requests Details"
      type: string
      sql: ${TABLE}.company_trust_source  ;;
      description: "Indicates Company trust Review Source"
    }

    dimension: company_trust_main_issue_driver {
      group_label: "1 - Requests Details"
      type: string
      sql: ${TABLE}.company_trust_main_issue_driver  ;;
      description: "Indicates Company Trust Issue driver"
    }

    dimension: reviews_team_approval_status {
      group_label: "1 - Requests Details"
      type: string
      sql: ${TABLE}.reviews_team_approval_status  ;;
      description: "Indicates Review Team status"
    }

    dimension: rca {
      group_label: "1 - Requests Details"
      type: string
      sql: ${TABLE}.rca  ;;
      description: "Root Cause Analysis"
    }

    #############   CUSTOM DIMENSIONS ##########
    dimension: is_approved {
      label: "Is Approved?"
      group_label: "1 - Requests Details"
      type: yesno
      sql: case when ${request_approved_at_raw} is not null then true end  ;;
      description: "Is the request Approved?"
    }

    dimension: is_declined_by_reviews_team {
      label: "Is Declined by Reviews Team?"
      group_label: "1 - Requests Details"
      type: yesno
      sql: ${reviews_team_approval_status} = 'Declined'  ;;
      description: "Is the request Declined by Review Team?"
    }

    dimension: is_ticket_open {
      label: "Is Ticket Open?"
      group_label: "1 - Requests Details"
      type: yesno
      sql:
        case
          when ${jira_status_category} in ('To Do', 'In Progress') or ${zd_status} in ('hold', 'open', 'pending')
          then true
        end;;
      description: "Category to check if ZD or JIRA is still open/actionable."
    }

    dimension: minutes_between_escalation_and_resolution {
      group_label: "3 - Processing Times"
      type: number
      sql:
        case
          when ${request_approved_at_raw} <  coalesce(${zd_ticket_solved_at_raw}, ${jira_issue_solved_at_raw})
          then 1.00 * TIMESTAMPDIFF(minute, ${request_approved_at_raw}, coalesce(${zd_ticket_solved_at_raw}, ${jira_issue_solved_at_raw}))
        end;;
      description: "Time in minutes from escalation approved to resolution."
    }

    dimension: hours_minutes_seconds_between_escalation_and_resolution {
      group_label: "3 - Processing Times"
      type: number
      value_format: "[hh]:mm:ss"
      sql: case
            when ${request_approved_at_raw} <  coalesce(${zd_ticket_solved_at_raw}, ${jira_issue_solved_at_raw})
            then 1.00 * TIMESTAMPDIFF(minute, ${request_approved_at_raw}, coalesce(${zd_ticket_solved_at_raw}, ${jira_issue_solved_at_raw}))/ 86400.0
          end;;
    }

    dimension: case_category {
      group_label: "1 - Requests Details"
      type: string
      sql: case
            when ${jira_link} is not null then 'JIRA'
            when ${zendesk_link} is not null then 'ZD'
            when ${jira_link} is null and ${zendesk_link} is null then 'Invalid'
          end  ;;
      description: "Is ZD, JIRA or invalid(no link inserted)?"
    }

#############   MEASURES ##########

    measure: count {
      type: count
      drill_fields: [request_detail*]
    }


    measure: count_approved {
      type: count_distinct
      filters: {
        field: is_approved
        value: "Yes"
      }
      sql: ${id};;
      drill_fields: [request_detail*]
    }

    measure: pct_approved_requests {
      label: "% Approved"
      type: number
      value_format: "0.00\%"
      sql: 1.00 * ${count_approved} /nullif(${count},0) * 100 ;;
      drill_fields: [request_detail*]
    }

    measure: count_declined_by_reviews_team{
      type: count_distinct
      filters: {
        field: is_declined_by_reviews_team
        value: "Yes"
      }
      sql: ${id};;
      drill_fields: [request_detail*]
    }

    measure: count_approved_by_reviews_team{
      type: count_distinct
      filters: {
        field: is_declined_by_reviews_team
        value: "No"
      }
      sql: ${id};;
      drill_fields: [request_detail*]
    }

    measure: pct_declined_by_reviews_team {
      label: "% Declined by Reviews Team"
      type: number
      value_format: "0.00\%"
      sql: 1.00 * ${count_declined_by_reviews_team} /nullif(${count},0) * 100 ;;
      drill_fields: [request_detail*]
    }

    measure: avg_minutes_to_resolution {
      group_label: "Processing Times"
      type: average
      sql:  ${minutes_between_escalation_and_resolution} ;;
      value_format_name: decimal_2
      drill_fields: [resolution_detail*]
    }

    measure: median_minutes_to_resolution {
      group_label: "Processing Times"
      type: number
      sql:  median(${minutes_between_escalation_and_resolution}) ;;
      value_format_name: decimal_2
      drill_fields: [resolution_detail*]
    }

    measure: avg_hs_to_resolution {
      group_label: "Processing Times"
      type: average
      sql:  ${minutes_between_escalation_and_resolution}/60 ;;
      value_format_name: decimal_2
      drill_fields: [resolution_detail*]
    }

    measure: median_hs_to_resolution {
      group_label: "Processing Times"
      type: number
      sql:  median(${minutes_between_escalation_and_resolution})/60 ;;
      value_format_name: decimal_2
      drill_fields: [resolution_detail*]
    }

    set: request_detail {
      fields: [zd_ticket_link, zd_status, jira_issue_link, jira_status_category, requester, request_created_at_time, reason_for_fast_lane, customer_email, admin_contract_link, issue_description, approver, request_approved_at_time]
    }

    set: resolution_detail {
      fields: [zd_ticket_link, zd_status, jira_issue_link, jira_status_category, requester, request_approved_at_time, zd_ticket_solved_at_time, jira_issue_solved_at_time, hours_minutes_seconds_between_escalation_and_resolution]
    }

  }
