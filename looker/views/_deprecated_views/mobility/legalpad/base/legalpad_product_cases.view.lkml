view: legalpad_product_cases {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product_legalpad.legalpad_product_cases
    -- if prod -- analytics.dbt_product_legalpad.legalpad_product_cases
    ;;

##########################################################
#### IDs #################################################
##########################################################

  dimension: case_id {
    type: string
    sql: ${TABLE}."CASE_ID" ;;
  }

  dimension: user_id {
    type: number
    sql: ${TABLE}."USER_ID" ;;
  }

  dimension: attorney_id {
    type: number
    sql: ${TABLE}."ATTORNEY_ID" ;;
  }

  dimension: form_id {
    type: number
    sql: ${TABLE}."FORM_ID" ;;
  }

  dimension: im_spec_id {
    type: number
    sql: ${TABLE}."IM_SPEC_ID" ;;
  }

  dimension: migrated_case_id {
    type: string
    sql: ${TABLE}."MIGRATED_CASE_ID" ;;
  }

  dimension: petitioner_id {
    type: number
    sql: ${TABLE}."PETITIONER_ID" ;;
  }

  dimension: questionnaire_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."QUESTIONNAIRE_ID" ;;
  }

##########################################################
#### Dates ###############################################
##########################################################

  dimension_group: case_last_updated {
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
    sql: CAST(${TABLE}."CASE_LAST_UPDATED_AT" AS TIMESTAMP_NTZ) ;;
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
    sql: CAST(${TABLE}."CREATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: date_joined {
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
    sql: CAST(${TABLE}."DATE_JOINED" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: last_log_in {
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
    sql: CAST(${TABLE}."LAST_LOG_IN" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: state_last_updated {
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
    sql: CAST(${TABLE}."STATE_LAST_UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: updated_at {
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
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: user_last_updated {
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
    sql: CAST(${TABLE}."USER_LAST_UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  dimension_group: deleted {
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
    sql: CAST(${TABLE}."DELETED_AT" AS TIMESTAMP_NTZ) ;;
  }

##########################################################
#### Other Dimensions ####################################
##########################################################

  dimension: case_owner_name {
    type: string
    sql: ${TABLE}."CASE_OWNER_NAME" ;;
  }

  dimension: user_first_name {
    type: string
    sql: ${TABLE}."USER_FIRST_NAME" ;;
  }

  dimension: user_last_name {
    type: string
    sql: ${TABLE}."USER_LAST_NAME" ;;
  }

  dimension: user_full_name {
    type: string
    sql: ${TABLE}."USER_FULL_NAME" ;;
  }

  dimension: email {
    type: string
    sql: ${TABLE}."EMAIL" ;;
  }

  dimension: phone_number {
    type: string
    sql: ${TABLE}."PHONE_NUMBER" ;;
  }

  dimension: user_state {
    type: string
    sql: ${TABLE}."USER_STATE" ;;
  }

  dimension: user_type {
    type: string
    sql: ${TABLE}."USER_TYPE" ;;
  }

  dimension: visa_type {
    type: string
    sql: ${TABLE}."VISA_TYPE" ;;
  }

  dimension: is_migrated {
    type: yesno
    sql: ${TABLE}."IS_MIGRATED" ;;
  }

  dimension: questionnaire_state {
    type: string
    sql: ${TABLE}."QUESTIONNAIRE_STATE" ;;
  }

  dimension: questionnaire_status {
    type: string
    sql: ${TABLE}."QUESTIONNAIRE_STATUS" ;;
  }

  dimension: app2_case_url {
    type: string
    sql: ${TABLE}."APP2_CASE_URL" ;;
  }


##########################################################
#### Measures ############################################
##########################################################


  measure: count {
    type: count
    drill_fields: [drill_set*]
  }


##########################################################
#### Drill Set ###########################################
##########################################################

set: drill_set {
  fields: [
    case_owner_name,
    user_full_name,
    visa_type,
    date_joined_date,
    last_log_in_date
  ]
}
}
