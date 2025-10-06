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
## Updated date:02/25/25;;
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

  dimension_group: gp_enabled_at {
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
    sql: ${TABLE}.gp_enabled_at ;;
    description: "Date when entity payroll settings record was created"
  }

  dimension: task_leadtime_hours {
    type: number
    description: "Difference in hours between GP activation and the task completion date"
    sql: ${TABLE}.task_leadtime_hours ;;
  }

  dimension: task_leadtime_days {
    type: number
    description: "Difference in days between GP activation and the task completion date"
    sql: round(${task_leadtime_hours} / 24, 2);;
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
