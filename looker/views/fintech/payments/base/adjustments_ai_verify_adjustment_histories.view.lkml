view: adjustments_ai_verify_adjustment_histories {
  sql_table_name:
   -- if dev -- dev_analytics.payments.adjustments_ai_verify_adjustment_histories
   -- if prod -- analytics.payments.adjustments_ai_verify_adjustment_histories
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Bohdan Karasov
## Created date: 01/28/25
## Updated date: 01/28/25
## Description: Table which stores the history of adjustments verified by AI Server

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: attachment_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.attachment_id ;;
    description: "Sequential primary key for the table"
  }

  dimension: adjustment_id {
    type: number
    sql: ${TABLE}.adjustment_id ;;
    description: "FK to adjustments"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Organization that the adjustment is related to"
  }

  dimension: result {
    type: string
    sql: ${TABLE}.result ;;
    description: "Status of adjustment after validation"
  }

  dimension: ai_server_response {
    type: string
    sql: ${TABLE}.ai_server_response ;;
    description: "Response received from ai server. Deprecated since 2025-01-22T15:43:32.694Z UTC. Check review failure reason instead"
  }

  dimension: category_regulation {
    type: string
    sql: ${TABLE}.category_regulation ;;
    description: "Category regulation containing the rules for reviewing an adjustment. Deprecated since 2025-01-22T15:43:32.694Z UTC. Check review failure reason instead"
  }

  dimension: review_method {
    type: string
    sql: ${TABLE}.review_method ;;
    description: "Method applied in the adjustment review"
  }

  dimension: review_failure_reason {
    type: string
    sql: ${TABLE}.review_failure_reason ;;
    description: "Reason why the adjustment cannot be reviewed automatically"
  }

  dimension_group: reviewed {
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
    sql: ${TABLE}.reviewed_at ;;
    description: "Date when the verification happened."
  }

#}

}
