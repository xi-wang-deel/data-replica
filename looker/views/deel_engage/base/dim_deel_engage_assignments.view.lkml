view: dim_deel_engage_assignments {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_assignments
   -- if prod -- analytics.engage.dim_deel_engage_assignments
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NANA_ABRAMPAH' ;;
## Created date:12/13/24;;
## Updated date:12/13/24;;
## Description:'';;

# ############
# #---SETS---#
# ############

#{
  set: detail {
    fields: [
        assignment_id,
        assignable_type,
        assigned_by_company_user_id,
        created_at_date,
        updated_at_date
    ]
  }


#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: assignment_id {
    type: number
    sql: ${TABLE}.assignment_id ;;
    description: "The unique key"
  }

  dimension: assignable_id {
    type: number
    sql: ${TABLE}.assignable_id ;;
    description: "A unique identifier for the assignable item"
  }

  dimension: company_user_id {
    type: number
    sql: ${TABLE}.company_user_id ;;
    description: "The ID of the company user to whom the assignment is given"
  }

  dimension: cohort_id {
    type: number
    sql: ${TABLE}.cohort_id ;;
    description: "The ID of the cohort to which the assignment belongs"
  }

  dimension: assigned_by_company_user_id {
    type: number
    sql: ${TABLE}.assigned_by_company_user_id ;;
    description: "The ID of the company user who assigned the item"
  }

  dimension: created_by_repetition_schedule_id {
    type: number
    sql: ${TABLE}.created_by_repetition_schedule_id ;;
    description: "The ID of the repetition schedule that created the assignment."
  }

  dimension: assignment_schedule_id {
    type: number
    sql: ${TABLE}.assignment_schedule_id ;;
    description: "The ID of the schedule associated with the assignment"
  }

  dimension: assignable_type {
    type: string
    sql: ${TABLE}.assignable_type ;;
    description: "The type of the assignable item"
  }

  dimension: repeat_due_date_reminder_unit_slug {
    type: string
    sql: ${TABLE}.repeat_due_date_reminder_unit_slug ;;
    description: "The unit of time for repeating the due date reminder"
  }

  dimension: repeat_due_date_reminder_in_unit {
    type: number
    sql: ${TABLE}.repeat_due_date_reminder_in_unit ;;
    description: "The number of units for repeating the due date reminder"
  }

  dimension: created_by_assignment_automation_id {
    type: number
    sql: ${TABLE}.created_by_assignment_automation_id ;;
    description: "The ID of the automation that created the assignment"
  }

  dimension: is_self_assignment {
    type: yesno
    sql: ${TABLE}.is_self_assignment ;;
    description: "A boolean flag indicating whether the assignment is self-assigned"
  }

  dimension: should_send_due_date_reminder {
    type: yesno
    sql: ${TABLE}.should_send_due_date_reminder ;;
    description: "A boolean flag indicating whether a due date reminder should be sent"
  }

  dimension_group: deactivated_at {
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
    sql: ${TABLE}.deactivated_at ;;
    description: "The timestamp when the assignment was deactivated"
  }

  dimension_group: due_at {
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
    sql: ${TABLE}.due_at ;;
    description: "The timestamp when the assignment is due"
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
    description: "The timestamp when the assignment was created"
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
    description: "The timestamp when the assignment was last updated"
  }

  dimension_group: expires_at {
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
    sql: ${TABLE}.expires_at ;;
    description: "The timestamp when the assignment expires"
  }

##################
#---MEASURES---#
##################

  measure: count_assignment_id {
    type: count_distinct
    sql: ${TABLE}.assignment_id ;;
    description: "The unique key"
  }

#}

}
