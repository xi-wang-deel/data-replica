include: "../base/invoice_payments_allocation.view.lkml"
view: +invoice_payments_allocation {


##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date: 2025-02-10
## Updated date: 2025-02-10


##################
#---PARAMETERS---#
##################

#{
  dimension: is_perfect_allocation {
    type: yesno
    group_label: " Booleans"
    sql: ${is_financial_transaction_duplicated} = 'no' and ${is_duplicated_ipt} = 'no' and ${status} = 'no_issues_allocation_amount';;
    description: "When there is not duplication in financial transaction and invoice payment transaction + no_issues_allocation_amount"
  }
#}

############
#---SETS---#
############

#{
  set: detail {
    fields: [
    ]
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
#}

#################
#--- MEASURES ---#
#################

#{

  #### General ####
  #{
  measure: count_payments_allocations {
    type: count_distinct
    sql: ${payments_transaction_allocations_id} ;;
    description: "count distinct of payments_transaction_allocations_id"
  }
  measure: count_invoice {
    type: count_distinct
    sql: ${invoice_id} ;;
    description: "count distinct of invoice_id"
  }
  #}

  ####  LC ####
  #{
  measure: sum_allocated_to_balance {
    type: sum
    group_label: "Local Currency Sum"
    value_format_name: million_thousand_value_format
    sql: ${allocated_to_balance};;
  }
  measure: sum_refunded_amount {
    type: sum
    group_label: "Local Currency Sum"
    value_format_name: million_thousand_value_format
    sql: ${refunded_amount};;
  }
  measure: sum_allocated_amount {
    type: sum
    group_label: "Local Currency Sum"
    value_format_name: million_thousand_value_format
    sql: ${allocated_amount};;
  }
  measure: sum_allocated_amount_automatically_reconciled {
    type: sum
    group_label: "Local Currency Sum"
    value_format_name: million_thousand_value_format
    sql: ${allocated_amount};;
    filters: [is_automatically_reconciled: "yes"]
  }
  measure: sum_total_allocated_to_invoices_amount {
    type: sum
    group_label: "Local Currency Sum"
    value_format_name: million_thousand_value_format
    sql: ${total_allocated_to_invoices_amount};;
  }
  measure: sum_tms_amount {
    type: sum
    group_label: "Local Currency Sum"
    value_format_name: million_thousand_value_format
    sql: ${tms_amount};;
  }
  measure: sum_tms_fee {
    type: sum
    group_label: "Local Currency Sum"
    value_format_name: million_thousand_value_format
    sql: ${tms_fee};;
  }
  measure: sum_total_allocated_amount {
    type: sum
    group_label: "Local Currency Sum"
    value_format_name: million_thousand_value_format
    sql: ${total_allocated_amount};;
  }
  measure: sum_to_be_allocated_amount {
    type: sum
    group_label: "Local Currency Sum"
    value_format_name: million_thousand_value_format
    sql: ${to_be_allocated_amount};;
  }
  #}

  ####  USD ####
  #{
  measure: sum_allocated_amount_usd {
    type: sum
    group_label: "USD Sum"
    value_format_name: currency_value_format
    sql: ${allocated_amount_usd};;
  }
  measure: sum_allocated_amount_usd_automatically_reconciled {
    type: sum
    group_label: "USD Sum"
    value_format_name: currency_value_format
    sql: ${allocated_amount_usd};;
    filters: [is_automatically_reconciled: "yes"]
  }
  measure: sum_allocated_amount_usd_manually_reconciled {
    type: sum
    group_label: "USD Sum"
    value_format_name: currency_value_format
    sql: ${allocated_amount_usd};;
    filters: [is_automatically_reconciled: "no"]
  }
  measure: pct_allocated_amount_usd_automatically_reconciled {
    type: number
    group_label: "USD Sum"
    value_format_name: percent_2
    sql: DIV0(${sum_allocated_amount_usd_automatically_reconciled},${sum_allocated_amount_usd});;
  }
  measure: sum_allocated_amount_usd_manually_reconciled {
    type: sum
    group_label: "USD Sum"
    value_format_name: currency_value_format
    sql: ${allocated_amount_usd};;
    filters: [is_automatically_reconciled: "no"]
  }
  measure: pct_allocated_amount_usd_manually_reconciled {
    type: number
    group_label: "USD Sum"
    value_format_name: percent_2
    sql: DIV0(${sum_allocated_amount_usd_manually_reconciled},${sum_allocated_amount_usd});;
  }
  measure: sum_tms_usd_amount {
    type: sum
    group_label: "USD Sum"
    value_format_name: currency_value_format
    sql: ${tms_usd_amount};;
  }
  measure: sum_tms_usd_fee {
    type: sum
    group_label: "USD Sum"
    value_format_name: currency_value_format
    sql: ${tms_usd_fee};;
  }
  measure: sum_reserved_funds_for_invoice {
    type: sum
    group_label: "USD Sum"
    value_format_name: currency_value_format
    sql: ${reserved_funds_for_invoice};;
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
