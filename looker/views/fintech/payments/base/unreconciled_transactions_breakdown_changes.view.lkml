view: unreconciled_transactions_breakdown_changes {
  sql_table_name:
   -- if dev -- dev_analytics.payments.unreconciled_transactions_breakdown_changes
   -- if prod -- analytics.payments.unreconciled_transactions_breakdown_changes
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ANTONIN_JANMOT' ;;
## Created date:07/15/25;;
## Updated date:07/15/25;;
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
    description: "Surrogate key with unique combination of fields"
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Unique key"
  }

  dimension: date {
    type: date
    sql: ${TABLE}.date ;;
    description: "Date the snapshot was valid for"
  }

  dimension: has_paygroup_tag {
    type: yesno
    sql: ${TABLE}.has_paygroup_tag ;;
    description: "Boolean, whether the organization has pay group customer tag in the admin platform."
  }

  dimension: n_transactions {
    type: number
    sql: ${TABLE}.n_transactions ;;
    description: "Number of transactions for the org"
  }

  dimension: transactions_amount_usd {
    type: number
    group_label: " Payment Transaction"
    sql: ${TABLE}.transactions_amount_usd ;;
    description: "Toal payment amount included in the PS, in USD"
  }

  dimension: amount_allocated_to_ps_usd {
    type: number
    group_label: " Payment Transaction"
    sql: ${TABLE}.amount_allocated_to_ps_usd ;;
    description: "Total amount allocated to the PS from payment transactions"
  }

  dimension: amount_allocated_to_balance_usd {
    type: number
    group_label: " Payment Transaction"
    sql: ${TABLE}.amount_allocated_to_balance_usd ;;
    description: "Total amount allocated to the balance from payment transactions"
  }

  dimension: amount_refunded_usd {
    type: number
    group_label: " Payment Transaction"
    sql: ${TABLE}.amount_refunded_usd ;;
    description: "Total amount refunded from payment transactions"
  }

  dimension: not_fully_allocated_amount_to_ps_usd {
    type: number
    group_label: " Payment Transaction"
    sql: ${TABLE}.not_fully_allocated_amount_to_ps_usd ;;
    description: "Amount not fully allocated to the PS, using the is_not_fully_allocated flag"
  }

  dimension: not_fully_allocated_amount_usd {
    type: number
    group_label: " Payment Transaction"
    sql: ${TABLE}.not_fully_allocated_amount_usd ;;
    description: "Amount not fully allocated, using the is_not_fully_allocated flag"
  }

  dimension: not_fully_allocated_transactions {
    type: number
    group_label: " Payment Transaction"
    sql: ${TABLE}.not_fully_allocated_transactions ;;
    description: "Number of not fully allocated transactions"
  }

  dimension: amount_to_be_allocated_usd {
    type: number
    group_label: " Payment Transaction"
    sql: ${TABLE}.amount_to_be_allocated_usd ;;
    description: "Total amount to be allocated, as it hasn't been allocated yet, from payment transactions"
  }

  dimension: payment_transaction_delta {
    type: number
    group_label: " Payment Transaction"
    sql: ${TABLE}.payment_transaction_delta ;;
    description: "Difference between transactions_amount_usd and amount_allocated_to_ps_usd, amount_allocated_to_balance_usd, amount_refunded_usd and amount_to_be_allocated_usd"
  }

  dimension: payment_transaction_delta_perc_over_total_transactions_amount {
    type: number
    group_label: " Payment Transaction"
    sql: ${TABLE}.payment_transaction_delta_perc_over_total_transactions_amount ;;
    description: "Percentage of the delta value over the total value of the transactions for a specific payment statement"
  }

  dimension: not_fully_reconciled_payment_statements {
    type: number
    group_label: " Payment Statement"
    sql: ${TABLE}.not_fully_reconciled_payment_statements ;;
    description: "Number of payment statements in that are not fully reconciled"
  }

  dimension: unallocated_amount_usd {
    type: number
    sql: ${TABLE}.unallocated_amount_usd ;;
    description: "percentage of delta over total overdue amount"
  }

  dimension: payment_adjustment_amount_usd {
    type: number
    group_label: " Payment Statement"
    sql: ${TABLE}.payment_adjustment_amount_usd ;;
    description: "Adjustment amount included in the PS, in USD"
  }

  dimension: payment_amount_due_usd {
    type: number
    group_label: " Payment Statement"
    sql: ${TABLE}.payment_amount_due_usd ;;
    description: "Due amount included in the PS, in USD"
  }

  dimension: payment_amount_usd {
    type: number
    group_label: " Payment Statement"
    sql: ${TABLE}.payment_amount_usd ;;
    description: "Toal payment amount included in the PS, in USD"
  }

  dimension: delta {
    type: number
    sql: ${TABLE}.delta ;;
    description: "Delta between what was paid and what is explained"
  }

  dimension: delta_perc_over_payment_due_amount {
    type: number
    sql: ${TABLE}.delta_perc_over_payment_due_amount ;;
    description: "Percentage of the delta value over the payment amount due"
  }

#}

}
