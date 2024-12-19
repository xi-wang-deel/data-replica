view: fact_wiki_maintenance_tickets {
  sql_table_name:
   -- if dev -- dev_analytics.deel_wiki.fact_wiki_maintenance_tickets
   -- if prod -- analytics.deel_wiki.fact_wiki_maintenance_tickets
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'IGNACIO_CHAIA' ;;
## Created date:11/08/24;;
## Updated date:11/08/24;;
## Description:'This model consolidates maintenance ticket data, page maintenance cycles, and ticket status changes for reporting on the lifecycle and scheduling of maintenance tickets across pages.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: maintenance_ticket_id {
    primary_key: yes
    hidden: yes
    type: number
    sql: ${TABLE}.maintenance_ticket_id ;;
    description: "Table Primary Key for maintenance tickets."
  }

  dimension: page_id {
    type: number
    hidden: yes
    sql: ${TABLE}.page_id ;;
    description: "Related page ID for the maintenance ticket."
  }

  dimension: page_title {
    type:  string
    hidden: yes
    sql: ${fact_wiki_pages.page_title} ;;
    description: "The title of the page."
  }

  dimension: page_author_name {
    type:  string
    hidden: yes
    sql: ${fact_wiki_pages.author_name} ;;
    description: "The name of the author of the page."
  }

  dimension: assignee_name {
    group_label: "1 - Jira Details"
    type: string
    sql: ${TABLE}.assignee_name ;;
    description: "User Name assigned in JIRA."
  }

  dimension: assignee_email {
    group_label: "1 - Jira Details"
    type: string
    sql: ${TABLE}.assignee_email ;;
    description: "The email address of the user. Depending on the user’s privacy setting, this may be returned as null."
  }

  dimension: ticket_status {
    group_label: "0 - Maintenance Cycle Details"
    hidden: yes
    type: string
    sql: ${TABLE}.ticket_status ;;
    description: "Actual ticket status as shown in JIRA"
  }

  dimension: adjusted_ticket_status {
    group_label: "0 - Maintenance Cycle Details"
    label: "Ticket Status - Adjusted"
    group_item_label: "Ticket Status"
    type: string
    sql: ${TABLE}.adjusted_ticket_status ;;
    description: "Custom status that maps 'Closed' and 'Rejected' to 'Resolved', 'Reopened' to 'Open', and retains the original status for others."
  }

  dimension: jira_issue_key {
    group_label: "1 - Jira Details"
    type: string
    sql: ${TABLE}.jira_issue_key ;;
    description: "Unique JIRA key for the maintenance ticket."
  }

  dimension: jira_issue_url {
    group_label: "1 - Jira Details"
    type: string
    sql: ${TABLE}.jira_issue_url ;;
    description: "JIRA URL link to the maintenance ticket."
  }

  dimension: rank_newest {
    group_label: "0 - Maintenance Cycle Details"
    type: number
    sql: ${TABLE}.rank_newest ;;
    description: "Rank of the ticket within a page by creation date, with 1 being the most recent."
  }

  dimension: rank_oldest {
    group_label: "0 - Maintenance Cycle Details"
    type: number
    sql: ${TABLE}.rank_oldest ;;
    description: "Rank of the ticket within a page by creation date, with 1 being the oldest."
  }

  dimension: cycle_interval_months {
    group_label: "0 - Maintenance Cycle Details"
    type: number
    sql: ${TABLE}.cycle_interval_months ;;
    description: "The maintenance cycle interval in months for each page."
  }

  dimension: is_latest_maintenance_ticket {
    label: "Is Current Cycle?"
    group_label: "0 - Maintenance Cycle Details"
    type: yesno
    sql: ${TABLE}.is_latest_maintenance_ticket ;;
    description: "Indicates if the ticket is the most recent for the page."
  }

  dimension: is_overdue {
    label: "Is Overdue?"
    group_label: "0 - Maintenance Cycle Details"
    type: yesno
    sql: ${TABLE}.is_overdue ;;
    description: "Indicates if the ticket is overdue based on the due date."
  }

  dimension: was_overdue {
    label: "Was Overdue?"
    group_label: "0 - Maintenance Cycle Details"
    type: yesno
    sql: ${TABLE}.was_overdue ;;
    description: "Indicates if the ticket was overdue upon resolution."
  }

  dimension: is_open {
    label: "Is Open?"
    group_label: "0 - Maintenance Cycle Details"
    type: yesno
    sql: ${TABLE}.is_open ;;
    description: "Indicates if the ticket is currently open."
  }

  dimension: was_resolved {
    label: "Was Resolved?"
    group_label: "0 - Maintenance Cycle Details"
    type: yesno
    sql: ${TABLE}.was_resolved ;;
    description: "Indicates if the ticket was resolved."
  }

  dimension: ticket_created_date {
    hidden:  yes
    type: date
    sql: ${TABLE}.ticket_created_date ;;
    description: "Date for when the maintenance ticket was created."
  }

  dimension: ticket_due_date {
    group_label: "0 - Maintenance Cycle Details"
    type: date
    sql: ${TABLE}.ticket_due_date ;;
    description: "Due date for the maintenance ticket."
  }

  dimension: previous_maintenance_cycle_date {
    group_label: "0 - Maintenance Cycle Details"
    type: date
    sql: ${TABLE}.previous_maintenance_cycle_date ;;
    description: "The creation date of the previous maintenance ticket for the page."
  }

  dimension: next_maintenance_cycle_date {
    group_label: "0 - Maintenance Cycle Details"
    hidden: yes
    type: date
    sql: ${TABLE}.next_maintenance_cycle_date ;;
    description: "The calculated scheduled date for the next maintenance cycle."
  }

  dimension_group: ticket_created_at {
    group_label: "2 - Tickets Created At Timeframes"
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
    sql: ${TABLE}.ticket_created_at ;;
    description: "Timestamp for when the maintenance ticket was created."
  }

  dimension_group: ticket_updated_at {
    group_label: "2 - Tickets Updated At Timeframes"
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
    sql: ${TABLE}.ticket_updated_at ;;
    description: "Timestamp for the last update of the maintenance ticket."
  }

  dimension_group: page_created_at {
    hidden:  yes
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
    sql: ${TABLE}.page_created_at ;;
    description: "Page creation timestamp"
  }

  dimension_group: page_updated_at {
    hidden:  yes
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
    sql: ${TABLE}.page_updated_at ;;
    description: "Page update timestamp"
  }

  dimension_group: open_at {
    group_label: "2 - Ticket Open At Timeframes"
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
    sql: ${TABLE}.open_at ;;
    description: "Timestamp when the ticket entered 'Open' status."
  }

  dimension_group: in_progress_at {
    hidden:  yes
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
    sql: ${TABLE}.in_progress_at ;;
    description: "Timestamp when the ticket entered 'In Progress' status."
  }

  dimension_group: resolved_at {
    group_label: "2 - Tickets Resolved At Timeframes"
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
    sql: ${TABLE}.resolved_at ;;
    description: "Timestamp when the ticket was resolved."
  }

  dimension_group: previous_maintenance_cycle_at {
    group_label: "3 - Ticket Previous Cycle Date Timeframes"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.previous_maintenance_cycle_date ;;
    description: "Timestamp for the previous maintenance cycle of the page, before selected ticket."
  }

  dimension_group: next_maintenance_cycle_at {
    group_label: "3 - Ticket Next Cycle Date Timeframes"
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.next_maintenance_cycle_date ;;
    description: "Timestamp for the Next maintenance cycle of the page, after selected ticket."
  }

  dimension: hours_open_to_resolved_status {
    hidden:  yes
    type: number
    sql: ${TABLE}.hours_open_to_resolved_status ;;
    description: "The number of hours the maintenance ticket remained in 'Open' status before progressing to 'Resolved' status."
  }

  dimension: actual_cycle_days {
    group_label: "0 - Maintenance Cycle Details"
    type: number
    sql: ${TABLE}.actual_cycle_days ;;
    description: "The number of days between the previous maintenance ticket creation date and the current maintenance ticket creation date for the page. This indicates the actual cycle time between maintenance events."
  }

  dimension: days_until_next_cycle {
    group_label: "0 - Maintenance Cycle Details"
    type: number
    sql: ${TABLE}.days_until_next_cycle ;;
    description: "The number of days remaining until the next scheduled maintenance cycle, based on the `next_maintenance_cycle_date`."
  }

#}

}
