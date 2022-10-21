view: dim_signup_and_onboarding_steps {
  sql_table_name: "DBT_PRODUCT"."DIM_SIGNUP_AND_ONBOARDING_STEPS"
    ;;

  dimension: profile_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: profile_type {
    type: string
    sql: ${TABLE}."PROFILE_TYPE" ;;
  }


  dimension: type {
    type: string
    sql: ${TABLE}."TYPE" ;;
  }


  dimension: current_step {
    type: string
    sql: ${TABLE}."CURRENT_STEP" ;;
  }

  dimension: previous_step {
    type: string
    sql: ${TABLE}."PREVIOUS_STEP" ;;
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
    sql: CAST(${TABLE}."CURRENT_STEP_COMPLETED_DATETIME" AS TIMESTAMP_NTZ) ;;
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
    sql: CAST(${TABLE}."PREVIOUS_STEP_COMPLETED_DATETIME" AS TIMESTAMP_NTZ) ;;
  }

  dimension: funnel_steps_number {
    type: number
    sql: ${TABLE}."FUNNEL_STEPS_NUMBER" ;;
  }

  dimension: signup_or_onboarding_step {
    type: string
    sql: ${TABLE}."SIGNUP_OR_ONBOARDING_STEP" ;;
  }

  dimension: time_spent_on_each_step_minutes {
    type: number
    sql: ${TABLE}."SECONDS_SPENT_AT_EACH_STEP" / 60 ;;
  }

  dimension: total_time_spent_on_all_steps {
    type: number
    sql: ${TABLE}."TOTAL_TIME_SPENT_ON_ALL_STEPS" / 60 ;;
  }

  dimension: groups_minutes_spent_on_each_step {
    type: string
    sql: ${TABLE}."GROUPS_MINUTES_SPENT_ON_EACH_STEP" ;;
  }

  dimension: groups_minutes_spent_on_each_step_number {
    type: number
    sql: ${TABLE}."GROUPS_MINUTES_SPENT_ON_EACH_STEP_NUMBER" ;;
  }
########### MEASURES ###########


  measure: count {
    type: count
    drill_fields: []
  }

  measure: avg_minutes_spent_at_each_step {
    type: average
    value_format: "0"
    sql: ifnull(${TABLE}."SECONDS_SPENT_AT_EACH_STEP" / 60,0);;
  }

  measure: total_minutes_spent_in_the_funnel {
    type: sum
    value_format: "0"
    sql: total_time_spent_on_all_steps;;
  }

  measure: avg_minutes_spent_in_the_funnel {
    type: number
    value_format: "0"
    sql: ifnull((sum(${TABLE}."SECONDS_SPENT_AT_EACH_STEP")/count(distinct ${profile_id}))/60,0);;
  }

  measure: Total_profiles{
    type: count_distinct
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  measure: profiles_completed_signup{
    type: count_distinct
    sql: case when ${TABLE}."CURRENT_STEP" = 'PROFILE_COMPLETED' then ${TABLE}."PROFILE_ID" end ;;
  }

  measure: profiles_completed_onboarding{
    type: count_distinct
    sql: case when ${TABLE}."CURRENT_STEP" = 'ONBOARDING_COMPLETED' then ${TABLE}."PROFILE_ID" end ;;
  }

  measure: profiles_completed_onboarding_ratio{
    type: number
    value_format: "0.0%"
    sql: ${profiles_completed_onboarding} / ${Total_profiles} ;;
  }

  measure: profiles_completed_signup_ratio{
    type: number
    value_format: "0.0%"
    sql: ${profiles_completed_signup} / ${Total_profiles} ;;
  }

}
