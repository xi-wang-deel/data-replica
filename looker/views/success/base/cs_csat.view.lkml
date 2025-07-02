view: cs_csat {
  sql_table_name:
    -- if dev -- dev_analytics.customer_success.cs_csat
    -- if prod -- analytics.customer_success.cs_csat
    ;;

  dimension: unique_record_id {
    group_label: "Question Dimensions"
    primary_key: yes
    type: string
    sql: ${TABLE}."UNIQUE_RECORD_ID" ;;
    description: "GSID of the submitted response. Primary key of the model."
  }

  dimension: survey_id {
    group_label: "Survey Dimensions"
    type: string
    sql: ${TABLE}."SURVEY_ID" ;;
    description: "GSID of the Survey. Unique identifier of the survey."
  }

  dimension: organization_id {
    hidden: yes
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
    description: "The Deel organization ID extracted from the GS company."
  }

  dimension: question_id {
    group_label: "Question Dimensions"
    type: string
    sql: ${TABLE}."QUESTION_ID" ;;
    description: "GSID of the Questions. Identifier of the survey question answered."
  }

  dimension: participant_id {
    group_label: "Question Dimensions"
    type: string
    sql: ${TABLE}."PARTICIPANT_ID" ;;
    description: "GSID of the Survey Participant."
  }

  dimension: success_plan_gs_id {
    group_label: "Question Dimensions"
    type: string
    sql: ${TABLE}."SUCCESS_PLAN_GS_ID" ;;
    description: "ID used to associate the participant with a survey object or target."
  }

  dimension: person_id {
    group_label: "Question Dimensions"
    type: string
    sql: ${TABLE}."PERSON_ID" ;;
    description: "GSID of the respondent in Gainsight."
  }

  dimension: gs_company_id {
    group_label: "Question Dimensions"
    type: string
    sql: ${TABLE}."GS_COMPANY_ID" ;;
    description: "GSID of the Company."
  }

  dimension: success_plan_owner_id {
    group_label: "Question Dimensions"
    type: string
    sql: ${TABLE}."SUCCESS_PLAN_OWNER_ID" ;;
    description: "GS User ID for the user that owns the success plan."
  }

  dimension: pim_id {
    group_label: "Question Dimensions"
    type: string
    sql: ${TABLE}."PIM_ID" ;;
    description: "Payroll Implementation Manager id."
  }

  dimension: endpoint {
    group_label: "Survey Dimensions"
    type: string
    sql: ${TABLE}."ENDPOINT" ;;
    description: "ID for each survey type."
  }

  dimension: survey_type {
    group_label: "Survey Dimensions"
    type: string
    sql: ${TABLE}."SURVEY_TYPE" ;;
    description: "Type of question (e.g., rating, text, multiple choice)."
  }

  dimension: question_title {
    group_label: "Question Dimensions"
    type: string
    sql: ${TABLE}."QUESTION_TITLE" ;;
    description: "Title of the question as defined in the survey."
  }

  dimension: question_category {
    group_label: "Question Dimensions"
    type: string
    sql: ${TABLE}."QUESTION_CATEGORY" ;;
    description: "Optional grouping category for the question."
  }

  dimension: survey_title {
    group_label: "Survey Dimensions"
    type: string
    sql: ${TABLE}."SURVEY_TITLE" ;;
    description: "Title of the survey as seen in the Gainsight UI."
  }

  dimension: survey_name {
    group_label: "Survey Dimensions"
    type: string
    sql: ${TABLE}."SURVEY_NAME" ;;
    description: "Survey display name, often matching or similar to title."
  }

  dimension: name {
    group_label: "Question Dimensions"
    type: string
    sql: ${TABLE}."NAME" ;;
    description: "Name of the respondent."
  }

  dimension: email {
    group_label: "Question Dimensions"
    type: string
    sql: ${TABLE}."EMAIL" ;;
    description: "Email of the respondent."
  }

  dimension: pim_email {
    group_label: "Question Dimensions"
    type: string
    sql: ${TABLE}."PIM_EMAIL" ;;
    description: "PIM email."
  }

  dimension: pim_name {
    group_label: "Question Dimensions"
    type: string
    sql: ${TABLE}."PIM_NAME" ;;
    description: "PIM name."
  }

  dimension: obm_email {
    group_label: "Question Dimensions"
    type: string
    sql: ${TABLE}."OBM_EMAIL" ;;
    description: "OBM email."
  }

  dimension: obm_name {
    group_label: "Question Dimensions"
    type: string
    sql: ${TABLE}."OBM_NAME" ;;
    description: "OBM name."
  }

  dimension: survey_platform {
    group_label: "Survey Dimensions"
    type: string
    sql: ${TABLE}."SURVEY_PLATFORM" ;;
    description: "Platform used to collect the csat result: Typeform (deprecated in June 2025) or Gainsight."
  }

  dimension: csat_score {
    group_label: "CSAT"
    type: number
    sql: ${TABLE}."CSAT_SCORE" ;;
    description: "Numeric score value."
  }

  dimension: csat_percent {
    group_label: "CSAT"
    type: number
    sql: ${TABLE}."CSAT_PERCENT" ;;
    description: "Numeric Value for CSAT Percent Score."
  }

  dimension_group: submitted_at {
    group_label: "Question Dimensions"
    type: time
    timeframes: [date, week, month, raw]
    convert_tz: no
    datatype: date
    sql: cast(${TABLE}."SUBMITTED_AT" as date) ;;
    description: "Timestamp when the CSAT response was created."
  }
}
