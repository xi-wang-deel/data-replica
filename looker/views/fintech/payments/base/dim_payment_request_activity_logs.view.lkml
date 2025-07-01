view: dim_payment_request_activity_logs {
  sql_table_name:
   -- if dev -- dev_analytics.payments.dim_payment_request_activity_logs
   -- if prod -- analytics.payments.dim_payment_request_activity_logs
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'VISHAL_GANDHI' ;;
## Created date:07/01/25;;
## Updated date:07/01/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: user_id {
    type: string
    sql: ${TABLE}.user_id ;;
    description: "id of the user responsible for the action. Default is -1: Platform"
  }

  dimension: payment_request_id {
    type: string
    sql: ${TABLE}.payment_request_id ;;
    description: "id of payment request that is linked to this activity log"
  }

  dimension: activity_log_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.activity_log_id ;;
    description: "sequential internal id"
  }

  dimension: message {
    type: string
    sql: ${TABLE}.message ;;
    description: "description of the action that occured on this payment request"
  }

  dimension: user_name {
    type: string
    sql: ${TABLE}.user_name ;;
    description: "name of the user responsible for the action. Defaul is -1: Platform"
  }

  dimension: action {
    type: string
    sql: ${TABLE}.action ;;
    description: "action that occured on this payment request"
  }

  dimension: occurrence {
    type: number
    sql: ${TABLE}.occurrence ;;
    description: "occurrence of similar events"
  }

  dimension_group: created {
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
    description: "creation date of this record"
  }

  dimension_group: updated {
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
    description: "update date of this record"
  }

#}

}
