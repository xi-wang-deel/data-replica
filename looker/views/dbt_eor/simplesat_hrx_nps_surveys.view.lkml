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

  dimension: previous_customer_sentiment {
    label: "Previous Customers' Sentiment"
    type: string
    sql: ${TABLE}."PREVIOUS_CUSTOMER_SENTIMENT" ;;
    description: "Indicates the Customers' previous sentiment submitted in precedent survey"
  }

  dimension: is_converted_customer {
    label: "Is Customer Sentiment Converted?"
    type: yesno
    sql: ${TABLE}."IS_CONVERTED_CUSTOMER";;
    description: "Flags if a customer changed their sentiment from Positive to Negative/Neutral or from Negative/Neutral to Positive"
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

  dimension: customer_previous_simplesat_survey_link {
    type: string
    sql: ${TABLE}."PREVIOUS_CUSTOMER_SESSION"  ;;
    html: <a href="https://app.simplesat.io/responses/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=app.simplesat.io" height=16 width=16> {{ value }}</a> ;;
    label: "Previous Customers' Survey Link"
    description: "Previous Customers' Simplesat Survey Hyperlink"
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

  #######CUSTOM DIMENSIONS #####################

  dimension: is_nps_score_positive {
    type: yesno
    hidden: yes
    sql: ${sentiment} in ('positive');;
    description: "Flags if NPS score is positive"
  }

  dimension: is_nps_score_negative {
    type: yesno
    hidden: yes
    sql: ${sentiment} in ('negative');;
    description: "Flags if NPS score is negative"
  }

##############################################################
#                            MEASURES                        #
##############################################################

  measure: count {
    type: count
    drill_fields: [details*]
    description: "Counts  cases"
  }

  measure: avg_rating {
    label: " Average NPS rating"
    type: average
    sql: ${rating} ;;
    drill_fields: [details*]
    value_format_name: decimal_1
    description: "Average rating for all cases filtered"
  }

 ##############################################################
#                        CUSTOM    MEASURES                  #
##############################################################

  measure: count_nps_score_positive  {
    label: "Count Positive NPS"
    type: count_distinct
    filters: {
      field: is_nps_score_positive
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [details*]
    description: "Counts if NPS score is positive"
  }

  measure: count_nps_score_negative  {
    label: "Count Negative NPS"
    type: count_distinct
    filters: {
      field: is_nps_score_negative
      value: "Yes"
    }
    sql: ${id};;
    drill_fields: [details*]
    description: "Counts if NPS score is negative"
  }

  measure: pct_nps_positive {
    label: "% Positive NPS "
    type: number
    value_format: "0.00\%"
    sql: 1.00 * ${count_nps_score_positive}/nullif(${count},0) ;;
    drill_fields: [details*]
    description: "Percentage of cases where NPS Score = positive"
  }

  measure: pct_nps_negative {
    label: "% Negative NPS "
    type: number
    value_format: "0.00\%"
    sql: 1.00 * ${count_nps_score_negative}/nullif(${count},0) ;;
    drill_fields: [details*]
    description: "Percentage of cases where NPS Score = negative"
  }

  measure: nps_overall_score {
    label: "NPS Overall Score"
    type: number
    value_format: "0.00"
    sql: 100*(${count_nps_score_positive}/nullif(${count},0) - ${count_nps_score_negative}/nullif(${count},0)) ;;
    drill_fields: [details*]
    description: "NPS score = ((Positive/Total)-(Negative/Total))*100 - Business Owner: Albert Luque Strażecki"
  }

  measure: average_nps_overall_score {
    label: "Average NPS Overall Score"
    type: number
    value_format: "0.00"
    sql: average(100*(${count_nps_score_positive}/nullif(${count},0) - ${count_nps_score_negative}/nullif(${count},0))) ;;
    drill_fields: [details*]
    description: "Average NPS score = ((Positive/Total)-(Negative/Total))*100 - Business Owner: Albert Luque Strażecki"
  }

##############################################################
#                            SETS                            #
##############################################################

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
