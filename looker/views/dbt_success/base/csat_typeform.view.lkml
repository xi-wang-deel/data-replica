view: csat_typeform {
  sql_table_name: "DBT_SUCCESS"."CSAT_TYPEFORM"
    ;;

  dimension: answer_id {
    group_label: "Answer Dimensions"
    type: string
    sql: ${TABLE}."ANSWER_ID" ;;
  }

  dimension: answer_type {
    group_label: "Answer Dimensions"
    type: string
    sql: ${TABLE}."ANSWER_TYPE" ;;
  }

  dimension: answer_type_category {
    group_label: "Answer Dimensions"
    type: string
    sql: ${TABLE}."ANSWER_TYPE_CATEGORY" ;;
  }

  dimension: answer_value {
    group_label: "Answer Dimensions"
    type: string
    sql: ${TABLE}."ANSWER_VALUE" ;;
  }

  dimension: answer_value_numeric {
    group_label: "Answer Dimensions"
    type: string
    sql: ${TABLE}."ANSWER_VALUE_NUMERIC" ;;
  }

  dimension: answer_value_text {
    group_label: "Answer Dimensions"
    type: string
    sql: ${TABLE}."ANSWER_VALUE_TEXT" ;;
  }

  dimension: csm_email {
    type: string
    sql: ${TABLE}."CSM_EMAIL" ;;
  }

  dimension: manager_email {
    type: string
    sql: ${TABLE}."MANAGER_EMAIL" ;;
  }

  dimension: manager_type {
    type: string
    sql: ${TABLE}."MANAGER_TYPE" ;;
  }

  dimension: endpoint {
    group_label: "Survey Dimensions"
    type: string
    sql: ${TABLE}."ENDPOINT" ;;
  }

  dimension: is_last_platform_rating {
    group_label: "Answer Dimensions"
    type: yesno
    sql: ${TABLE}."IS_LAST_PLATFORM_RATING" ;;
  }

  dimension: is_last_submission {
    group_label: "Survey Dimensions"
    type: yesno
    sql: ${TABLE}."IS_LAST_SUBMISSION" ;;
  }

  dimension: obm_email {
    type: string
    sql: ${TABLE}."OBM_EMAIL" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: profile_email {
    type: string
    sql: ${TABLE}."PROFILE_EMAIL" ;;
  }

  dimension: profile_id {
    type: number
    sql: ${TABLE}."PROFILE_ID" ;;
  }

  dimension: question_category {
    group_label: "Question Dimensions"
    type: string
    sql: ${TABLE}."QUESTION_CATEGORY" ;;
  }

  dimension: question_id {
    group_label: "Question Dimensions"
    type: string
    sql: ${TABLE}."QUESTION_ID" ;;
  }

  dimension: question_order_numeric {
    group_label: "Question Dimensions"
    type: number
    sql: ${TABLE}."QUESTION_ORDER_NUMERIC" ;;
  }

  dimension: question_title {
    group_label: "Question Dimensions"
    type: string
    sql: ${TABLE}."QUESTION_TITLE" ;;
  }

  dimension_group: submitted_at {
    group_label: "Answer Dimensions"
    type: time
    timeframes: [date, week, month, raw]
    convert_tz: no
    datatype: date
    sql: cast(${TABLE}."SUBMITTED_AT" as date) ;;
  }

  dimension: survey_id {
    group_label: "Survey Dimensions"
    type: string
    sql: ${TABLE}."SURVEY_ID" ;;
  }

  dimension: survey_score {
    group_label: "Survey Dimensions"
    type: string
    sql: ${TABLE}."SURVEY_SCORE" ;;
  }

  dimension: survey_score_numeric {
    group_label: "Survey Dimensions"
    type: number
    sql: ${TABLE}."SURVEY_SCORE_NUMERIC" ;;
  }

  dimension: survey_type {
    group_label: "Survey Dimensions"
    type: string
    sql: ${TABLE}."SURVEY_TYPE" ;;
  }

  dimension: unique_record_id {
    hidden: yes
    type: string
    sql: ${TABLE}."UNIQUE_RECORD_ID" ;;
  }

  dimension_group: updated_at {
    group_label: "Answer Dimensions"
    type: time
    timeframes: [date, week, month, raw]
    convert_tz: no
    datatype: date
    sql: cast(${TABLE}."UPDATED_AT" as date) ;;
  }

  measure: count_answers {
    type: count
    drill_fields: [survey_id, organization_id, profile_id, manager_email, manager_type, question_category, answer_value, submitted_at_raw]
  }

  measure: count_surveys {
    type: count_distinct
    sql_distinct_key: ${survey_id} ;;
    sql: ${survey_id} ;;
    drill_fields: [survey_id, survey_score, survey_score_numeric, organization_id, profile_id, manager_email, manager_type, submitted_at_raw]
  }

  measure: avg_answer_value_numeric {
    type: average
    value_format: "0.00"
    sql: ${answer_value_numeric} ;;
    drill_fields: [survey_id, organization_id, profile_id, manager_email, manager_type, question_category, answer_value, submitted_at_raw]
  }

  measure: avg_manager_rating {
    type: average
    value_format: "0.00"
    filters: [question_id: "vqwz8NfBUhnE, f3VMW8jTgp2X"]
    sql: ${answer_value_numeric} ;;
    drill_fields: [survey_id, organization_id, profile_id, manager_email, manager_type, question_category, answer_value, submitted_at_raw]
  }

  measure: avg_csm_rating {
    type: average
    value_format: "0.00"
    filters: [question_id: "f3VMW8jTgp2X"]
    sql: ${answer_value_numeric} ;;
    drill_fields: [survey_id, organization_id, profile_id, manager_email, manager_type, question_category, answer_value, submitted_at_raw]
  }

  measure: avg_obm_rating {
    type: average
    value_format: "0.00"
    filters: [question_id: "vqwz8NfBUhnE"]
    sql: ${answer_value_numeric} ;;
    drill_fields: [survey_id, organization_id, profile_id, manager_email, manager_type, question_category, answer_value, submitted_at_raw]
  }

  measure: avg_platform_rating {
    type: average
    value_format: "0.00"
    filters: [question_id: "ChPgBYzfv8gO, ACAO5L92cTA8, BdoL19Dq0oYr"]
    sql: ${answer_value_numeric} ;;
    drill_fields: [survey_id, organization_id, profile_id, manager_email, manager_type, question_category, answer_value, submitted_at_raw]
  }

  measure: avg_survey_score_numeric {
    type: average_distinct
    value_format: "0.00"
    sql_distinct_key: ${survey_id} ;;
    sql: ${survey_score_numeric} ;;
    drill_fields: [survey_id, survey_score, survey_score_numeric, organization_id, profile_id, manager_email, manager_type, submitted_at_raw]
  }

}
