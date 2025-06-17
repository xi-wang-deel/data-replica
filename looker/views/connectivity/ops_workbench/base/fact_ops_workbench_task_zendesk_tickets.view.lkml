view: fact_ops_workbench_task_zendesk_tickets {
  sql_table_name:
   -- if dev -- dev_analytics.ops_workbench.fact_ops_workbench_task_zendesk_tickets
   -- if prod -- analytics.ops_workbench.fact_ops_workbench_task_zendesk_tickets
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LUIZ_BRITO' ;;
## Created date:06/13/25;;
## Updated date:06/13/25;;
## Description:'Table with data from zendesk tickets that are associated to Workbench tasks';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "The primary key of the table, uniquely identifying each row."
  }

  dimension: task_id {
    type: string
    sql: ${TABLE}.task_id ;;
    description: "ID of the Ops Workbench task."
  }

  dimension: zendesk_ticket_id {
    type: string
    sql: ${TABLE}.zendesk_ticket_id ;;
    description: "Internal Zendesk ticket ID."
  }

  dimension: external_zendesk_ticket_id {
    type: number
    sql: ${TABLE}.external_zendesk_ticket_id ;;
    description: "The ID of the ticket in Zendesk."
  }

  dimension: requester_id {
    type: string
    sql: ${TABLE}.requester_id ;;
    description: "The user ID who requested the ticket."
  }

  dimension: submitter_id {
    type: string
    sql: ${TABLE}.submitter_id ;;
    description: "The user ID who submitted the ticket."
  }

  dimension: assignee_id {
    type: string
    sql: ${TABLE}.assignee_id ;;
    description: "The user ID who assigned to the ticket."
  }

  dimension: zendesk_ticket_status {
    type: string
    sql: ${TABLE}.zendesk_ticket_status ;;
    description: "Status of the Zendesk ticket."
  }

  dimension: zendesk_ticket_priority {
    type: string
    sql: ${TABLE}.zendesk_ticket_priority ;;
    description: "Priority level of the Zendesk ticket."
  }

  dimension: zendesk_ticket_subject {
    type: string
    sql: ${TABLE}.zendesk_ticket_subject ;;
    description: "Subject or title of the Zendesk ticket."
  }

  dimension: zendesk_ticket_description {
    type: string
    sql: ${TABLE}.zendesk_ticket_description ;;
    description: "Detailed description of the Zendesk ticket."
  }

  dimension: sync_status {
    type: string
    sql: ${TABLE}.sync_status ;;
    description: "The status of sync with the Zendesk ticket, e.g. `synced`, `error`, `not_found`, or `webhook_resync`."
  }

  dimension: comment_count {
    type: number
    sql: ${TABLE}.comment_count ;;
    description: "The number of comments on the Zendesk ticket."
  }

  dimension: is_following_zendesk_updates {
    type: yesno
    sql: ${TABLE}.is_following_zendesk_updates ;;
    description: "Indicates whether the task is tracking updates from the linked Zendesk ticket."
  }

  dimension_group: record_created_at {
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
    sql: ${TABLE}.record_created_at ;;
    description: "The timestamp when the row was created."
  }

  dimension_group: zendesk_ticket_created_at {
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
    sql: ${TABLE}.zendesk_ticket_created_at ;;
    description: "Timestamp when the Zendesk ticket was created."
  }

  dimension_group: zendesk_ticket_updated_at {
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
    sql: ${TABLE}.zendesk_ticket_updated_at ;;
    description: "Timestamp when the Zendesk ticket was updated."
  }

#}

}
