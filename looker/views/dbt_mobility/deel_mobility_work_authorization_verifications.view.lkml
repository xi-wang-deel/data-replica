view: deel_mobility_work_authorization_verifications {
  sql_table_name: "DBT_MOBILITY"."DEEL_MOBILITY_WORK_AUTHORIZATION_VERIFICATIONS"
    ;;
  drill_fields: [id]

  dimension: id {
    primary_key: yes
    type: string
    sql: ${TABLE}."ID" ;;
  }

  dimension: agent_profile_id {
    type: string
    sql: ${TABLE}."AGENT_PROFILE_ID" ;;
  }

  dimension: applicant_full_name {
    type: string
    sql: ${TABLE}."APPLICANT_FULL_NAME" ;;
  }

  dimension: applicant_nationality {
    type: string
    sql: ${TABLE}."APPLICANT_NATIONALITY" ;;
  }

  dimension: applicant_profile_id {
    type: number
    sql: ${TABLE}."APPLICANT_PROFILE_ID" ;;
  }

  dimension: applicant_profile_type {
    type: string
    sql: ${TABLE}."APPLICANT_PROFILE_TYPE" ;;
  }

  dimension: applicant_residence_country {
    type: string
    sql: ${TABLE}."APPLICANT_RESIDENCE_COUNTRY" ;;
  }

  dimension: company_name {
    type: string
    sql: ${TABLE}."COMPANY_NAME" ;;
  }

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

  dimension: customer_success_profile_id {
    type: string
    sql: ${TABLE}."CUSTOMER_SUCCESS_PROFILE_ID" ;;
  }

  dimension: employee_experience_profile_id {
    type: string
    sql: ${TABLE}."EMPLOYEE_EXPERIENCE_PROFILE_ID" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension_group: updated {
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
    sql: ${TABLE}."UPDATED_AT" ;;
  }

  dimension: hours_to_process_wav {
    type: number
    sql: ${TABLE}."HOURS_TO_PROCESS_WAV" ;;
  }

  dimension_group:  wav_decision {
    type: time
    timeframes: [
      raw,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}."WAV_DECISION_DATE" ;;
  }

############### MEASURES ################


  measure: count {
    type: count
    drill_fields: [wav_drill_set*]
  }

  measure: avg_hours_to_process_wav {
    type: average
    sql: ${hours_to_process_wav} ;;
    drill_fields: [wav_drill_set*]
  }

  ############### MEASURES ################
  set: wav_drill_set {
    fields: [id, company_name, applicant_full_name, applicant_nationality, applicant_profile_id, wav_decision_date, hours_to_process_wav]
  }

}
