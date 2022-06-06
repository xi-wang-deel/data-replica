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
    sql: iff(datediff(month, ${created_date},${first_contract_contractor_signed_at_date})<0,0,datediff(month, ${created_date},${first_contract_contractor_signed_at_date}));;
  }

  dimension: time_passed_since_signup_created_till_contractor_signed {
   # group_label: "Cohort Dimensions"
    type: string
    sql:
      case
        when minutes_from_sign_up_start_to_contractor_signed < 0 then 'a <0'
        when minutes_from_sign_up_start_to_contractor_signed >= 0 and minutes_from_sign_up_start_to_contractor_signed <= 60 then 'b 0-1h'
        when minutes_from_sign_up_start_to_contractor_signed > 60 and minutes_from_sign_up_start_to_contractor_signed <= 1440 then 'c 1h-1d'
        when minutes_from_sign_up_start_to_contractor_signed > 1440 and minutes_from_sign_up_start_to_contractor_signed <= 2880 then 'd 1d-2d'
        when minutes_from_sign_up_start_to_contractor_signed > 2880 and minutes_from_sign_up_start_to_contractor_signed <= 4320 then 'e 2d-3d'
        when minutes_from_sign_up_start_to_contractor_signed > 4320 and minutes_from_sign_up_start_to_contractor_signed <= 5760 then 'f 3d-4d'
        when minutes_from_sign_up_start_to_contractor_signed > 5760 and minutes_from_sign_up_start_to_contractor_signed <= 7200 then 'g 4d-5d'
        when minutes_from_sign_up_start_to_contractor_signed > 7200 and minutes_from_sign_up_start_to_contractor_signed <= 8640 then 'h 5d-6d'
        when minutes_from_sign_up_start_to_contractor_signed > 8640 and minutes_from_sign_up_start_to_contractor_signed <= 10080 then 'i 6d-7d'
        when minutes_from_sign_up_start_to_contractor_signed > 10080 and minutes_from_sign_up_start_to_contractor_signed <= 20160 then 'j 7d-14d'
        when minutes_from_sign_up_start_to_contractor_signed > 20160 and minutes_from_sign_up_start_to_contractor_signed <= 43200 then 'k 14d-30d'
        when minutes_from_sign_up_start_to_contractor_signed > 43200 and minutes_from_sign_up_start_to_contractor_signed <= 86400 then 'l 30d-60d'
        when minutes_from_sign_up_start_to_contractor_signed > 86400 and minutes_from_sign_up_start_to_contractor_signed <= 129600 then 'm 60d-90d'
        else 'n >90d'
      end;;

  }

######## MEASURES #########

  measure: count {
    type: count
  }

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

  measure: profiles_contractor_countersigned {
    type: count_distinct
    sql:
      case
      when first_contract_contractor_signed_at IS NOT NULL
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
