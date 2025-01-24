view: legalpad_product_full_user_questionnaires {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_product_legalpad.legalpad_product_full_user_questionnaires
    -- if prod -- analytics.dbt_product_legalpad.legalpad_product_full_user_questionnaires
    ;;

###### IDs

  dimension: answer_id {
    type: number
    primary_key: yes
    sql: ${TABLE}."ANSWER_ID" ;;
  }

  dimension: case_id {
    type: string
    sql: ${TABLE}."CASE_ID" ;;
  }

  dimension: form_id {
    type: number
    sql: ${TABLE}."FORM_ID" ;;
  }

  dimension: petitioner_id {
    type: number
    sql: ${TABLE}."PETITIONER_ID" ;;
  }

  dimension: question_id {
    type: number
    sql: ${TABLE}."QUESTION_ID" ;;
  }

  dimension: section_id {
    type: number
    sql: ${TABLE}."SECTION_ID" ;;
  }

  dimension: user_id {
    type: number
    sql: ${TABLE}."USER_ID" ;;
  }

  dimension: parent_id {
    type: number
    sql: ${TABLE}."PARENT_ID" ;;
  }

  dimension: questionnaire_id {
    type: number
    sql: ${TABLE}."QUESTIONNAIRE_ID" ;;
  }

  ### Dates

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
    sql: CAST(${TABLE}."UPDATED_AT" AS TIMESTAMP_NTZ) ;;
  }

  ### Other Dimensions

  dimension: field_name {
    type: string
    sql: ${TABLE}."FIELD_NAME" ;;
  }

  dimension: field_placeholder {
    type: string
    sql: ${TABLE}."FIELD_PLACEHOLDER" ;;
  }

  dimension: field_type {
    type: string
    sql: ${TABLE}."FIELD_TYPE" ;;
  }

  dimension: field_value {
    type: string
    sql: ${TABLE}."FIELD_VALUE" ;;
  }

  dimension: group_name {
    type: string
    sql: ${TABLE}."GROUP_NAME" ;;
  }

  dimension: is_empty_field_value {
    type: yesno
    sql: ${TABLE}."IS_EMPTY_FIELD_VALUE" ;;
  }

  dimension: is_required {
    type: yesno
    sql: ${TABLE}."IS_REQUIRED" ;;
  }

  dimension: iteration_key {
    type: string
    sql: ${TABLE}."ITERATION_KEY" ;;
  }

  dimension: section_name {
    type: string
    sql: ${TABLE}."SECTION_NAME" ;;
  }

  dimension: user_full_name {
    type: string
    sql: ${TABLE}."USER_FULL_NAME" ;;
  }

  dimension: visa_type {
    type: string
    sql: ${TABLE}."VISA_TYPE" ;;
  }

####################################################
### MEASURES #######################################
####################################################

  measure: count {
    type: count
    drill_fields: [drill_details*]
  }



####################################################
### DRILL SETS #######################################
####################################################

set: drill_details {
  fields: [
    user_full_name,
    visa_type,
    section_name,
    group_name,
    field_name,
    field_value
    ]
  }
}
