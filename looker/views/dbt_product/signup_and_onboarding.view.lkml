view: signup_and_onboarding {
  sql_table_name: "DBT_PRODUCT"."SIGNUP_AND_ONBOARDING"
    ;;

  dimension_group: created {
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
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension: current_onboarding_step {
    type: string
    sql: ${TABLE}."CURRENT_ONBOARDING_STEP" ;;
  }

  dimension_group: current_onboarding_step {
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
    sql: CAST(${TABLE}."CURRENT_ONBOARDING_STEP_DATE" AS TIMESTAMP_NTZ) ;;
  }

  dimension: is_activation_completed {
    type: yesno
    sql: ${TABLE}."IS_ACTIVATION_COMPLETED" ;;
  }

  dimension: is_signup_completed {
    type: yesno
    sql: ${TABLE}."IS_SIGNUP_COMPLETED" ;;
  }

  dimension: profile_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: profile_type {
    type: string
    sql: ${TABLE}."PROFILE_TYPE" ;;
  }

  dimension_group: first_received_payment_at {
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
    sql: ${TABLE}."FIRST_RECEIVED_PAYMENT_AT" ;;
  }

  dimension_group: first_contract_effective_date {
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
    sql: ${TABLE}."FIRST_CONTRACT_EFFECTIVE_DATE" ;;
  }

  dimension_group: first_contract_client_signed_at {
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
    sql: ${TABLE}."FIRST_CONTRACT_CLIENT_SIGNED_AT" ;;
  }

  dimension_group: first_contract_contractor_signed_at {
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
    sql: ${TABLE}."FIRST_CONTRACT_CONTRACTOR_SIGNED_AT" ;;
  }

  dimension_group: first_contract_created_at {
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
    sql: ${TABLE}."FIRST_CONTRACT_CREATED_AT" ;;
  }


  dimension_group: first_contract_updated_at {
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
    sql: ${TABLE}."FIRST_CONTRACT_UPDATED_AT" ;;
  }

  dimension: first_contract_status {
    type: string
    sql: ${TABLE}."FIRST_CONTRACT_STATUS" ;;
  }

  dimension: minutes_from_sign_up_start_to_contractor_signed {
    type: number
    sql: ${TABLE}."MINUTES_FROM_SIGN_UP_START_TO_CONTRACTOR_SIGNED" ;;
  }

  dimension: minutes_from_sign_up_end_to_contractor_signed {
    type: number
    sql: ${TABLE}."MINUTES_FROM_SIGN_UP_END_TO_CONTRACTOR_SIGNED" ;;
  }

  dimension: minutes_from_sign_up_start_to_first_invoice {
    type: number
    sql: ${TABLE}."MINUTES_FROM_SIGN_UP_START_TO_FIRST_INVOICE" ;;
  }

  dimension: minutes_from_sign_up_end_to_first_invoice {
    type: number
    sql: ${TABLE}."MINUTES_FROM_SIGN_UP_END_TO_FIRST_INVOICE" ;;
  }


######## CUSTOM DIMENSIONS #########


  dimension: months_since_signup_created_till_contractor_signed {
    group_label: "Cohort Dimensions"
    type: number
    sql: datediff(month, ${created_date},${first_contract_contractor_signed_at_date});;
  }


######## MEASURES #########


  measure: total_profiles {
    type: count_distinct
    sql: ${profile_id} ;;
    drill_fields: []
  }

  measure: profiles_signups_completed {
    type: count_distinct
    sql:
      case
        when is_signup_completed = true
          then ${profile_id} end;;
    drill_fields: []
  }

  measure: profiles_activated {
    type: count_distinct
    sql:
      case
      when is_activation_completed = true
        then ${profile_id} end;;
    drill_fields: []
  }


######## CUSTOM MEASURES #########


  measure: signup_rate {
    type: number
    description: "Percent of users who completed signup out of those who started the signup process"
    value_format_name: percent_2
    sql: ${profiles_signups_completed}/NULLIF(${total_profiles},0) ;;
  }

  measure: activation_rate {
    type: number
    description: "Percent of users who paid/got paid out of those who completed a signup process"
    value_format_name: percent_2
    sql: ${profiles_activated}/NULLIF(${profiles_signups_completed},0) ;;
  }

  measure: signup_and_activation_rate {
    type: number
    description: "Percent of users who paid/got paid out of those who started a signup process"
    value_format_name: percent_2
    sql: ${profiles_activated}/NULLIF(${total_profiles},0) ;;
  }
}
