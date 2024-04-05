view: onboarding_kyc_status {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product.onboarding_kyc_status
    -- if prod -- analytics.dbt_product.onboarding_kyc_status
    ;;

  dimension: signup_profile_id {
    primary_key: yes
    type: number
    sql: ${TABLE}."SIGNUP_PROFILE_ID" ;;
  }

  dimension: profile_type {
    type: string
    sql: ${TABLE}."PROFILE_TYPE" ;;
  }

  dimension: filter_30_days {
    type: string
    sql: ${TABLE}."FILTER_30_DAYS" ;;
  }

  dimension: final_kyc_status {
    type: string
    sql: ${TABLE}."FINAL_KYC_STATUS" ;;
  }

  dimension: final_manual_verification_status {
    type: string
    sql: ${TABLE}."FINAL_MANUAL_VERIFICATION_STATUS" ;;
  }

  dimension: final_veriff_status {
    type: string
    sql: ${TABLE}."FINAL_VERIFF_STATUS" ;;
  }

  dimension_group: manual_verification_screening {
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
    sql: CAST(${TABLE}."MANUAL_VERIFICATION_SCREENING_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: manual_verification_status {
    type: string
    sql: ${TABLE}."MANUAL_VERIFICATION_STATUS" ;;
  }

  dimension: manual_verification_time_from_signup {
    type: string
    sql: ${TABLE}."MANUAL_VERIFICATION_TIME_FROM_SIGNUP" ;;
  }

  dimension: pending_verification_time_from_signup {
    type: string
    sql: ${TABLE}."PENDING_VERIFICATION_TIME_FROM_SIGNUP" ;;
  }

  dimension_group: signup_completed {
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
    sql: CAST(${TABLE}."SIGNUP_COMPLETED_TIMESTAMP" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: veriff_screening_screening {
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
    sql: CAST(${TABLE}."VERIFF_SCREENING_SCREENING_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension: veriff_screening_status {
    type: string
    sql: ${TABLE}."VERIFF_SCREENING_STATUS" ;;
  }

  dimension: veriff_verification_time_from_signup {
    type: string
    sql: ${TABLE}."VERIFF_VERIFICATION_TIME_FROM_SIGNUP" ;;
  }

  dimension: verification_profile_id {
    type: number
    sql: ${TABLE}."VERIFICATION_PROFILE_ID" ;;
  }


##### MEASURES #####


  measure: count {
    type: count
    drill_fields: []
  }
}
