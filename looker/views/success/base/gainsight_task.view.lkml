view: gainsight_task {
  sql_table_name:
    -- if dev -- dev_analytics.customer_success.gainsight_task
    -- if prod -- analytics.customer_success.gainsight_task
    ;;
##################
#---VIEW ADMIN---#
##################

#{

## Owner:'TREVOR_PAHIGIAN' ;;
## Created date:02/08/24;;
## Updated date:02/08/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      task_id,
      task_name,
      task_status,
      task_priority,
      task_type,
      due_date,
      is_overdue,
      is_closed,
      created_date
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: task_id {
    group_label: "CS Task Dimensions"
    primary_key: yes
    type: string
    sql: ${TABLE}.task_id ;;
    description: "GS unique ID for the CTA Task"
  }

  dimension: cta_id {
    group_label: "CS Task FK"
    hidden: yes
    type: string
    sql: ${TABLE}.cta_id ;;
    description: "GS unique ID for the related CTA object"
  }

  dimension: playbook_task_id {
    group_label: "CS Task FK"
    hidden: yes
    type: string
    sql: ${TABLE}.playbook_task_id ;;
    description: "GS playbook_task ID related back to the CTA Task"
  }

  dimension: parent_id {
    group_label: "CS Task FK"
    hidden: yes
    type: string
    sql: ${TABLE}.parent_id ;;
    description: "GS ID for the parent object related to the CTA Task"
  }

  dimension: playbook_id {
    group_label: "CS Task FK"
    hidden: yes
    type: string
    sql: ${TABLE}.playbook_id ;;
    description: "GS playbook ID for object related to the CTA Task"
  }

  dimension: task_name {
    group_label: "CS Task Dimensions"
    type: string
    sql: ${TABLE}.task_name ;;
    description: "Name of the CTA Task in gainsight"
  }

  dimension: csm_pulse {
    group_label: "CS Task Dimensions"
    type: string
    sql: ${TABLE}.csm_pulse ;;
    description: "CSM pulse field in gainsight"
  }

  dimension: entity_type {
    group_label: "CS Task Dimensions"
    type: string
    sql: ${TABLE}.entity_type ;;
    description: "Entity type entered for the CTA Task"
  }

  dimension: task_type {
    group_label: "CS Task Dimensions"
    type: string
    sql: ${TABLE}.task_type ;;
    description: "Value selected for the Task type"
  }

  dimension: task_priority {
    group_label: "CS Task Dimensions"
    type: string
    sql: ${TABLE}.task_priority ;;
    description: "Value selected for the Task priority"
  }

  dimension: task_status {
    group_label: "CS Task Dimensions"
    type: string
    sql: ${TABLE}.task_status ;;
    description: "Value selected for the Task status                  "
  }

  dimension: over_due_type {
    group_label: "CS Task Dimensions"
    type: string
    sql: ${TABLE}.over_due_type ;;
    description: "The value entered for the over due type on the CTA Task"
  }

  dimension: source {
    group_label: "CS Task Dimensions"
    type: string
    sql: ${TABLE}.source ;;
    description: "The source from which the CS task is created. Manual = created by a user, Activity = created from a timeline entry, from Rules, Survey, etc."
  }

  dimension: close_source {
    group_label: "CS Task Dimensions"
    type: string
    sql: ${TABLE}.close_source ;;
    description: "TBD"
  }

  dimension: days_past_due_date {
    group_label: "CS Task Dimensions"
    type: number
    sql: ${TABLE}.days_past_due_date ;;
    description: "The number of days that a CTA Task passed the due date"
  }

  dimension: display_order {
    group_label: "CS Task Dimensions"
    type: number
    sql: ${TABLE}.display_order ;;
    description: "Display order of the CTA Task in the Gainsight UI"
  }

  dimension: is_overdue {
    group_label: "CS Task Booleans"
    type: yesno
    sql: ${TABLE}.is_overdue ;;
    description: "Returns TRUE if the CTA task was past its due date on the current day"
  }

  dimension: is_closed {
    group_label: "CS Task Booleans"
    type: yesno
    sql: ${TABLE}.is_closed ;;
    description: "Returns TRUE if the CTA task was closed on the current day or prior"
  }

  dimension: is_created {
    group_label: "CS Task Booleans"
    type: yesno
    sql: ${TABLE}.is_created ;;
    description: "Returns TRUE if the CTA task was created on the current day"
  }

  dimension: is_open {
    group_label: "CS Task Booleans"
    type: yesno
    sql: ${TABLE}.is_open ;;
    description: "Returns TRUE if the CTA task was not closed on the current day"
  }

  dimension: is_due {
    group_label: "CS Task Booleans"
    type: yesno
    sql: ${TABLE}.is_due ;;
    description: "Returns TRUE if the CTA task was due on the current day"
  }

  dimension: start_date {
    group_label: "CS Task Dates"
    type: date
    sql: ${TABLE}.start_date ;;
    description: "Start date present for the CTA Task"
  }

  dimension: due_date {
    group_label: "CS Task Dates"
    type: date
    sql: ${TABLE}.due_date ;;
    description: "The due date of a CTA Task"
  }

  dimension: original_due_date {
    group_label: "CS Task Dates"
    type: date
    sql: ${TABLE}.original_due_date ;;
    description: "The original due date of the CTA Task"
  }

  dimension_group: created {
    group_label: "CS Task Dates"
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
    sql: ${TABLE}.created_at ;;
    description: "Timestamp of creation for the CTA Task"
  }

  dimension: updated_at {
    group_label: "CS Task Dates"
    type: date_time
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp that the CTA Task record was last updated"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count_tasks {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}
