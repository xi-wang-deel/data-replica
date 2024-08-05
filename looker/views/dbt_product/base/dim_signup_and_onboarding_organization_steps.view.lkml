view: dim_signup_and_onboarding_organization_steps {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_product.dim_signup_and_onboarding_organization_steps
   -- if prod -- analytics.dbt_product.dim_signup_and_onboarding_organization_steps
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:06/18/24;;
## Updated date:06/18/24;;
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
    sql: ${TABLE}.onboarding_step_id ;;
    description: "Primary key for the onboarding step"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Unique key"
  }

  dimension: current_step {
    type: string
    sql: ${TABLE}.current_step ;;
    description: "Indicates the current step in the onboarding process"
  }

  dimension: cs_customer_tier {
    type: string
    sql: ${TABLE}.cs_customer_tier ;;
    description: "Tier value captured in the sfdc.CS_Customer_Tier__c field"
  }

  dimension: checklist_type {
    type: string
    sql: ${TABLE}.checklist_type ;;
    description: "Type of the checklist associated with the onboarding step"
  }

  dimension: is_new_deel_hr_onboarding {
    type: yesno
    sql: ${TABLE}.is_new_deel_hr_onboarding ;;
    description: "Boolean for user completed Deel HR activation step using the new framework"
  }

  dimension: is_new_setup_basics_onboarding {
    type: yesno
    sql: ${TABLE}.is_new_setup_basics_onboarding ;;
    description: "Boolean for user completed onboarding step using the new framework"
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
    description: "The profile type - organization"
  }

  dimension: previous_step {
    type: string
    sql: ${TABLE}.previous_step ;;
    description: "The previous step in the onboarding process"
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
    description: "Timestamp of when the previous step was completed"
  }

  dimension: seconds_spent_at_each_step {
    type: number
    sql: ${TABLE}.seconds_spent_at_each_step ;;
    description: "Seconds spent at each step"
  }

  dimension: minutes_spent_at_each_step {
    type: number
    sql: ${TABLE}.minutes_spent_at_each_step ;;
    description: "Minutes spent at each step"
  }

  dimension: total_time_spent_on_all_steps {
    type: number
    sql: ${TABLE}.total_time_spent_on_all_steps ;;
    description: "Total time spent on all steps in seconds (per organization)"
  }

  dimension: groups_minutes_spent_on_each_step {
    type: string
    sql: ${TABLE}.groups_minutes_spent_on_each_step ;;
    description: "Time spent at each step grouped by duration categories"
  }

  dimension: groups_minutes_spent_on_each_step_number {
    type: number
    sql: ${TABLE}.groups_minutes_spent_on_each_step_number ;;
    description: "Numeric representation of the time spent at each step grouped by duration categories"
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
