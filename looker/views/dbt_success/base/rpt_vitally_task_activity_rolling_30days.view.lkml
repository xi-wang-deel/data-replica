view: rpt_vitally_task_activity_rolling_30days {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_success.rpt_vitally_task_activity_rolling_30days
    -- if prod -- analytics.dbt_success.rpt_vitally_task_activity_rolling_30days
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'TREVOR_PAHIGIAN' ;;
## Created date:10/05/23;;
## Updated date:10/05/23;;
## Description:'Data Owner: Trevor Pahigian, Revenue & Growth\n\nSlack Channel ID: C05B2CB4THD\n\nThis model is for providing an activity view into Vitally Tasks. We will provide a view into task activity over the last 30 days. Specifically, this model is designed to provide insights into task and overdue task rates over time.\n\nA row in this model represents a day per task.\n';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      vitally_tasks_api.task_id,
      vitally_tasks_api.task_vitally_link,
      vitally_tasks_api.task_assignee_email,
      vitally_tasks_api.task_category_id,
      vitally_tasks_api.task_name,
      vitally_tasks_api.task_tags,
      vitally_tasks_api.project_name,
      vitally_tasks_api.task_created_date,
      vitally_tasks_api.task_due_date,
      vitally_tasks_api.task_completed_date
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    hidden: yes
    sql: ${TABLE}.unique_key ;;
    description: "Unique Key for each row"
  }

  dimension_group: date {
    type: time
    timeframes: [date, week, month, year]
    datatype: date
    sql: ${TABLE}.date ;;
    description: "Date of task activity."
  }

  dimension: task_id {
    type: string
    hidden: yes
    sql: ${TABLE}.task_id ;;
    description: "Vitally's unique ID for the Task"
  }

  dimension: organization_id {
    type: number
    hidden: yes
    sql: ${TABLE}.organization_id ;;
    description: "Deel's unique ID for the account          "
  }

  dimension: task_category_id {
    type: string
    hidden: yes
    sql: ${TABLE}.task_category_id ;;
    description: "The ID of the Vitally Note Category the Note belongs to"
  }

  dimension: task_category_name {
    type: string
    hidden: yes
    sql: ${TABLE}.task_category_name ;;
    description: "The full name of the Category"
  }

  dimension: task_vitally_link {
    type: string
    hidden: yes
    sql: ${TABLE}.task_vitally_link ;;
    description: "External link to view the object in the Vitally UI"
  }

  dimension: task_assignee_email {
    type: string
    hidden: yes
    sql: ${TABLE}.task_assignee_email ;;
    description: "The email of the Admin"
  }

  dimension: backlog_status {
    type: string
    hidden: no
    sql: ${TABLE}.backlog_status ;;
    description: "Status field for whether a vitally task is completed, overdue, or open. An incomplete task that is not overdue is considered open."
  }

  dimension: was_task_overdue {
    type: yesno
    hidden: yes
    sql: ${TABLE}.was_task_overdue ;;
    description: "This field is for Vitally activity, in which we apply the is_task_overdue logic for historical dates. We check if, on a given date, an incomplete task had a due date in the past."
  }

  dimension: was_task_complete {
    type: yesno
    hidden: yes
    sql: ${TABLE}.was_task_complete ;;
    description: "This field is for Vitally activity. We check if, on a given date, a task was completed."
  }

  dimension: was_task_open {
    type: yesno
    hidden: yes
    sql: ${TABLE}.was_task_open ;;
    description: "This field is for Vitally activity. We check if, on a given date, an incomplete task was NOT overdue, meaning the due date was the given date or in the future."
  }

  dimension: was_task_missing_due_date {
    type: yesno
    hidden: yes
    sql: ${TABLE}.was_task_missing_due_date ;;
    description: "This field will update based on whether a task currently has a due date value missing. This is intended for tracking purposes of the backlog."
  }

  dimension: task_created_date {
    type: date
    hidden: yes
    sql: ${TABLE}.task_created_date ;;
    description: "Date that the task was created in Vitally."
  }

  dimension: task_due_date {
    type: date
    hidden: yes
    sql: ${TABLE}.task_due_date ;;
    description: "The date of when the object is due"
  }

  dimension: task_completed_date {
    type: date
    hidden: yes
    sql: ${TABLE}.task_completed_date ;;
    description: "Truncated date for the completed_at timestamp"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_unique_tasks {
    hidden: no
    description: "Count of unique Vitally tasks"
    type: count_distinct
    sql: ${task_id} ;;
    drill_fields: [detail*]
  }

  measure: count_tasks {
    hidden: no
    description: "Count of Vitally tasks, per day"
    type: count
    drill_fields: [detail*]
  }

  measure: count_tasks_overdue {
    hidden: no
    description: "Count of Vitally tasks that are incomplete and the due date is in the past, per day"
    type: count
    filters: [was_task_overdue: "yes"]
    drill_fields: [detail*]
  }

  measure: count_tasks_open {
    hidden: no
    description: "Count of Vitally tasks that are incomplete and the due date is on the given date or in the futrue, per day"
    type: count
    filters: [was_task_open: "yes"]
    drill_fields: [detail*]
  }

  measure: count_tasks_no_due_date_set {
    hidden: no
    description: "Count of Vitally tasks that currently have no due date value. This field is from the rolling 30 day perspective."
    type: count
    filters: [was_task_missing_due_date: "yes"]
    drill_fields: [detail*]
  }

  measure: count_tasks_completed {
    hidden: no
    description: "Count of Vitally tasks that are completed on a given date"
    type: count
    filters: [was_task_complete: "yes"]
    drill_fields: [detail*]
  }


#}

}
