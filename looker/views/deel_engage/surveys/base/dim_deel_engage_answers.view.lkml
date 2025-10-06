view: dim_deel_engage_answers {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_answers
   -- if prod -- analytics.engage.dim_deel_engage_answers
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NANA_ABRAMPAH' ;;
## Created date:03/24/25;;
## Updated date:03/24/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "unique key"
  }

  dimension: answer_id {
    type: string
    sql: ${TABLE}.answer_id ;;
    description: "The answer ID"
  }

  dimension: hris_organization_user_id {
    type: string
    sql: ${TABLE}.hris_organization_user_id ;;
    description: "the hris organization user id of the answer"
  }

  dimension: question_id {
    type: string
    sql: ${TABLE}.question_id ;;
    description: "The ID of the question"
  }

  dimension: assignment_id {
    type: string
    sql: ${TABLE}.assignment_id ;;
    description: "The ID of the assignment"
  }

  dimension: form_submission_id {
    type: string
    sql: ${TABLE}.form_submission_id ;;
    description: "The ID of the form submission"
  }

  dimension: calibrated_by_hris_organization_user_id {
    type: string
    sql: ${TABLE}.calibrated_by_hris_organization_user_id ;;
    description: "The user ID of that calibrated the answers"
  }

  dimension: rich_text_answer {
    type: string
    sql: ${TABLE}.rich_text_answer ;;
    description: "The text used in the answer"
  }

  dimension_group: answer_created_at {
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
    sql: ${TABLE}.answer_created_at ;;
    description: "The answers created at timestamp"
  }

  dimension_group: answer_updated_at {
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
    sql: ${TABLE}.answer_updated_at ;;
    description: "The updated at timestamp"
  }

  dimension_group: calibrated_at {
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
    sql: ${TABLE}.calibrated_at ;;
    description: "The answers calibrated at timestamp"
  }

  dimension: answer_option_answer_id {
    type: string
    sql: ${TABLE}.answer_option_answer_id ;;
    description: ""
  }

  dimension: answer_option_id {
    type: string
    sql: ${TABLE}.answer_option_id ;;
    description: "The answer option ID"
  }

  dimension: calibration_for_id {
    type: string
    sql: ${TABLE}.calibration_for_id ;;
    description: "The calibration ID"
  }

  dimension_group: answer_option_answer_created_at {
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
    sql: ${TABLE}.answer_option_answer_created_at ;;
    description: "The answer option answers created at timestamp"
  }

  dimension: created_by_hris_organization_user_id {
    type: string
    sql: ${TABLE}.created_by_hris_organization_user_id ;;
    description: "The hris organization user id"
  }

#}

##################
#---MEASURES---#
##################


  measure: count_answer {
    type: count_distinct
    sql: ${TABLE}.answer_id ;;
    description: "The count of answers given"
  }

  measure: count_assignments {
    type: count_distinct
    sql: ${TABLE}.assignment_id ;;
    description: "Count of answers provided"
  }

  measure: count_answer_option_answers {
    type: count_distinct
    sql: ${TABLE}.answer_option_answer_id ;;
    description: "Count of answer options answers given"
  }

  measure: count_answer_options {
    type: count_distinct
    sql: ${TABLE}.answer_option_id ;;
    description: "Count of answer options given"
  }


}
