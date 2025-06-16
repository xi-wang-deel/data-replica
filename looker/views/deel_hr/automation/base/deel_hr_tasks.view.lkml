view: deel_hr_tasks {
  sql_table_name:
   -- if dev -- dev_analytics.deel_hr.deel_hr_tasks
   -- if prod -- analytics.deel_hr.deel_hr_tasks
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LEONARDO_RABAJOLI' ;;
## Created date:06/13/25;;
## Updated date:06/13/25;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}
##################
#---DIMENSIONS---#
##################

#{

  dimension: task_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.task_id ;;
    description: "Unique identifier for the task"
  }

  dimension: hris_assignment_id {
    type: number
    sql: ${TABLE}.hris_assignment_id ;;
    description: "FK to hris_assignments"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "The organization the assignment is associated with"
  }

  dimension: task_display_name {
    type: string
    sql: ${TABLE}.task_display_name ;;
    description: "gives an ability to override the task type display name"
  }

  dimension: task_description {
    type: string
    sql: ${TABLE}.task_description ;;
    description: "A full description of the assignment, detailing what needs to be done"
  }

  dimension: task_cta_route {
    type: string
    sql: ${TABLE}.task_cta_route ;;
    description: "The page the assignment will lead the user to"
  }

  dimension: task_status {
    type: string
    sql: ${TABLE}.task_status ;;
    description: "The status of the task"
  }

  dimension: created_by_hris_organization_user_id {
    type: string
    sql: ${TABLE}.created_by_hris_organization_user_id ;;
    description: "FK to hris_organization_users. The hris organization user that created the task"
  }

  dimension: is_reminder_sent {
    type: yesno
    sql: ${TABLE}.is_reminder_sent ;;
    description: "Indicates whether the reminder has been sent"
  }

  dimension_group: due_date {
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
    sql: ${TABLE}.due_date ;;
    description: "The date by which the assignment should be completed"
  }

  dimension_group: created_at {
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
    description: "Date and time of assignment creation"
  }

   dimension_group: resolved_at {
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
    description: "Timestamp of when the task was resolved"
  }

  dimension_group: remind_at {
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
    sql: ${TABLE}.remind_at ;;
    description: "Timestamp of when the reminder should be sent to the assignee(s)"
  }

  dimension_group: since_task_created {
    type: duration
    intervals: [day]
    sql_start: ${TABLE}.created_at ;;
    sql_end: CASE WHEN ${TABLE}.task_status = 'COMPLETED' THEN ${TABLE}.updated_at ELSE NULL END ;;
  }

  dimension: creation_context_entity_id {
    type: string
    sql: ${TABLE}.creation_context_entity_id ;;
    description: "The id of the entity the task is associated with"
  }

  dimension: task_type_id {
    type: string
    sql: ${TABLE}.task_type_id ;;
    description: "FK to task_types"
  }

  dimension: updated_by_hris_organization_user_id {
    type: string
    sql: ${TABLE}.updated_by_hris_organization_user_id ;;
    description: "FK to hris_organization_users. The hris organization user that last updated the task"
  }

  dimension: resolved_by_hris_organization_user_id {
    type: string
    sql: ${TABLE}.resolved_by_hris_organization_user_id ;;
    description: "FK to hris_organization_users. The hris organization user that resolved the task"
  }

  dimension: creation_context_entity_type {
    type: string
    sql: ${TABLE}.creation_context_entity_type ;;
    description: "The type of the entity the task is associated with"
  }

  dimension: task_type_context {
    type: string
    sql: ${TABLE}.task_type_context ;;
    description: "The context of the task, will define the assignee types"
  }

  dimension: task_type_category {
    type: string
    sql: ${TABLE}.task_type_category ;;
    description: "Defines the category in which the task will be shown"
  }

  dimension: task_type_display_name {
    type: string
    sql: ${TABLE}.task_type_display_name ;;
    description: "The name that will be displayed to the user"
  }

  dimension: task_type_name {
    type: string
    sql: ${TABLE}.task_type_name ;;
    description: "Type of the scheduled action to execute"
  }

  dimension: task_cta_label {
    type: string
    sql: ${TABLE}.task_cta_label ;;
    description: "The label of the task button"
  }

  dimension: task_priority {
    type: number
    sql: ${TABLE}.task_priority ;;
    description: "The priority of the task"
  }

  dimension: is_organization_admin {
    type: yesno
    sql: ${TABLE}.is_organization_admin ;;
    description: "Whether this task will be assigned to organization admins"
  }

  dimension: is_resolvable {
    type: yesno
    sql: ${TABLE}.is_resolvable ;;
    description: "Whether the task is manually resolvable"
  }

  dimension: use_internal_notifications {
    type: yesno
    sql: ${TABLE}.use_internal_notifications ;;
    description: "Whether to use internal notifications for this task type"
  }

  dimension: is_dismissable {
    type: yesno
    sql: ${TABLE}.is_dismissable ;;
    description: "Whether the task is dismissible"
  }

  dimension: is_first_organization_task {
    type: yesno
    sql: ${TABLE}.is_first_organization_task ;;
    description: "Whether the task is the first ever created by the Organization"
  }

  dimension_group: expired_at {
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
    sql: ${TABLE}.expired_at ;;
    description: "The date the task expires"
  }

  dimension_group: updated_at {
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
    sql: ${TABLE}.updated_at ;;
    description: "The date and time the task was last updated"
  }
#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}
