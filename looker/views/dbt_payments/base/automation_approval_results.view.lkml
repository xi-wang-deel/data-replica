view: automation_approval_results {
  sql_table_name:
   -- if dev -- dev_analytics.payments.automation_approval_results
   -- if prod -- analytics.payments.automation_approval_results
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Bohdan Karasov ;;
## Created date: 10/21/24;;
## Updated date: 10/21/24;;
## Description: This model is for surfacing the auto-pay automation approval results data in the Analytics database. ;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: automation_approval_result_id {
    type: number
    primary_key: yes
    sql: ${TABLE}.automation_approval_result_id ;;
    description: "Primary key"
  }

  dimension: rule_id {
    type: number
    sql: ${TABLE}.rule_id ;;
    description: "References public.automationrules.id"
  }

  dimension: resource_id {
    type: number
    sql: ${TABLE}.resource_id ;;
    description: "Reference to the resource where the automation was ran on, it could be an invoice, advance, payment notification and so on"
  }

  dimension: previous_payment_id {
    type: number
    sql: ${TABLE}.previous_payment_id ;;
    description: "Payment id of the previous payment"
  }

  dimension: previous_payment_status {
    type: string
    sql: ${TABLE}.previous_payment_status ;;
    description: "Payment status of the previous payment"
  }

  dimension: last_payment_attempt_status {
    type: string
    sql: ${TABLE}.last_payment_attempt_status ;;
    description: "Status of the last payment attempt"
  }

  dimension: rejection_reason {
    type: string
    sql: ${TABLE}.rejection_reason ;;
    description: "Message explaining why the automation was rejected"
  }

  dimension: limit_in_usd {
    type: number
    sql: ${TABLE}.limit_in_usd ;;
    description: "Limit in USD"
  }

  dimension: payment_amount_in_usd {
    type: number
    sql: ${TABLE}.payment_amount_in_usd ;;
    description: "Payment amount in USD"
  }

  dimension: is_success {
    type: yesno
    sql: ${TABLE}.is_success ;;
    description: "If the automation approval was successful or not"
  }

  dimension: is_previous_invoice_paid_or_first_time {
    type: yesno
    sql: ${TABLE}.is_previous_invoice_paid_or_first_time ;;
    description: "Whether or not the previous invoice was paid or was first time"
  }

  dimension: has_at_least_one_child_invoice {
    type: yesno
    sql: ${TABLE}.has_at_least_one_child_invoice ;;
    description: "Whether or not there is at least one child invoice"
  }

  dimension: has_eor_in_team {
    type: yesno
    sql: ${TABLE}.has_eor_in_team ;;
    description: "Whether or not eor is in team"
  }

  dimension: has_final_payments {
    type: yesno
    sql: ${TABLE}.has_final_payments ;;
    description: "Whether or not has final payments"
  }

  dimension: has_only_one_team {
    type: yesno
    sql: ${TABLE}.has_only_one_team ;;
    description: "Whether or not has only one team"
  }

  dimension: is_first_attempt_or_last_attempt_succeeded {
    type: yesno
    sql: ${TABLE}.is_first_attempt_or_last_attempt_succeeded ;;
    description: "Whether or not first attempt or last attempt succeeded"
  }

  dimension: is_root_invoice {
    type: yesno
    sql: ${TABLE}.is_root_invoice ;;
    description: "Whether or not is root invoice"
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
    description: "Timestamp when the record was created"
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
    description: "Timestamp when the record was last updated"
  }

#}

}
