view: dim_deel_engage_assignment_automations {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_assignment_automations
   -- if prod -- analytics.engage.dim_deel_engage_assignment_automations
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NANA_ABRAMPAH' ;;
## Created date:12/05/24;;
## Updated date:12/05/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: assignment_automation_id {
    type: number
    sql: ${TABLE}.assignment_automation_id ;;
    description: "Unique identifier for the assignment automation"
  }

  dimension: assignment_automatable_id {
    type: number
    sql: ${TABLE}.assignment_automatable_id ;;
    description: "ID of the entity that can be automatically assigned"
  }

  dimension: automation_trigger_id {
    type: number
    sql: ${TABLE}.automation_trigger_id ;;
    description: "ID of the trigger that initiates the automation"
  }

  dimension: created_by_company_user_id {
    type: number
    sql: ${TABLE}.created_by_company_user_id ;;
    description: "ID of the company user who created the automation"
  }

  dimension: assignment_automatable_type {
    type: string
    sql: ${TABLE}.assignment_automatable_type ;;
    description: "Type of entity that can be automatically assigned"
  }

  dimension: is_active {
    type: yesno
    sql: ${TABLE}.is_active ;;
    description: "Indicates if the automation is active"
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
    description: "When the automation was created"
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
    description: "Most recent update to the automation"
  }

  dimension_group: deleted_at {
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
    sql: ${TABLE}.deleted_at ;;
    description: "When the automation was deleted, if applicable"
  }

##################
#---MEASURES---#
##################

  measure: count_assignment_automation {
    type: count_distinct
    sql: ${TABLE}.assignment_automation_id ;;
    description: "count of assignment automations"
  }

  measure: count_assignment_automatable {
    type: count_distinct
    sql: ${TABLE}.assignment_automatable_id ;;
    description: "count of assignment automable"
  }

  measure: count_automation_trigger {
    type: count_distinct
    sql: ${TABLE}.automation_trigger_id ;;
    description: "count of automation triggers"
  }

#}

}
