view: deel_mobility_ai_document_reviews {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_mobility.deel_mobility_ai_document_reviews
   -- if prod -- analytics.dbt_mobility.deel_mobility_ai_document_reviews
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_DIEZ' ;;
## Created date:05/16/24;;
## Updated date:05/16/24;;
## Description:'';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: document_review_ai_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.document_review_ai_id ;;
    description: "unique id for the record"
  }

  dimension: document_id {
    type: string
    sql: ${TABLE}.document_id ;;
    description: "Unique ID for the record"
  }

  dimension: updated_by_id {
    type: string
    sql: ${TABLE}.updated_by_public_profile_id ;;
    description: "Id of the user who updated the review"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "status of the record"
  }

  dimension: rejection_reason {
    type: string
    sql: ${TABLE}.rejection_reason ;;
    description: "reason for document review rejection"
  }

  dimension: number_of_attempts {
    type: number
    sql: ${TABLE}.number_of_attempts ;;
    description: "Number of attempts that the user did before final decision"
  }

  dimension: was_approved_by_ai {
    type: yesno
    sql: ${TABLE}.was_approved_by_ai ;;
    description: "boolean for whether the document was approved by AI"
  }

  dimension: ai_result {
    type: string
    sql: ${TABLE}.ai_result ;;
    description: "String indicating if AI correctly verified the document"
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
    description: "timestamp for record creation"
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
    description: "timestamp for last record update"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}
