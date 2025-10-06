view: dim_signup_and_onboarding_contract_steps {
  sql_table_name:
   -- if dev -- dev_analytics.onboarding.dim_signup_and_onboarding_contract_steps
   -- if prod -- analytics.onboarding.dim_signup_and_onboarding_contract_steps
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:01/17/25;;
## Updated date:01/17/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: onboarding_step_id {
    type: string
    sql: ${TABLE}.onboarding_step_id ;;
    primary_key: yes
    description: "unique id for the record"
  }

  dimension: contract_oid {
    type: string
    sql: ${TABLE}.contract_oid ;;
    description: "Hashed ID for the contract, used on Deel Platform.Unique identifier of the contract and FK to other tables."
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

  dimension: is_dismissible {
    type: yesno
    sql: ${TABLE}.is_dismissible ;;
    description: "Boolean for the step not being mandatory to complete"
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

  dimension_group: contract_created_at {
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
    sql: ${TABLE}.contract_created_at ;;
    description: "Timestamp of contract creation"
  }

  dimension: profile_type {
    type: string
    sql: ${TABLE}.profile_type ;;
    description: "Profile type of the record"
  }

  dimension: previous_step {
    type: string
    sql: ${TABLE}.previous_step ;;
    description: "What was the previous step"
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
    description: "Timestamp for previous step completion"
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

}
