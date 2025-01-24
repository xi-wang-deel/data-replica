view: csat_typeform {
  sql_table_name:
    -- if dev -- dev_analytics.customer_success.csat_typeform
    -- if prod -- analytics.customer_success.csat_typeform
    ;;

  dimension: org_country_key {
    hidden: yes
    type: string
    sql: ${TABLE}."ORG_COUNTRY_KEY" ;;
  }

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

  dimension: is_csm_question {
    group_label: "Question Dimensions"
    type: yesno
    sql: ${TABLE}."IS_CSM_QUESTION" ;;
  }

  dimension: is_obm_question {
    group_label: "Question Dimensions"
    type: yesno
    sql: ${TABLE}."IS_OBM_QUESTION" ;;
  }

  dimension: is_pim_question {
    group_label: "Question Dimensions"
    type: yesno
    sql: ${TABLE}."IS_PIM_QUESTION" ;;
  }

  dimension: is_onboarding_question {
    group_label: "Question Dimensions"
    type: yesno
    sql: ${TABLE}."IS_ONBOARDING_QUESTION" ;;
  }

  dimension: is_platform_question {
    group_label: "Question Dimensions"
    type: yesno
    sql: ${TABLE}."IS_PLATFORM_QUESTION" ;;
  }

  dimension: obm_email {
    type: string
    sql: ${TABLE}."OBM_EMAIL" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: entity_id {
    type: number
    sql: ${TABLE}."ENTITY_ID" ;;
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

  dimension: survey_type {
    group_label: "Survey Dimensions"
    type: string
    sql: ${TABLE}."SURVEY_TYPE" ;;
  }

  dimension: unique_record_id {
    hidden: yes
    primary_key: yes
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
    drill_fields: [answer_details*]
  }

  measure: count_surveys {
    description: "Count of surveys submitted."
    type: count_distinct
    sql_distinct_key: ${survey_id} ;;
    sql: ${survey_id} ;;
    drill_fields: [survey_details*]
  }

  measure: avg_answer_value_numeric {
    type: average
    value_format: "0.00"
    sql: ${answer_value_numeric} ;;
    drill_fields: [answer_details*]
    link: {label: "Average Score by CSM"      url: "{{ avg_answer_value_by_csm._link }}&sorts=csat_typeform.avg_answer_value_numeric+desc"}
  }

  measure: avg_answer_value_by_csm {
    drill_fields: [dim_salesforce_user.user_name, manager_email, count_surveys, count_answers, avg_answer_value_numeric]
    hidden:yes
    sql: 1=1 ;;
  }

  measure: avg_manager_rating {
    description: "Average of numeric answers for OBM and CSM rating questions."
    type: average
    value_format: "0.00"
    filters: [question_id: "vqwz8NfBUhnE, f3VMW8jTgp2X"]
    sql: ${answer_value_numeric} ;;
    drill_fields: [answer_details*]
  }

  measure: avg_csm_rating {
    description: "Average of numeric answers for CSM rating question."
    type: average
    value_format: "0.00"
    filters: [is_csm_question: "Yes"]
    sql: ${answer_value_numeric} ;;
    drill_fields: [answer_details*]
  }

  measure: avg_obm_rating {
    description: "Average of numeric answers for OBM rating question."
    type: average
    value_format: "0.00"
    filters: [is_obm_question: "Yes"]
    sql: ${answer_value_numeric} ;;
    drill_fields: [answer_details*]
  }

  measure: avg_platform_rating {
    description: "Average of numeric answers for platform rating questions."
    type: average
    value_format: "0.00"
    filters: [is_platform_question: "Yes" ]
    sql: ${answer_value_numeric} ;;
    drill_fields: [answer_details*]
  }

  measure: avg_team_rating {
    description: "Average of numeric answers for Team rating question."
    type: average
    value_format: "0.00"
    filters: [question_id: "WQVFiPfuokdg"]
    sql: ${answer_value_numeric} ;;
    drill_fields: [answer_details*]
  }

  measure: avg_onboarding_rating {
    description: "Average of numeric answers for onboarding rating question."
    type: average
    value_format: "0.00"
    filters: [is_onboarding_question: "Yes"]
    sql: ${answer_value_numeric} ;;
    drill_fields: [answer_details*]
  }

  measure: avg_pim_rating {
    description: "Average of numeric answers for PIM rating question."
    type: average
    value_format: "0.00"
    filters: [is_pim_question: "Yes"]
    sql: ${answer_value_numeric} ;;
    drill_fields: [answer_details*]
  }

  set: answer_details {
    fields: [survey_id, answer_id, organization_id, entity_id, organization.company_name, profile_id, dim_salesforce_user.user_name, manager_email, manager_type, question_category, answer_value, submitted_at_date]
  }

  set: survey_details {
    fields: [survey_id, organization_id, entity_id, organization.company_name, profile_id, dim_salesforce_user.user_name, manager_email, manager_type, submitted_at_date, count_answers]
  }

}
