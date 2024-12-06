view: dim_deel_engage_ai_generation_request_generations {
  sql_table_name:
   -- if dev -- dev_analytics.engage.dim_deel_engage_ai_generation_request_generations
   -- if prod -- analytics.engage.dim_deel_engage_ai_generation_request_generations
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NANA_ABRAMPAH' ;;
## Created date:12/04/24;;
## Updated date:12/04/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: ai_generation_request_generation_id {
    type: number
    sql: ${TABLE}.ai_generation_request_generation_id ;;
    description: "Unique identifier for the AI generation request generation record, representing a specific generation instance linked to a request"
  }

  dimension: ai_generation_request_id {
    type: number
    sql: ${TABLE}.ai_generation_request_id ;;
    description: "Identifier for the associated AI generation request, linking this generation to a specific request"
  }

  dimension: generation_id {
    type: number
    sql: ${TABLE}.generation_id ;;
    description: "Identifier for the generated object (e.g., journey, section) that was created as a result of the AI generation request"
  }

  dimension: generation_type {
    type: string
    sql: ${TABLE}.generation_type ;;
    description: "Type of generated object (e.g., Journey, Section) associated with the AI generation request"
  }

  dimension_group: ai_generation_finished_at {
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
    sql: ${TABLE}.ai_generation_finished_at ;;
    description: "Timestamp indicating when the AI generation request was successfully completed"
  }

  dimension_group: ai_generation_failed_at {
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
    sql: ${TABLE}.ai_generation_failed_at ;;
    description: "Timestamp indicating when the AI generation request failed, if applicable"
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
    description: "Timestamp for when the AI generation request generation record was created"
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
    description: "Timestamp for the last time the AI generation request generation record was updated"
  }

##################
#---MEASURES---#
##################

  measure: count_ai_generation_request_generation_id {
    type: count_distinct
    sql: ${TABLE}.ai_generation_request_generation_id ;;
    description: "count of the AI generation request generation record"
  }

  measure: count_ai_generation_request_id {
    type: count_distinct
    sql: ${TABLE}.ai_generation_request_generation_id ;;
    description: "count of the AI generation request record"
  }

  measure: count_generation_id {
    type: count_distinct
    sql: ${TABLE}.generation_id ;;
    description: "count of the generation id"
  }
#}

}
