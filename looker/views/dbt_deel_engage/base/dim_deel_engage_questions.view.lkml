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
## Created date:12/13/24;;
## Updated date:12/13/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: question_id {
    type: number
    sql: ${TABLE}.question_id ;;
    description: "The ID of the question"
  }

  dimension: created_by_company_user_id {
    type: number
    sql: ${TABLE}.created_by_company_user_id ;;
    description: "The company user id that created the question"
  }

  dimension: draft_for_id {
    type: number
    sql: ${TABLE}.draft_for_id ;;
    description: "The draft ID of the draft question"
  }

  dimension: versioned_question_id {
    type: number
    sql: ${TABLE}.versioned_question_id ;;
    description: "The ID of the question version"
  }

  dimension: company_id {
    type: number
    sql: ${TABLE}.company_id ;;
    description: "The ID of the company"
  }

  dimension: recent_editor_company_user_id {
    type: number
    sql: ${TABLE}.recent_editor_company_user_id ;;
    description: "The company user ID of the most recent editor of the question"
  }

  dimension: duplicated_from_id {
    type: number
    sql: ${TABLE}.duplicated_from_id ;;
    description: "The ID of the question which has been duplicated"
  }

  dimension: question_text {
    type: string
    sql: ${TABLE}.question_text ;;
    description: "The question text"
  }

  dimension: question_description {
    type: string
    sql: ${TABLE}.question_description ;;
    description: ""
  }

  dimension_group: created_at {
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
    sql: ${TABLE}.created_at ;;
    description: "The timestamp when the question was created"
  }

  dimension_group: updated_at {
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
    sql: ${TABLE}.updated_at ;;
    description: "The timestamp when the question was updated"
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
    description: "The timestamp when the question was published"
  }

#}

}
