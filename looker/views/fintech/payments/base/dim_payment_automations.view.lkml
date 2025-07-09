view: dim_payment_automations {
  sql_table_name:
   -- if dev -- dev_analytics.payments.dim_payment_automations
   -- if prod -- analytics.payments.dim_payment_automations
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'VISHAL_GANDHI' ;;
## Created date:06/16/25;;
## Updated date:06/16/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: payment_automation_id {
    type: string
    primary_key: yes
    sql: ${TABLE}.payment_automation_id ;;
    description: "sequential internal id"
  }

  dimension: payment_id {
    type: string
    sql: ${TABLE}.payment_id ;;
    description: "id of payment to automate, references payments.“Payment”"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "status of payment automation"
  }

  dimension: automation_result_message {
    type: string
    sql: ${TABLE}.automation_result_message ;;
    description: "message extracted from result json"
  }

  dimension: automation_result_name {
    type: string
    sql: ${TABLE}.automation_result_name ;;
    description: "name extracted from result json"
  }

  dimension: automation_result_reason {
    type: string
    sql: ${TABLE}.automation_result_reason ;;
    description: "reason extracted from result json"
  }

  dimension: automation_result_error_code {
    type: string
    sql: ${TABLE}.automation_result_error_code ;;
    description: "Automation error code"
  }

  dimension: is_initial_automation {
    type: yesno
    sql: ${TABLE}.is_initial_automation ;;
    description: "indicates if it is initial automation"
  }

  dimension: is_dry_run {
    type: yesno
    sql: ${TABLE}.is_dry_run ;;
    description: "binary payment automation type (dry run automations do not lead to actual payment initiation)"
  }

  dimension_group: initiation {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.initiation_date ;;
    description: "date when payment should be initiated"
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
    description: "created at timestamp of record"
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
    description: "timestamp in which record was updated at"
  }

  dimension: result {
    type: string
    sql: ${TABLE}.result ;;
    description: "free-form metadata on payment automation result"
  }

#}

}
