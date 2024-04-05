view: dim_signup_and_onboarding_steps_organizations {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.dim_signup_and_onboarding_steps_organizations
    -- if prod -- analytics.dbt_product.dim_signup_and_onboarding_steps_organizations
    ;;

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: profile_type {
    type: string
    sql: ${TABLE}."PROFILE_TYPE" ;;
  }

  dimension: current_step {
    type: string
    sql: ${TABLE}."CURRENT_STEP" ;;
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

  dimension: previous_step {
    type: string
    sql: ${TABLE}."PREVIOUS_STEP" ;;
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

  dimension: groups_minutes_spent_on_each_step {
    type: string
    sql: ${TABLE}."GROUPS_MINUTES_SPENT_ON_EACH_STEP" ;;
  }

  dimension: groups_minutes_spent_on_each_step_number {
    type: number
    sql: ${TABLE}."GROUPS_MINUTES_SPENT_ON_EACH_STEP_NUMBER" ;;
  }

  dimension: seconds_spent_at_each_step {
    type: number
    sql: ${TABLE}."SECONDS_SPENT_AT_EACH_STEP" ;;
  }

  dimension: minutes_spent_at_each_step {
    type: number
    sql: ${TABLE}."MINUTES_SPENT_AT_EACH_STEP" ;;
  }

  dimension: signup_or_onboarding_step {
    type: string
    sql: ${TABLE}."SIGNUP_OR_ONBOARDING_STEP" ;;
  }

  dimension: total_time_spent_on_all_steps {
    type: number
    sql: ${TABLE}."TOTAL_TIME_SPENT_ON_ALL_STEPS" ;;
  }



##### MEASURES #####


  measure: count {
    type: count
    drill_fields: []
  }

  measure: avg_minutes_spent_at_each_step {
    type: average
    value_format: "0"
    sql: ${TABLE}."MINUTES_SPENT_AT_EACH_STEP";;
  }

  measure: total_minutes_spent_in_the_funnel {
    type: sum
    value_format: "0"
    sql: ${total_time_spent_on_all_steps};;
  }

  measure: avg_minutes_spent_in_the_funnel {
    type: number
    value_format: "0"
    sql: (sum(${TABLE}."MINUTES_SPENT_AT_EACH_STEP")/count(distinct ${organization_id}));;
  }

  measure: Total_organizations{
    type: count_distinct
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  measure: organizations_completed_signup{
    type: count_distinct
    sql: case when ${TABLE}."CURRENT_STEP" = 'PROFILE_COMPLETED' then ${TABLE}."ORGANIZATION_ID" end ;;
  }

  measure: organizations_completed_onboarding{
    type: count_distinct
    sql: case when ${TABLE}."CURRENT_STEP" = 'ONBOARDING_COMPLETED' then ${TABLE}."ORGANIZATION_ID" end ;;
  }

  measure: organizations_completed_onboarding_ratio{
    type: number
    value_format: "0.0%"
    sql: ${organizations_completed_onboarding} / ${Total_organizations} ;;
  }

  measure: organizations_completed_signup_ratio{
    type: number
    value_format: "0.0%"
    sql: ${organizations_completed_signup} / ${Total_organizations} ;;
  }
}
