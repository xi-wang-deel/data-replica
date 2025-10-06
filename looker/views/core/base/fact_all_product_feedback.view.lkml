view: fact_all_product_feedback {
  sql_table_name:
   -- if dev -- dev_analytics.core.fact_all_product_feedback
   -- if prod -- analytics.core.fact_all_product_feedback
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:06/27/25;;
## Updated date:06/27/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "Unique Id for the record"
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
    description: "Timestamp of record creation"
  }

  dimension: review_id {
    type: string
    sql: ${TABLE}.review_id ;;
    description: "The unique id of the feedback, only unique per feedback type"
  }

  dimension: message {
    type: string
    sql: ${TABLE}.message ;;
    description: "Any message the client might have given to the feedback"
  }

  dimension: team {
    type: string
    sql: ${TABLE}.team ;;
    description: "Team the feedback is for"
  }

  dimension: type {
    type: string
    sql: ${TABLE}.type ;;
    description: "The type of this feedback."
  }

  dimension: has_ai_category {
    type: yesno
    sql: ${TABLE}.has_ai_category ;;
    description: "Boolean for the feedback message being classified by AI"
  }

  dimension: summary {
    type: string
    sql: ${TABLE}.summary ;;
    description: "AI summary of the feedback message"
  }

  dimension: category {
    type: string
    sql: ${TABLE}.category ;;
    description: "Assigned category by the model"
  }

  dimension: method_used {
    type: string
    sql: ${TABLE}.method_used ;;
    description: "AI Method for categorising the message"
  }

  dimension: saved_at {
    type: date
    sql: ${TABLE}.saved_at ;;
    description: "Timestamp for message classification"
  }

#}

  measure: count {
    type: count
    drill_fields: [message, review_id, category, type, team]
  }

}
