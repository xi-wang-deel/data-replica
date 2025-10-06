include: "../base/payment_issues.view.lkml"
view: +payment_issues {


##################
#---VIEW ADMIN---#
##################

## Owner:'Marc Ballbé' ;;
## Created date: 2025-01-21 ;;
## Updated date: 2025-02-20 ;;
## Description: 'This view contains information about the payment issues raised, the original payment and the corresponding recalls and provisional credit transactions (if there are any)' ;;


##################
#---PARAMETERS---#
##################

#{

#}

############
#---SETS---#
############

#{
  set: drill_details {
    fields: [
      payment_issue_id,
      payment_id,
      profile_id,
      payment_amount_usd,
      payment_amount,
      payment_currency,
      is_eligible_for_provisional_credit,
      fact_ops_workbench_tasks.task_id,
      fact_ops_workbench_tasks.admin_link,
      fact_ops_workbench_tasks.name,
      fact_ops_workbench_tasks.assignee_email,
      fact_ops_workbench_tasks.country
    ]
  }

  set: recall_details {
    fields: [
      payment_issue_id,
      assignee_email,
      payment_id,
      profile_id,
      payment_amount_usd,
      payment_amount,
      payment_currency,
      payment_country,
      payment_provider,
      is_eligible_for_provisional_credit,
      recall_status,
      recall_amount_usd,
      recall_date
    ]
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
  dimension: is_provisional_credit_reversed {
    type: yesno
    sql: ${status} = 'CLOSED' and ${is_eligible_for_provisional_credit} and ${recall_status} = 'UNSUCESSFULL';;
    description: "Provisional credit is reversed when the recall is unsuccessfull"
  }
#}

##################
#--- MEASURES ---#
##################

#{
  measure: count_issues {
    type: count_distinct
    sql:  ${payment_issue_id} ;;
    description: "Distinct count of payment_issue_id"
    value_format_name: decimal_0
    drill_fields: [drill_details*]
  }

  measure: count_payments {
    type: count_distinct
    sql:  ${payment_id} ;;
    description: "Distinct count of payment_id"
    value_format_name: decimal_0
    drill_fields: [drill_details*]
  }

  measure: count_recalls {
    type: count_distinct
    sql:  ${payment_issue_id} ;;
    filters: [recall_status: "-null"]
    description: "Count Recalls"
    group_label: "Recalls"
    value_format_name: decimal_0
    drill_fields: [recall_details*]
  }

  measure: count_successfull_recalls {
    type: count_distinct
    sql:  ${payment_issue_id} ;;
    filters: [recall_status: "SUCESSFULL"]
    description: "Count of Successfull Recalls"
    group_label: "Recalls"
    value_format_name: decimal_0
  }

  measure: count_unsuccessfull_recalls {
    type: count_distinct
    sql:  ${payment_issue_id} ;;
    filters: [recall_status: "UNSUCESSFULL"]
    description: "Count of unsuccessfull Recalls"
    group_label: "Recalls"
    value_format_name: decimal_0
  }

  measure: sum_provisional_credit_in_usd {
    type: sum
    sql:  ${provisional_credit_in_amount_usd} ;;
    description: "Sum of provisional credit IN amount in USD"
    value_format_name: currency_value_format
    group_label: "Provisional Credit"
  }

  measure: sum_provisional_credit_out_usd {
    type: sum
    sql:  abs(${provisional_credit_in_amount_usd}) ;;
    description: "Sum of provisional credit OUT amount in USD"
    value_format_name: currency_value_format
    group_label: "Provisional Credit"
  }

  measure: count_provisional_credit_in_transactions {
    type: count_distinct
    sql:  ${provisional_credit_in_transaction_id} ;;
    description: "Count of Provisional Credit IN Transaction IDs"
    group_label: "Provisional Credit"
    value_format_name: decimal_0
  }

  measure: count_provisional_credit_out_transactions {
    type: count_distinct
    sql:  ${provisional_credit_out_transaction_id} ;;
    description: "Count of Provisional Credit OUT Transaction IDs"
    group_label: "Provisional Credit"
    value_format_name: decimal_0
  }

  measure: count_provisional_credits_reversed {
    type: count_distinct
    sql:  ${provisional_credit_in_transaction_id} ;;
    filters: [is_provisional_credit_reversed: "yes"]
    description: "Count of Provisional Credit Transactions that were reversed due to unsuccessful recall"
    group_label: "Provisional Credit"
    value_format_name: decimal_0
  }

  measure: sum_provisional_credit_reversed_usd {
    type: sum
    sql:  ${provisional_credit_out_amount_usd} ;;
    filters: [is_provisional_credit_reversed: "yes"]
    description: "Total Amount in USD of Provisional Credit that was reversed due to unsuccessful recall"
    group_label: "Provisional Credit"
  }

  measure: sum_balance_usd_after_provisional_credit_out {
    type: sum
    sql:  ${balance_usd_after_provisional_credit_out} ;;
    description: "Sum of balances after provisional credit OUT"
    value_format_name: currency_value_format
  }

#}

############################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
############################################

#{
#}

}
