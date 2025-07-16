include: "../base/unreconciled_transactions_breakdown_changes.view.lkml"

view: +unreconciled_transactions_breakdown_changes {


##################
#---VIEW ADMIN---#
##################

## Owner:'Antonin Janmot' ;;
## Created date: 2025-05-22 ;;
## Updated date: 2025-06-03 ;;
## Description: '' ;;


##################
#---PARAMETERS---#
##################

#{

#}

############
#---SETS---#
############

#{

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

#}

##################
#--- MEASURES ---#
##################

#{

    measure: total_n_transactions {
      type: sum
      sql: ${n_transactions} ;;
      description: "Total number of transactions for the org"
      value_format_name: decimal_0
    }

    measure: total_transactions_amount_usd {
      type: sum
      group_label: " Payment Transaction"
      sql: ${transactions_amount_usd} ;;
      description: "Total payment amount included in the PS, in USD"
      value_format_name: decimal_2
    }

    measure: total_amount_allocated_to_ps_usd {
      type: sum
      group_label: " Payment Transaction"
      sql: ${amount_allocated_to_ps_usd} ;;
      description: "Total amount allocated to the PS from payment transactions"
      value_format_name: decimal_2
    }

    measure: total_amount_allocated_to_balance_usd {
      type: sum
      group_label: " Payment Transaction"
      sql: ${amount_allocated_to_balance_usd} ;;
      description: "Total amount allocated to the balance from payment transactions"
      value_format_name: decimal_2
    }

    measure: total_amount_refunded_usd {
      type: sum
      group_label: " Payment Transaction"
      sql: ${amount_refunded_usd} ;;
      description: "Total amount refunded from payment transactions"
      value_format_name: decimal_2
    }

    measure: total_not_fully_allocated_amount_to_ps_usd {
      type: sum
      group_label: " Payment Transaction"
      sql: ${not_fully_allocated_amount_to_ps_usd} ;;
      description: "Total amount not fully allocated to the PS"
      value_format_name: decimal_2
    }

    measure: total_not_fully_allocated_amount_usd {
      type: sum
      group_label: " Payment Transaction"
      sql: ${not_fully_allocated_amount_usd} ;;
      description: "Total amount not fully allocated"
      value_format_name: decimal_2
    }

    measure: total_not_fully_allocated_transactions {
      type: sum
      group_label: " Payment Transaction"
      sql: ${not_fully_allocated_transactions} ;;
      description: "Total number of not fully allocated transactions"
      value_format_name: decimal_0
    }

    measure: total_amount_to_be_allocated_usd {
      type: sum
      group_label: " Payment Transaction"
      sql: ${amount_to_be_allocated_usd} ;;
      description: "Total amount to be allocated, as it hasn't been allocated yet"
      value_format_name: decimal_2
    }

    measure: total_payment_transaction_delta {
      type: sum
      group_label: " Payment Transaction"
      sql: ${payment_transaction_delta} ;;
      description: "Total difference between transaction amounts and allocations"
      value_format_name: decimal_2
    }

    measure: total_payment_adjustment_amount_usd {
      type: sum
      group_label: " Payment Statement"
      sql: ${payment_adjustment_amount_usd} ;;
      description: "Total adjustment amount included in the PS, in USD"
      value_format_name: decimal_2
    }

    measure: total_payment_amount_due_usd {
      type: sum
      group_label: " Payment Statement"
      sql: ${payment_amount_due_usd} ;;
      description: "Total due amount included in the PS, in USD"
      value_format_name: decimal_2
    }

    measure: total_payment_amount_usd {
      type: sum
      group_label: " Payment Statement"
      sql: ${payment_amount_usd} ;;
      description: "Total payment amount included in the PS, in USD"
      value_format_name: decimal_2
    }

    measure: total_delta {
      type: sum
      sql: ${delta} ;;
      description: "Total delta between what was paid and what is explained"
      value_format_name: decimal_2
    }

    measure: total_unallocated_amount_usd {
      type: sum
      group_label: " Payment Statement"
      sql: ${unallocated_amount_usd} ;;
      description: "Total unallocated amount"
      value_format_name: decimal_2
    }

    measure: total_not_fully_reconciled_payment_statements {
      type: sum
      group_label: " Payment Statement"
      sql: ${not_fully_reconciled_payment_statements} ;;
      description: "Total number of payment statements that are not fully reconciled"
      value_format_name: decimal_0
    }

    measure: average_payment_transaction_delta_perc_over_total_transactions_amount {
      type: average
      group_label: " Payment Transaction"
      sql: ${payment_transaction_delta_perc_over_total_transactions_amount} ;;
      description: "Average percentage of the delta value over the total value of the transactions"
      value_format_name: percent_2
    }

    measure: average_delta_perc_over_payment_due_amount {
      type: average
      sql: ${delta_perc_over_payment_due_amount} ;;
      description: "Average percentage of the delta value over the payment amount due"
      value_format_name: percent_2
    }

#}

############################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
############################################

#{
#}

}
