view: dim_signup_and_onboarding_steps {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.dim_signup_and_onboarding_profile_steps
    -- if prod -- analytics.dbt_product.dim_signup_and_onboarding_profile_steps
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:01/16/24;;
## Updated date:01/16/24;;
## Description:'Table that contains all the signup/onboarding steps a user has gone through and how long it took';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [profile_id,
            profile_type,
            current_step,
            current_step_completed_datetime_raw,
            previous_step_completed_datetime_raw
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: profile_step_id {
    type: string
    sql: ${TABLE}.profile_step_id ;;
    primary_key: yes
    description: "unique key"
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}.profile_id ;;
    description: "profile id of the user signing up"
  }

  dimension: profile_type {
    type: string
    sql: ${TABLE}.profile_type ;;
    description: "profile type of the profile"
  }

  dimension: current_step {
    type: string
    sql: ${TABLE}.current_step ;;
    description: "current step onboarding step"
  }

  dimension_group: current_step_completed_datetime {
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
    description: "what time was the step completed at"
  }

  dimension: previous_step {
    type: string
    sql: ${TABLE}.previous_step ;;
    description: "which was the previous step to the current one"
  }

  dimension: signup_or_onboarding_step {
    type: string
    sql: ${TABLE}.signup_or_onboarding_step ;;
    description: "if the step belongs to the signup or onboarding funnel"
  }

  dimension_group: previous_step_completed_datetime {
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
    description: "what time was the previous step completed at"
  }

  dimension: minutes_spent_at_each_step {
    type: number
    sql: ${TABLE}.minutes_spent_at_each_step ;;
    description: "difference in minutes between the last completed step and the current step"
  }

  dimension: groups_minutes_spent_on_each_step {
    type: string
    sql: ${TABLE}.groups_minutes_spent_on_each_step ;;
    description: "Categorizes the time spent at each step into time range groups, such as '<10m' for less than 10 minutes, '10m-20m' for 10 to 20 minutes, up to '7d<' for more than 7 days"
  }

  dimension: groups_minutes_spent_on_each_step_number {
    type: number
    sql: ${TABLE}.groups_minutes_spent_on_each_step_number ;;
    description: "Assigns a numerical value to each time range group defined in groups_minutes_spent_on_each_step, where '<10m' is 1, '10m-20m' is 2, and so on, up to '7d<' which is assigned 14"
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
