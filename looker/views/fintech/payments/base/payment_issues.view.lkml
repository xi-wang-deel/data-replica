view: payment_issues {
  sql_table_name:
   -- if dev -- dev_analytics.payments.payment_issues
   -- if prod -- analytics.payments.payment_issues
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARC_BALLBE' ;;
## Created date: 2025-01-21;;
## Updated date: 2025-01-21;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: payment_issue_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.payment_issue_id ;;
    description: "Primary uuid key."
  }

  dimension: payment_id {
    type: string
    group_label: "Original Payment"
    sql: ${TABLE}.payment_id ;;
    description: "References the payment (from the payments.Payments table) for which issue is belonging."
  }

  dimension: profile_id {
    type: string
    sql: ${TABLE}.profile_id ;;
    description: "Worker Profile ID"
  }

  dimension: assignee_email {
    type: string
    sql: ${TABLE}.assignee_email ;;
    description: "Email of the user assigned to the task related to the payment issue"
  }

  dimension: recall_transaction_id {
    type: string
    group_label: "Recall Transaction"
    sql: ${TABLE}.recall_transaction_id ;;
    description: "ID of the recall transaction"
  }

  dimension: provisional_credit_in_transaction_id {
    type: string
    group_label: "Provisional Credit IN"
    sql: ${TABLE}.provisional_credit_in_transaction_id ;;
    description: "ID of the provisional credit IN transaction"
  }

  dimension: provisional_credit_out_transaction_id {
    type: string
    group_label: "Provisional Credit OUT"
    sql: ${TABLE}.provisional_credit_out_transaction_id ;;
    description: "ID of the provisional credit OUT transaction"
  }

  dimension: status {
    type: string
    sql: ${TABLE}.status ;;
    description: "Status of the issue."
  }

  dimension: recall_status {
    type: string
    group_label: "Recall Transaction"
    sql: ${TABLE}.recall_status ;;
    description: "Recall status of the issue."
  }

  dimension: payment_status {
    type: string
    group_label: "Original Payment"
    sql: ${TABLE}.payment_status ;;
    description: "Status of the payment that originated the issue"
  }

  dimension: payment_provider {
    type: string
    group_label: "Original Payment"
    sql: ${TABLE}.payment_provider ;;
    description: "Provider of the payment that originated the issue"
  }

  dimension: payment_currency {
    type: string
    group_label: "Original Payment"
    sql: ${TABLE}.payment_currency ;;
    description: "Currency of the payment that originated the issue"
  }

  dimension: payment_country {
    type: string
    group_label: "Original Payment"
    sql: ${TABLE}.payment_country ;;
    description: "Country of the address of the payment that originated the issue"
  }

  dimension: recall_currency {
    type: string
    group_label: "Recall Transaction"
    sql: ${TABLE}.recall_currency ;;
    description: "Currency of the recall transaction "
  }

  dimension: provisional_credit_in_currency {
    type: string
    group_label: "Provisional Credit IN"
    sql: ${TABLE}.provisional_credit_in_currency ;;
    description: "Currency of the provisional credit IN transaction "
  }

  dimension: provisional_credit_out_currency {
    type: string
    group_label: "Provisional Credit OUT"
    sql: ${TABLE}.provisional_credit_out_currency ;;
    description: "Currency of the provisional credit OUT transaction "
  }

  dimension: payment_amount {
    type: number
    group_label: "Original Payment"
    sql: ${TABLE}.payment_amount ;;
    description: "Amount in LC of the payment that originated the issue"
    value_format_name: decimal_2
  }

  dimension: payment_amount_usd {
    type: number
    group_label: "Original Payment"
    sql: ${TABLE}.payment_amount_usd ;;
    description: "Amount in USD of the payment that originated the issue"
    value_format_name: usd
  }

  dimension: recall_amount {
    type: number
    group_label: "Recall Transaction"
    sql: ${TABLE}.recall_amount ;;
    description: "Amount in local currency of the recall transaction"
    value_format_name: decimal_2
  }

  dimension: recall_amount_usd {
    type: number
    group_label: "Recall Transaction"
    sql: ${TABLE}.recall_amount_usd ;;
    description: "Amount in USD of the recall transaction"
    value_format_name: usd
  }

  dimension: provisional_credit_in_amount {
    type: number
    group_label: "Provisional Credit IN"
    sql: ${TABLE}.provisional_credit_in_amount ;;
    description: "Amount in local currency of the provisional credit IN transaction"
    value_format_name: decimal_2
  }

  dimension: provisional_credit_in_amount_usd {
    type: number
    group_label: "Provisional Credit IN"
    sql: ${TABLE}.provisional_credit_in_amount_usd ;;
    description: "Amount in USD of the provisional credit IN transaction"
    value_format_name: usd
  }

  dimension: provisional_credit_out_amount {
    type: number
    group_label: "Provisional Credit OUT"
    sql: ${TABLE}.provisional_credit_out_amount ;;
    description: "Amount in local currency of the provisional credit OUT transaction"
    value_format_name: decimal_2
  }

  dimension: provisional_credit_out_amount_usd {
    type: number
    group_label: "Provisional Credit OUT"
    sql: ${TABLE}.provisional_credit_out_amount_usd ;;
    description: "Amount in USD of the provisional credit OUT transaction"
    value_format_name: usd
  }

  dimension: balance_usd_after_provisional_credit_out {
    type: number
    sql: ${TABLE}.balance_usd_after_provisional_credit_out ;;
    description: "Contractor Balance in USD after the Provisional Credit is reverted"
  }

  dimension: is_eligible_for_provisional_credit {
    type: string
    sql:  case
            when ${TABLE}.is_eligible_for_provisional_credit = true then 'Yes'
            when ${TABLE}.is_eligible_for_provisional_credit = false then 'No' end  ;;
    description: "True if payment is eligible for provisional credit.
                  False if payment is not eligible.
                  Null when no decision has been taken regarding provisional credit"
  }

  dimension_group: issue_created {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "Time of creation of the payment issue"
  }

  dimension_group: payment {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      year
    ]
    sql: ${TABLE}.payment_created_at ;;
    description: "Time of creation of the payment that originated the issue"
  }

  dimension_group: recall {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      year
    ]
    sql: ${TABLE}.recall_created_at ;;
    description: "Time of creation of the recall transaction"
  }

  dimension_group: provisional_credit_in {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      year
    ]
    sql: ${TABLE}.provisional_credit_in_created_at ;;
    description: "Time of creation of the provisional credit IN transaction"
  }

  dimension_group: provisional_credit_out {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      year
    ]
    sql: ${TABLE}.provisional_credit_out_created_at ;;
    description: "Time of creation of the provisional credit OUT transaction"
  }

  dimension_group: next_client_payment_due {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      year
    ]
    sql: ${TABLE}.next_client_payment_due_at ;;
    description: "Time of the next client payment scheduled. Can be null as there are contracts that don't have recurrent scheduled payments (payg, milestones...)"
  }

#}

}
