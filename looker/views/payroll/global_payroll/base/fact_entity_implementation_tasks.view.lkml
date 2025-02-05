view: fact_entity_implementation_tasks {
  label: "fact_entity_implementation_tasks"
  sql_table_name:
   -- if dev -- dev_analytics.payroll.fact_entity_implementation_tasks
   -- if prod -- analytics.payroll.fact_entity_implementation_tasks
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Isabel Rojas ;;
## Created date:02/03/2025;;
## Updated date:02/03/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: implementation_task_id {
    type: string
    sql: ${TABLE}.implementation_task_id ;;
    description: "PK of the table"
  }

  dimension: legal_entity_id {
    type: number
    sql: ${TABLE}.legal_entity_id ;;
    description: "Id of the legal entity"
  }

  dimension: task_type {
    type: string
    sql: ${TABLE}.task_type ;;
    description: "Type of the implementation task"
  }

  dimension: task_status {
    type: string
    sql: ${TABLE}.task_status ;;
    description: "Status of the implementation task"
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
    description: "Records the timestamp when the implementation task is due"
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
    description: "Status of the implementation task based on due date"
  }


  dimension_group: task_completed_at {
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
    sql: ${TABLE}.task_completed_at ;;
    description: "Records the timestamp when the implementation task is completed"
  }

#}

##################
#---MEASURES---#
##################


  measure: count_tasks {
    type: count_distinct
    sql: ${implementation_task_id} ;;
    description: "Count of distinct total tasks"
  }

  measure: count_not_started_tasks {
    type: count_distinct
    sql: ${implementation_task_id} ;;
    description: "Count of distinct total not started tasks"
    filters: [task_status: "NOT_STARTED"]
  }

  measure: count_in_progress_tasks {
    type: count_distinct
    sql: ${implementation_task_id} ;;
    description: "Count of distinct total tasks in progress"
    filters: [task_status: "IN_PROGRESS"]
  }

  measure: count_completed_tasks {
    type: count_distinct
    sql: ${implementation_task_id} ;;
    description: "Count of distinct total completed tasks"
    filters: [task_status: "COMPLETED"]
  }

  measure: count_pending_tasks {
    type: count_distinct
    sql: ${implementation_task_id} ;;
    description: "Count of distinct tasks that are not completed"
    filters: [task_status: "-COMPLETED"]
  }

}
