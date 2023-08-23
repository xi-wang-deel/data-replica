view: simplesat_hrx_nps_surveys {
  sql_table_name: "DBT_SIMPLESAT"."SIMPLESAT_HRX_NPS_SURVEYS"
    ;;

  dimension: id {
    primary_key: yes
    type: string
    sql: ${TABLE}."ID" ;;
  }

  dimension: answer_label {
    type: string
    sql: ${TABLE}."ANSWER_LABEL" ;;
  }

  dimension: channel {
    type: string
    sql: ${TABLE}."CHANNEL" ;;
  }

  dimension: comment {
    type: string
    sql: ${TABLE}."COMMENT" ;;
  }

  dimension: follow_up_answer_comment {
    type: string
    sql: ${TABLE}."FOLLOW_UP_ANSWER_COMMENT" ;;
  }

  dimension: follow_up_answer_question_title {
    type: string
    sql: ${TABLE}."FOLLOW_UP_ANSWER_QUESTION_TITLE" ;;
  }

  dimension: follow_up_answer_question_type {
    type: string
    sql: ${TABLE}."FOLLOW_UP_ANSWER_QUESTION_TYPE" ;;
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
    sql: ${TABLE}."CREATED" ;;
  }

  dimension: customer_company_name {
    type: string
    sql: ${TABLE}."CUSTOMER_COMPANY_NAME" ;;
  }

  dimension: customer_email {
    type: string
    sql: ${TABLE}."CUSTOMER_EMAIL" ;;
  }

  dimension: customer_id {
    type: string
    sql: ${TABLE}."CUSTOMER_ID" ;;
  }

  dimension: customer_name {
    type: string
    sql: ${TABLE}."CUSTOMER_NAME" ;;
  }

  dimension: is_primary {
    type: yesno
    sql: ${TABLE}."IS_PRIMARY" ;;
  }

  dimension_group: modified {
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
    sql: ${TABLE}."MODIFIED" ;;
  }

  dimension: question_id {
    type: string
    sql: ${TABLE}."QUESTION_ID" ;;
  }

  dimension: question_metric {
    type: string
    sql: ${TABLE}."QUESTION_METRIC" ;;
  }

  dimension_group: question_modified {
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
    sql: ${TABLE}."QUESTION_MODIFIED" ;;
  }

  dimension: question_title {
    type: string
    sql: ${TABLE}."QUESTION_TITLE" ;;
  }

  dimension: question_type {
    type: string
    sql: ${TABLE}."QUESTION_TYPE" ;;
  }

  dimension: rating {
    type: number
    sql: ${TABLE}."RATING" ;;
  }

  dimension: reason {
    type: string
    sql: ${TABLE}."REASON" ;;
  }

  dimension: sentiment {
    type: string
    sql: ${TABLE}."SENTIMENT" ;;
  }

  dimension: session {
    type: string
    sql: ${TABLE}."SESSION" ;;
  }

   dimension: simplesat_survey_link {
    type: string
    sql: ${session}  ;;
    html: <a href="https://app.simplesat.io/responses/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=app.simplesat.io" height=16 width=16> {{ value }}</a> ;;
    label: "Survey Link"
    description: "Simplesat Survey Hyperlink"
  }

  dimension: survey_id {
    type: string
    sql: ${TABLE}."SURVEY_ID" ;;
  }

  dimension_group: survey_modified {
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
    sql: ${TABLE}."SURVEY_MODIFIED" ;;
  }

  dimension: survey_name {
    type: string
    sql: ${TABLE}."SURVEY_NAME" ;;
  }

  dimension: ticket_id {
    type: string
    sql: ${TABLE}."TICKET_ID" ;;
  }

  measure: count {
    type: count
    drill_fields: [details*]
  }

  measure: avg_rating {
    type: average
    sql: ${rating} ;;
    drill_fields: [details*]
    value_format_name: decimal_1
  }

  set: details {
    fields: [ id,
              simplesat_survey_link,
              customer_name,
              customer_company_name,
              survey_name,
              created_date,
              sentiment,
              rating,
              follow_up_answer_comment
              ]
  }
}
