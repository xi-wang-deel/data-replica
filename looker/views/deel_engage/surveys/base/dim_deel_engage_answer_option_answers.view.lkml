view: dim_deel_engage_answer_option_answers {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_answer_option_answers
   -- if prod -- analytics.engage.dim_deel_engage_answer_option_answers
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

  dimension: answer_option_answers_id {
    type: number
    sql: ${TABLE}.answer_option_answers_id ;;
    description: "The answer options ID"
  }

  dimension: answer_option_id {
    type: number
    sql: ${TABLE}.answer_option_id ;;
    description: "The answer option ID"
  }

  dimension: answer_id {
    type: number
    sql: ${TABLE}.answer_id ;;
    description: "The answer ID"
  }

  dimension: calibration_for_id {
    type: number
    sql: ${TABLE}.calibration_for_id ;;
    description: "The calibration ID"
  }

  dimension: created_by_company_user_id {
    type: number
    sql: ${TABLE}.created_by_company_user_id ;;
    description: "The ID of the company user that created the answer option"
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
    description: "The timestamp when the answer option answer was created"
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
    description: "The timestamp when the answer option answer was updated"
  }

#}

}
