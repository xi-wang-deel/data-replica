view: dim_signup_and_onboarding_entity_steps {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_product.dim_signup_and_onboarding_entity_steps
   -- if prod -- analytics.dbt_product.dim_signup_and_onboarding_entity_steps
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:06/25/24;;
## Updated date:06/25/24;;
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

  dimension: onboarding_step_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.onboarding_step_id ;;
    description: "Primary Key of the onboarding step"
  }

  dimension: entity_id {
    type: number
    sql: ${TABLE}.legal_entity_id ;;
    description: "Entity id"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Unique key"
  }

  dimension: is_new_gp_onboarding {
    type: yesno
    sql: ${TABLE}.is_new_gp_onboarding ;;
    description: "Boolean for user completed GP activation step using the new framework"
  }

  dimension: current_step {
    type: string
    sql: ${TABLE}.current_step ;;
    description: "Indicates the current step in the onboarding process"
  }

  dimension: checklist_type {
    type: string
    sql: ${TABLE}.checklist_type ;;
    description: "Type of the checklist associated with the onboarding step"
  }

  dimension_group: current_step_completed_at {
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
    sql: ${TABLE}.current_step_completed_at ;;
    description: "Timestamp of when the current step was completed"
  }

  dimension_group: entity_created_at {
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
    sql: ${TABLE}.entity_created_at ;;
    description: "Timestamp of when the entity was created"
  }

  dimension_group: organization_created_at {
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
    sql: ${TABLE}.organization_created_at ;;
    description: "Timestamp of when the organization was created"
  }

  dimension: profile_type {
    type: string
    sql: ${TABLE}.profile_type ;;
    description: "what type of profile is the granularity of the row"
  }

  dimension: previous_step {
    type: string
    sql: ${TABLE}.previous_step ;;
    description: "what was the previous step"
  }

  dimension_group: previous_step_completed_at {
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
    sql: ${TABLE}.previous_step_completed_at ;;
    description: "timestamp for previous step completion"
  }

  dimension: seconds_spent_at_each_step {
    type: number
    sql: ${TABLE}.seconds_spent_at_each_step ;;
    description: "Number of seconds that it took the client to complete the step"
  }

  dimension: minutes_spent_at_each_step {
    type: number
    sql: ${TABLE}.minutes_spent_at_each_step ;;
    description: "Number of minutes that it took the client to complete the step"
  }

  dimension: total_time_spent_on_all_steps {
    type: number
    sql: ${TABLE}.total_time_spent_on_all_steps ;;
    description: "Rolling sum of minutes that it took the client to complete the steps"
  }

  dimension: groups_minutes_spent_on_each_step {
    type: string
    sql: ${TABLE}.groups_minutes_spent_on_each_step ;;
    description: "Binned minutes to complete the step"
  }

  dimension: groups_minutes_spent_on_each_step_number {
    type: number
    sql: ${TABLE}.groups_minutes_spent_on_each_step_number ;;
    description: "Binned minutes to complete the step"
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
