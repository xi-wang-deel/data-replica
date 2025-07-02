view: cs_csat {
  sql_table_name:
    -- if dev -- dev_analytics.customer_success.cs_csat
    -- if prod -- analytics.customer_success.cs_csat
    ;;

  dimension: unique_record_id {
    hidden: yes
    primary_key: yes
    type: string
    sql: ${TABLE}."UNIQUE_RECORD_ID" ;;
  }

  dimension: survey_id {
    group_label: "Survey Dimensions"
    type: string
    sql: ${TABLE}."SURVEY_ID" ;;
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: question_id {
    group_label: "Question Dimensions"
    type: string
    sql: ${TABLE}."QUESTION_ID" ;;
  }

  dimension: participant_id {
    group_label: "Question Dimensions"
    type: string
    sql: ${TABLE}."PARTICIPANT_ID" ;;
  }

  dimension: success_plan_gs_id {
    group_label: "Question Dimensions"
    type: string
    sql: ${TABLE}."SUCCESS_PLAN_GS_ID" ;;
  }

  dimension: person_id {
    group_label: "Question Dimensions"
    type: string
    sql: ${TABLE}."PERSON_ID" ;;
  }

  dimension: gs_company_id {
    group_label: "Question Dimensions"
    type: string
    sql: ${TABLE}."GS_COMPANY_ID" ;;
  }

  dimension: success_plan_owner_id {
    group_label: "Question Dimensions"
    type: string
    sql: ${TABLE}."SUCCESS_PLAN_OWNER_ID" ;;
  }

  dimension: pim_id {
    group_label: "Question Dimensions"
    type: string
    sql: ${TABLE}."PIM_ID" ;;
  }

  dimension: endpoint {
    group_label: "Survey Dimensions"
    type: string
    sql: ${TABLE}."ENDPOINT" ;;
  }

  dimension: survey_type {
    group_label: "Survey Dimensions"
    type: string
    sql: ${TABLE}."SURVEY_TYPE" ;;
  }

  dimension: question_title {
    group_label: "Question Dimensions"
    type: string
    sql: ${TABLE}."QUESTION_TITLE" ;;
  }

  dimension: question_category {
    group_label: "Question Dimensions"
    type: string
    sql: ${TABLE}."QUESTION_CATEGORY" ;;
  }

  dimension: survey_title {
    group_label: "Survey Dimensions"
    type: string
    sql: ${TABLE}."SURVEY_TITLE" ;;
  }

  dimension: survey_name {
    group_label: "Survey Dimensions"
    type: string
    sql: ${TABLE}."SURVEY_NAME" ;;
  }

  dimension: name {
    group_label: "Survey Dimensions"
    type: string
    sql: ${TABLE}."NAME" ;;
  }

  dimension: email {
    group_label: "Survey Dimensions"
    type: string
    sql: ${TABLE}."EMAIL" ;;
  }

  dimension: survey_platform {
    group_label: "Survey Dimensions"
    type: string
    sql: ${TABLE}."SURVEY_PLATFORM" ;;
  }

  dimension: csat_score {
    group_label: "Survey Dimensions"
    type: number
    sql: ${TABLE}."CSAT_SCORE" ;;
  }

  dimension: csat_percent {
    group_label: "Survey Dimensions"
    type: number
    sql: ${TABLE}."CSAT_PERCENT" ;;
  }

  dimension_group: submitted_at {
    group_label: "Answer Dimensions"
    type: time
    timeframes: [date, week, month, raw]
    convert_tz: no
    datatype: date
    sql: cast(${TABLE}."SUBMITTED_AT" as date) ;;
  }
}
