view: fact_ai_copilot_responses {
  sql_table_name:
   -- if dev -- dev_analytics.deel_ai.fact_ai_copilot_responses
   -- if prod -- analytics.deel_ai.fact_ai_copilot_responses
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARCO_MONG' ;;
## Created date:09/04/25;;
## Updated date:09/04/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: suggested_response_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.suggested_response_id ;;
    description: "Unique identifier for the AI copilot suggested response."
  }

  dimension: conversation_content_id {
    type: string
    sql: ${TABLE}.conversation_content_id ;;
    description: "ID of the Deel AI message this AI copilot suggested response is associated with."
  }

  dimension: suggested_ai_response {
    type: string
    sql: ${TABLE}.suggested_ai_response ;;
    description: "The AI copilot-generated response that was suggested to help support agents."
  }

  dimension: feedback {
    type: number
    sql: ${TABLE}.feedback ;;
    description: "Feedback on the suggested response: 0 for thumbs down, 1 for thumbs up."
  }

  dimension: is_response_accepted {
    type: yesno
    sql: ${TABLE}.is_response_accepted ;;
    description: "Boolean indicating whether the AI copilot suggested response was accepted."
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
    description: "Timestamp when the suggested response was created."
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
    description: "Timestamp when the suggested response was last updated."
  }

#}

}
