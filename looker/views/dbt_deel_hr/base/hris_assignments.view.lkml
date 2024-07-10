view: deel_hr_hris_assignments {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_deel_hr.deel_hr_hris_assignments
   -- if prod -- analytics.dbt_deel_hr.deel_hr_hris_assignments
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NANA_ABRAMPAH' ;;
## Created date:06/27/24;;
## Updated date:06/27/24;;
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

  dimension: hris_assignment_id {
    primary_key: yes
    type: number
    sql: ${TABLE}.hris_assignment_id ;;
    description: "Unique identifier for the HRIS assignment"
  }


  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "The organization the assignment is associated with"
  }

  dimension: hris_workflow_id {
    type: number
    sql: ${TABLE}.hris_workflow_id ;;
    description: "Workflow ID associated with the task"
  }

  dimension: assignment_title {
    type: string
    sql: ${TABLE}.assignment_title ;;
    description: "The title of the assignment"
  }

  dimension: assignment_description {
    type: string
    sql: ${TABLE}.assignment_description ;;
    description: "A full description of the assignment, detailing what needs to be done"
  }

  dimension: target_page {
    type: string
    sql: ${TABLE}.target_page ;;
    description: "The page the assignment will lead the user to"
  }

  dimension: assignment_status {
    type: string
    sql: ${TABLE}.assignment_status ;;
    description: "The current status of the task"
  }

  dimension: created_by {
    type: number
    sql: ${TABLE}.created_by ;;
    description: "Identifier of who created the task"
  }

  dimension: is_reminder_sent {
    type: yesno
    sql: ${TABLE}.reminder_sent ;;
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

  dimension_group: completed_at {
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
    sql: ${TABLE}.completed_at ;;
    description: "Timestamp of when the task was completed"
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
    intervals: [week, year]
    sql_start: ${TABLE}.created_at ;;
    sql_end: CASE WHEN ${TABLE}.assignment_status = 'COMPLETED' THEN ${TABLE}.updated_at ELSE NULL END ;;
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
