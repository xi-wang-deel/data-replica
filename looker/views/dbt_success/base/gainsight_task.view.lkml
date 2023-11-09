view: gainsight_task {
  sql_table_name: dbt_success.gainsight_task ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'TREVOR_PAHIGIAN' ;;
## Created date:11/08/23;;
## Updated date:11/08/23;;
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
    group_label: "Task Dimensions"
    primary_key: yes
    type: string
    sql: ${TABLE}.task_id ;;
    description: "GS unique ID for the CTA Task"
  }

  dimension: cta_id {
    hidden: yes
    type: string
    sql: ${TABLE}.cta_id ;;
    description: "GS unique ID for the related CTA object"
  }

  dimension: creator_id {
    hidden: yes
    type: string
    sql: ${TABLE}.creator_id ;;
    description: "GS User ID of the user that created the CTA Task"
  }

  dimension: playbook_task_id {
    hidden: yes
    type: string
    sql: ${TABLE}.playbook_task_id ;;
    description: "GS playbook_task ID related back to the CTA Task"
  }

  dimension: priority_id {
    hidden: yes
    type: string
    sql: ${TABLE}.priority_id ;;
    description: "CTA Task priority ID related to the CTA Task"
  }

  dimension: parent_id {
    hidden: yes
    type: string
    sql: ${TABLE}.parent_id ;;
    description: "GS ID for the parent object related to the CTA Task"
  }

  dimension: type_id {
    hidden: yes
    type: string
    sql: ${TABLE}.type_id ;;
    description: "CTA Task type ID related to the CTA Task"
  }

  dimension: company_id {
    hidden: yes
    type: string
    sql: ${TABLE}.company_id ;;
    description: "GS Company ID associated with the CTA Task"
  }

  dimension: status_id {
    hidden: yes
    type: string
    sql: ${TABLE}.status_id ;;
    description: "CTA Task status ID related to the CTA Task"
  }

  dimension: playbook_id {
    hidden: yes
    type: string
    sql: ${TABLE}.playbook_id ;;
    description: "GS playbook ID for object related to the CTA Task"
  }

  dimension: source {
    group_label: "Task Dimensions"
    type: string
    sql: ${TABLE}.source ;;
    description: "The source from which the CS task is created. Manual = created by a user, Activity = created from a timeline entry, from Rules, Survey, etc."
  }

  dimension: task_name {
    group_label: "Task Dimensions"
    type: string
    sql: ${TABLE}.task_name ;;
    description: ""
  }

  dimension: close_source {
    group_label: "Task Dimensions"
    type: string
    sql: ${TABLE}.close_source ;;
    description: "TBD"
  }

  dimension: description {
    group_label: "Task Dimensions"
    type: string
    sql: ${TABLE}.description ;;
    description: "Description entered for the CTA Task"
  }

  dimension: entity_type {
    group_label: "Task Dimensions"
    type: string
    sql: ${TABLE}.entity_type ;;
    description: "Entity type entered for the CTA Task"
  }

  dimension: over_due_type {
    group_label: "Task Dimensions"
    type: string
    sql: ${TABLE}.over_due_type ;;
    description: "The value entered for the over due type on the CTA Task"
  }

  dimension: task_type {
    group_label: "Task Dimensions"
    type: string
    sql: ${TABLE}.task_type ;;
    description: "Value selected for the Task type"
  }

  dimension: task_priority {
    group_label: "Task Dimensions"
    type: string
    sql: ${TABLE}.task_priority ;;
    description: "Value selected for the Task priority"
  }

  dimension: task_status {
    group_label: "Task Dimensions"
    type: string
    sql: ${TABLE}.task_status ;;
    description: "Value selected for the Task status                  "
  }

  dimension: days_past_due_date {
    group_label: "Task Dimensions"
    type: number
    sql: ${TABLE}.days_past_due_date ;;
    description: "The number of days that a CTA Task passed the due date"
  }

  dimension: display_order {
    group_label: "Task Dimensions"
    type: number
    sql: ${TABLE}.display_order ;;
    description: "Display order of the CTA Task in the Gainsight UI"
  }

  dimension: is_overdue {
    group_label: "Task Booleans"
    type: yesno
    sql: ${TABLE}.is_overdue ;;
    description: "Returns TRUE if a CTA Task is past the due date"
  }

  dimension: is_closed {
    group_label: "Task Booleans"
    type: yesno
    sql: ${TABLE}.is_closed ;;
    description: "Status of a Task whether it is Closed or not"
  }

  dimension: start_date {
    group_label: "Task Dates"
    type: date
    sql: ${TABLE}.start_date ;;
    description: "Start date present for the CTA Task"
  }

  dimension: due_date {
    group_label: "Task Dates"
    type: date
    sql: ${TABLE}.due_date ;;
    description: "The due date of a CTA Task"
  }

  dimension: original_due_date {
    group_label: "Task Dates"
    type: date
    sql: ${TABLE}.original_due_date ;;
    description: "The original due date of the CTA Task"
  }

  dimension: updated_at {
    group_label: "Task Dates"
    type: date_time
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp that the CTA Task record was last updated"
  }

  dimension_group: created {
    group_label: "Task Dates"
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

  dimension: _fivetran_synced {
    hidden: yes
    type: date_time
    sql: ${TABLE}._fivetran_synced ;;
    description: "Timestamp that the CTA Task last synced with fivetran"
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
