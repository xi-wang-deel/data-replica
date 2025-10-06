view: dim_deel_engage_questions {
  sql_table_name:
    -- if dev -- dev_analytics.engage.dim_deel_engage_questions
    -- if prod -- analytics.engage.dim_deel_engage_questions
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

  dimension: question_id {
    type: string
    sql: ${TABLE}.question_id ;;
    description: "The question ID"
  }

  dimension: created_by_hris_organization_user_id {
    type: string
    sql: ${TABLE}.created_by_hris_organization_user_id ;;
    description: "HRIS user ID that created the question"
  }

  dimension: versioned_question_id {
    type: string
    sql: ${TABLE}.versioned_question_id ;;
    description: "The versioned question ID"
  }

  dimension: recent_editor_hris_organization_user_id {
    type: string
    sql: ${TABLE}.recent_editor_hris_organization_user_id ;;
    description: "HRIS user ID of the recent question editor"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "The organization that has the question"
  }

  dimension: published_by_hris_organization_user_id {
    type: string
    sql: ${TABLE}.published_by_hris_organization_user_id ;;
    description: "HRIS user ID that published the user ID"
  }

  dimension: duplicated_from_id {
    type: string
    sql: ${TABLE}.duplicated_from_id ;;
    description: "The answer options ID that was duplicated"
  }

  dimension: text {
    type: string
    sql: ${TABLE}.text ;;
    description: "The question text"
  }

  dimension: description {
    type: string
    sql: ${TABLE}.description ;;
    description: "The question description"
  }

  dimension_group: published_at {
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
    sql: ${TABLE}.published_at ;;
    description: "The question published at timestamp"
  }

  dimension_group: question_updated_at {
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
    sql: ${TABLE}.question_updated_at ;;
    description: "The question updated at timestamp"
  }

  dimension_group: question_created_at {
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
    sql: ${TABLE}.question_created_at ;;
    description: "The question created at timestamp"
  }

  dimension: answer_option_id {
    type: string
    sql: ${TABLE}.answer_option_id ;;
    description: "The lineage uuid"
  }

  dimension: label {
    type: string
    sql: ${TABLE}.label ;;
    description: "The answer options label"
  }

  dimension: value {
    type: number
    sql: ${TABLE}.value ;;
    description: "The answer options value"
  }

  dimension: position {
    type: number
    sql: ${TABLE}.position ;;
    description: "The answer options position"
  }

  dimension: is_text_answer_allowed {
    type: yesno
    sql: ${TABLE}.is_text_answer_allowed ;;
    description: "Boolean, is text allowed in the answer option"
  }

  dimension: is_text_answer_required {
    type: yesno
    sql: ${TABLE}.is_text_answer_required ;;
    description: "Boolean, is text answer required in this answer option"
  }

  dimension: is_ignored_in_analytics {
    type: yesno
    sql: ${TABLE}.is_ignored_in_analytics ;;
    description: "Boolean, is the answer option ignored in analytics"
  }

  dimension_group: answer_option_created_at {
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
    sql: ${TABLE}.answer_option_created_at ;;
    description: "The created at timestamp for the answer options"
  }

  dimension_group: answer_option_updated_at {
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
    sql: ${TABLE}.answer_option_updated_at ;;
    description: "The answer option updated at timestamp"
  }

##################
#---DIMENSIONS---#
##################

  measure: count_questions {
    type: count_distinct
    sql: ${TABLE}.question_id ;;
    description: "Count of questions"
  }

  measure: count_answer_options {
    type: count_distinct
    sql: ${TABLE}.answer_option_id ;;
    description: "Count of answer_options"
  }

#}

}
