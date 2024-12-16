view: dim_deel_engage_answer_options {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_answer_options
   -- if prod -- analytics.engage.dim_deel_engage_answer_options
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

  dimension: answer_options_id {
    type: number
    sql: ${TABLE}.answer_options_id ;;
    description: "The answer options ID"
  }

  dimension: question_id {
    type: number
    sql: ${TABLE}.question_id ;;
    description: "The question ID"
  }

  dimension: duplicated_from_id {
    type: number
    sql: ${TABLE}.duplicated_from_id ;;
    description: "The ID of the question that has been duplicated"
  }

  dimension: answer_option_value {
    type: number
    sql: ${TABLE}.answer_option_value ;;
    description: "The value option of the answer"
  }

  dimension: position {
    type: number
    sql: ${TABLE}.position ;;
    description: "The answer position"
  }

  dimension: label {
    type: string
    sql: ${TABLE}.label ;;
    description: "The label answer option selected for the question"
  }

  dimension: is_text_answer_required {
    type: yesno
    sql: ${TABLE}.is_text_answer_required ;;
    description: "Boolean, is text answer required, true or false"
  }

  dimension: is_text_answer_allowed {
    type: yesno
    sql: ${TABLE}.is_text_answer_allowed ;;
    description: "Boolean, is text answer allowed, true or false"
  }

  dimension: is_ignored_in_analytics {
    type: yesno
    sql: ${TABLE}.is_ignored_in_analytics ;;
    description: "Booleanm, is answer ignored in analytivd, true or false"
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
    description: "The timestamp when the answer option was created"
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
    description: "The timestamp when the answer option was updated"
  }

#}

}
