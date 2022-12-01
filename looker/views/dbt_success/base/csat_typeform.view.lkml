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
    description: "Coalesce of OBM and CSM email."
    type: string
    sql: ${TABLE}."MANAGER_EMAIL" ;;
  }

  dimension: manager_type {
    description: "Flags if the manager email is type OBM or CSM."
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
    description: "Positive or negative score derived from specified answers. Logic defined in documentation page."
    type: string
    sql: ${TABLE}."SURVEY_SCORE" ;;
  }

  dimension: survey_score_numeric {
    group_label: "Survey Dimensions"
    description: "Positive results are given a value of 1 and negative results given a value of 0."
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
    description: "Count of answer submitted."
    type: count
    drill_fields: [survey_id, organization_id, profile_id, manager_email, manager_type, question_category, answer_value, submitted_at_date]
  }

  measure: count_surveys {
    description: "Count of surveys submitted."
    type: count_distinct
    sql_distinct_key: ${survey_id} ;;
    sql: ${survey_id} ;;
    drill_fields: [survey_id, survey_score, survey_score_numeric, organization_id, profile_id, manager_email, manager_type, submitted_at_date, count_answers]
  }

  measure: avg_answer_value_numeric {
    type: average
    value_format: "0.00"
    sql: ${answer_value_numeric} ;;
    drill_fields: [survey_id, organization_id, profile_id, manager_email, manager_type, question_category, answer_value, submitted_at_date]
  }

  measure: avg_manager_rating {
    description: "Average of numeric answers for OBM and CSM rating questions."
    type: average
    value_format: "0.00"
    filters: [question_id: "vqwz8NfBUhnE, f3VMW8jTgp2X"]
    sql: ${answer_value_numeric} ;;
    drill_fields: [survey_id, organization_id, profile_id, manager_email, manager_type, question_category, answer_value, submitted_at_date]
  }

  measure: avg_csm_rating {
    description: "Average of numeric answers for CSM rating question."
    type: average
    value_format: "0.00"
    filters: [question_id: "f3VMW8jTgp2X"]
    sql: ${answer_value_numeric} ;;
    drill_fields: [survey_id, organization_id, profile_id, manager_email, manager_type, question_category, answer_value, submitted_at_date]
  }

  measure: avg_obm_rating {
    description: "Average of numeric answers for OBM rating question."
    type: average
    value_format: "0.00"
    filters: [question_id: "vqwz8NfBUhnE"]
    sql: ${answer_value_numeric} ;;
    drill_fields: [survey_id, organization_id, profile_id, manager_email, manager_type, question_category, answer_value, submitted_at_date]
  }

  measure: avg_platform_rating {
    description: "Average of numeric answers for platform rating questions."
    type: average
    value_format: "0.00"
    filters: [question_id: "ChPgBYzfv8gO, ACAO5L92cTA8, BdoL19Dq0oYr"]
    sql: ${answer_value_numeric} ;;
    drill_fields: [survey_id, organization_id, profile_id, manager_email, manager_type, question_category, answer_value, submitted_at_date]
  }

  measure: avg_team_rating {
    description: "Average of numeric answers for Team rating question."
    type: average
    value_format: "0.00"
    filters: [question_id: "WQVFiPfuokdg"]
    sql: ${answer_value_numeric} ;;
    drill_fields: [survey_id, organization_id, profile_id, manager_email, manager_type, question_category, answer_value, submitted_at_date]
  }

  measure: avg_onboarding_rating {
    description: "Average of numeric answers for onboarding rating question."
    type: average
    value_format: "0.00"
    filters: [question_id: "b9wlppkhVAlu"]
    sql: ${answer_value_numeric} ;;
    drill_fields: [survey_id, organization_id, profile_id, manager_email, manager_type, question_category, answer_value, submitted_at_date]
  }

  measure: avg_survey_score_numeric {
    description: "Average score across surveys. Positive results are given a value of 1 and negative a value of 0."
    type: average_distinct
    value_format: "0.00"
    sql_distinct_key: ${survey_id} ;;
    sql: ${survey_score_numeric} ;;
    drill_fields: [survey_id, survey_score, survey_score_numeric, organization_id, profile_id, manager_email, manager_type, submitted_at_date, count_answers]
  }

}
