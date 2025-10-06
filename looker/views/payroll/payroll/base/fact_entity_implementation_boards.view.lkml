view: fact_entity_implementation_boards {
  label: "payroll"
  sql_table_name:
   -- if dev -- dev_analytics.payroll.fact_entity_implementation_boards
   -- if prod -- analytics.payroll.fact_entity_implementation_boards
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Lam Dinh ;;
## Created date:01/20/2024;;
## Updated date:01/20/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "PK of the table"
  }

  dimension: board_id {
    type: string
    sql: ${TABLE}.board_id ;;
    description: "FK to Monday board id"
  }

  dimension: task_id {
    type: number
    sql: ${TABLE}.task_id ;;
    description: "ID of the task to the board"
  }

  dimension: board_name {
    type: string
    sql: ${TABLE}.board_name ;;
    description: "The board name"
  }

  dimension: board_status {
    type: string
    sql: ${TABLE}.board_status ;;
    description: "Status of the board (e.g., active, inactive)"
  }

  dimension: board_permissions {
    type: string
    sql: ${TABLE}.board_permissions ;;
    description: "Permissions of the board"
  }

  dimension: task_name {
    type: string
    sql: ${TABLE}.task_name ;;
    description: "Task display name"
  }

  dimension: task_status {
    type: string
    sql: ${TABLE}.task_status ;;
    description: "Status of the task (e.g., Not Started, In Progress, Completed, Blocked, Scheduled)"
  }

  dimension: task_description {
    type: string
    sql: ${TABLE}.task_description ;;
    description: "Notes about the task"
  }

  dimension: task_owner {
    type: string
    sql: ${TABLE}.task_owner ;;
    description: "Which team/group owns the task to complete"
  }

  dimension: board_items_count {
    type: string
    sql: ${TABLE}.board_items_count ;;
    description: "Number of the tasks at the board"
  }

  dimension: board_synced_by {
    type: number
    sql: ${TABLE}.board_synced_by ;;
    description: "User id who initiated the sync"
  }

  dimension: is_task_visible_to_client {
    type: yesno
    sql: ${TABLE}.is_task_visible_to_client ;;
    description: "Task will be visible to client or not"
  }

  dimension_group: board_last_sync_at {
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
    sql: ${TABLE}.board_last_sync_at ;;
    description: "Last time board was synced with Monday"
  }

  dimension_group: board_created_at {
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
    sql: ${TABLE}.board_created_at ;;
    description: "Record creation timestamp for the board"
  }

  dimension_group: board_updated_at {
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
    sql: ${TABLE}.board_updated_at ;;
    description: "Record last updated timestamp for the board"
  }

  dimension_group: task_due_at {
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
    sql: ${TABLE}.task_due_at ;;
    description: "Task due date"
  }

  dimension: overdue_status {
    type: string
    sql:
    CASE
      WHEN ${TABLE}.task_due_at IS NULL THEN 'no_due_date'
      WHEN ${TABLE}.task_due_at::date < CURRENT_DATE THEN 'overdue'
      WHEN ${TABLE}.task_due_at::date >= CURRENT_DATE
           AND ${TABLE}.task_due_at::date <= CURRENT_DATE + INTERVAL '3 day' THEN 'almost_overdue'
      WHEN ${TABLE}.task_due_at::date > CURRENT_DATE + INTERVAL '3 day' THEN 'not_overdue'
    END ;;
    description: "Status of the task based on due date"
  }

  dimension_group: task_last_sync_at {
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
    sql: ${TABLE}.task_last_sync_at ;;
    description: "Last time task was synced with Monday"
  }

  dimension_group: task_created_at {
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
    sql: ${TABLE}.task_created_at ;;
    description: "Record creation timestamp for the task"
  }

  dimension_group: task_updated_at {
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
    sql: ${TABLE}.task_updated_at ;;
    description: "Record last updated timestamp for the task"
  }

  dimension: task_phase {
    type: string
    sql: ${TABLE}.task_phase ;;
    description: "The stage or phase in a Monday PIT that groups related tasks together"
  }

  measure: count_tasks {
    type: count_distinct
    sql: ${task_id} ;;
    description: "Count of distinct total tasks"
  }

  measure: count_not_started_tasks {
    type: count_distinct
    sql: ${task_id} ;;
    description: "Count of distinct total tasks"
    filters: [task_status: "NOT_STARTED"]
  }

  measure: count_in_progress_tasks {
    type: count_distinct
    sql: ${task_id} ;;
    description: "Count of distinct total tasks"
    filters: [task_status: "IN_PROGRESS"]
  }

  measure: count_completed_tasks {
    type: count_distinct
    sql: ${task_id} ;;
    description: "Count of distinct total tasks"
    filters: [task_status: "COMPLETED"]
  }

  measure: count_pending_tasks {
    type: count_distinct
    sql: ${task_id} ;;
    description: "Count of distinct tasks that are not completed"
    filters: [task_status: "-COMPLETED"]
  }

  measure: count_boards {
    type: count_distinct
    sql: ${board_id} ;;
    description: "Count of distinct boards"
  }

#}

}
