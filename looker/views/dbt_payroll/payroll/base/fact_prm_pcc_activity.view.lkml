view: fact_prm_pcc_activity {
  label: "fact_prm_pcc_activity"
  sql_table_name:
    -- if dev -- dev_analytics.dbt_payroll.fact_prm_pcc_activity
    -- if prod -- analytics.dbt_payroll.fact_prm_pcc_activity
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Lam Dinh ;;
## Created date:02/28/2024;;
## Updated date:03/06/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      task_unique_id,
      task_template_id,
      task_name,
      task_due_at,
      task_completed_at_time,
      completed_by,
      completed_by_email,
      completed_by_name
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "The primary key/unique key of the table"
  }

  dimension_group: date {
    type: time
    timeframes: [
        date,
        week,
        month,
        quarter,
        year
    ]
    sql: ${TABLE}.date ;;
    description: "Activity date spine"
  }

  dimension: task_unique_id {
    type: string
    sql: ${TABLE}.task_unique_id ;;
    description: "The unique id of each task"
  }

  dimension: task_template_id {
    type: number
    sql: ${TABLE}.task_template_id ;;
    description: "The id of the task, indicate which type of tasks is it"
  }

  dimension: task_name {
    type: string
    sql: ${TABLE}.task_name ;;
    description: "The name of the task"
  }

  dimension: task_due_at {
    type: date
    sql: ${TABLE}.task_due_at ;;
    description: "Task due date"
  }

  dimension: completed_by {
    type: number
    sql: ${TABLE}.completed_by ;;
    description: "The profile id of the user who completed the task"
  }

  dimension: completed_by_email {
    type: string
    sql: ${TABLE}.completed_by_email ;;
    description: "The email of the user who completed the task"
  }

  dimension: completed_by_name {
    type: string
    sql: ${TABLE}.completed_by_name ;;
    description: "The name of the user who completed the task"
  }

  dimension: action_source {
    type: string
    sql: ${TABLE}.action_source ;;
    description: "Source of the completion action, e.g, PCC"
  }

  dimension: is_deel_internal {
    type: yesno
    sql: ${TABLE}.completed_by_email ilike '%deel.com%';;
    description: "Boolean field indicates whether the user who completed the task is a deel employee"
  }

  dimension_group: task_completed_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.task_completed_at ;;
    description: "Task completed at timestamp"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_total_tasks {
    type: count_distinct
    sql: ${TABLE}.task_unique_id ;;
    drill_fields: [detail*]
    description: "count distinct of all tasks completed"
  }

  measure: count_pcc_tasks {
    type: count_distinct
    sql: ${TABLE}.task_unique_id ;;
    drill_fields: [detail*]
    filters: [action_source: "PCC"]
    description: "count distinct of all tasks completed in PCC"
  }

  measure: prm_pcc_adoption_rate{
    type: number
    value_format_name: percent_2
    sql: ${count_pcc_tasks}/ NULLIF(${count_total_tasks},0) ;;
    description: "% of tasks completed in PCC out of all tasks completed"
    }

#}

}
