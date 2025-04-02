include: "../base/fact_payments_transaction_allocations.view.lkml"
view: +fact_payments_transaction_allocations {


##################
#---VIEW ADMIN---#
##################

## Owner: Elia Ficapal
## Created date: 2025-02-10
## Updated date: 2025-02-10


##################
#---PARAMETERS---#
##################

#{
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
  measure: count_payments_transaction_allocations {
    type: count_distinct
    sql: ${payments_transaction_allocations_id} ;;
    description: "count distinct of payments_transaction_allocations_id"
  }
  measure: count_payments_transactions {
    type: count_distinct
    sql: ${payments_transaction_id} ;;
    description: "count distinct of payments_transaction_id"
  }
  measure: count_invoices {
    type: count_distinct
    sql: ${invoice_id} ;;
    description: "count distinct of invoice_id"
  }
  #}

  ####  LC ####
  #{
  measure: sum_amount_allocated_to_balance {
    type: sum
    group_label: "Local Currency Sum"
    sql: ${amount_allocated_to_balance};;
  }
  measure: sum_amount_refunded {
    type: sum
    group_label: "Local Currency Sum"
    sql: ${amount_refunded};;
  }
  measure: sum_amount_allocated_to_ps {
    type: sum
    group_label: "Local Currency Sum"
    sql: ${amount_allocated_to_ps};;
  }
  measure: sum_amount_allocated_to_ps_automatically_reconciled {
    type: sum
    group_label: "Local Currency Sum"
    sql: ${amount_allocated_to_ps};;
    filters: [is_automatically_reconciled: "yes"]
  }
  #}

  ####  USD ####
  #{
  measure: sum_amount_allocated_to_balance_usd {
    type: sum
    group_label: "USD Sum"
    value_format_name: usd
    sql: ${amount_allocated_to_balance_usd};;
  }
  measure: sum_amount_refunded_usd {
    type: sum
    group_label: "USD Sum"
    value_format_name: usd
    sql: ${amount_refunded_usd};;
  }
  measure: sum_amount_allocated_to_ps_usd {
    type: sum
    group_label: "USD Sum"
    value_format_name: usd
    sql: ${amount_allocated_to_ps_usd};;
  }
  measure: sum_amount_allocated_to_ps_usd_automatically_reconciled {
    type: sum
    group_label: "USD Sum"
    value_format_name: usd
    sql: ${amount_allocated_to_ps_usd};;
    filters: [is_automatically_reconciled: "yes"]
  }
  measure: sum_amount_allocated_to_ps_usd_manually_reconciled {
    type: sum
    group_label: "USD Sum"
    value_format_name: usd
    sql: ${amount_allocated_to_ps_usd};;
    filters: [is_automatically_reconciled: "no"]
  }
  measure: pct_amount_allocated_to_ps_usd_automatically_reconciled {
    type: number
    group_label: "USD Sum"
    value_format_name: percent_2
    sql: DIV0(${sum_amount_allocated_to_ps_usd_automatically_reconciled},${sum_amount_allocated_to_ps_usd});;
  }
  measure: sum_amount_allocated_to_ps_usd_manually_reconciled {
    type: sum
    group_label: "USD Sum"
    value_format_name: currency_value_format
    sql: ${amount_allocated_to_ps_usd};;
    filters: [is_automatically_reconciled: "no"]
  }
  measure: pct_amount_allocated_to_ps_usd_manually_reconciled {
    type: number
    group_label: "USD Sum"
    value_format_name: percent_2
    sql: DIV0(${sum_amount_allocated_to_ps_usd_manually_reconciled},${sum_amount_allocated_to_ps_usd});;
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
