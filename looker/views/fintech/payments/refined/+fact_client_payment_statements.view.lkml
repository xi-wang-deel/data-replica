include: "../base/fact_client_payment_statements.view.lkml"
view: +fact_client_payment_statements {


##################
#---VIEW ADMIN---#
##################

## Owner: Elia Ficapal
## Created date: 04/03/25;;
## Updated date: 04/03/25;;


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

#################
#--- MEASURES ---#
#################

#{

  #### General ####
  #{

  measure: count_payment_statements {
    group_label: "Count"
    type: count_distinct
    sql: ${payment_statement_id} ;;
    description: "count distinct of payment_statement_id"
  }

  measure: count_organizations {
    group_label: "Count"
    type: count_distinct
    sql: ${organization_id} ;;
    description: "count distinct of organization_id"
  }
  #}

  ####  LC ####
  #{

  measure: sum_actual_amount_paid {
    type: sum
    group_label: "Local Currency Sum"
    sql: ${actual_amount_paid};;
    value_format_name: decimal_2
  }

  measure: sum_payment_processing_fee {
    type: sum
    group_label: "Local Currency Sum"
    sql: ${payment_processing_fee};;
    value_format_name: decimal_2
  }

  measure: sum_allocated_amount {
    type: sum
    group_label: "Local Currency Sum"
    sql: ${allocated_amount};;
    value_format_name: decimal_2
  }

  measure: sum_payment_amount_due {
    type: sum
    group_label: "Local Currency Sum"
    sql: ${payment_amount_due};;
    value_format_name: decimal_2
  }

  measure: sum_payment_amount {
    type: sum
    group_label: "Local Currency Sum"
    sql: ${payment_amount};;
    value_format_name: decimal_2
  }

  measure: sum_amount {
    type: sum
    group_label: "Local Currency Sum"
    sql: ${amount};;
    value_format_name: decimal_2
  }

  measure: sum_reconciled_amount {
    type: sum
    group_label: "Local Currency Sum"
    sql: ${reconciled_amount};;
    value_format_name: decimal_2
  }

  measure: sum_payment_balance_amount {
    type: sum
    group_label: "Local Currency Sum"
    sql: ${payment_balance_amount};;
    value_format_name: decimal_2
  }

  measure: sum_deel_fee {
    type: sum
    group_label: "Local Currency Sum"
    sql: ${deel_fee};;
    value_format_name: decimal_2
  }

  measure: sum_exchange_fee {
    type: sum
    group_label: "Local Currency Sum"
    sql: ${exchange_fee};;
    value_format_name: decimal_2
  }

  measure: sum_payment_adjustment_amount {
    type: sum
    group_label: "Local Currency Sum"
    sql: ${payment_adjustment_amount};;
    value_format_name: decimal_2
  }

  #}

  ####  USD ####
  #{

  measure: sum_payment_amount_usd {
    type: sum
    group_label: "USD Sum"
    value_format_name: usd
    sql: ${payment_amount_usd};;
  }

  measure: sum_payment_amount_due_usd {
    type: sum
    group_label: "USD Sum"
    value_format_name: usd
    sql: ${payment_amount_due_usd};;
  }

  measure: sum_reconciled_amount_usd {
    type: sum
    group_label: "USD Sum"
    value_format_name: usd
    sql: ${reconciled_amount_usd};;
  }

  measure: sum_fx_exchange_fee_usd {
    type: sum
    group_label: "USD Sum"
    value_format_name: usd
    sql: ${reconciled_amount_usd};;
  }

  measure: sum_payment_adjustment_amount_usd {
    type: sum
    group_label: "USD Sum"
    value_format_name: usd
    sql: ${payment_adjustment_amount_usd};;
  }

  measure: sum_not_fully_reconciled_payment_amount_due_usd {
    type: sum
    group_label: "USD Sum"
    value_format_name: usd
    sql: ${payment_amount_due_usd};;
    filters: [reconciliation_status: "-FULLY_RECONCILED"]
    description: "Sum of payment_amount_due_usd where reconciliation_status != FULLY_RECONCILED or null"
  }

  measure: sum_not_fully_reconciled_reconciled_amount_usd {
    type: sum
    group_label: "USD Sum"
    value_format_name: usd
    sql: ${reconciled_amount_usd};;
    filters: [reconciliation_status: "-FULLY_RECONCILED"]
    description: "Sum of reconciled_amount_usd where reconciliation_status = FULLY_RECONCILED or null"
  }

  measure: sum_unallocated_amount_usd {
    type: sum
    group_label: "USD Sum"
    value_format_name: usd
    sql:${payment_amount_due_usd}-${reconciled_amount_usd};;
    filters: [reconciliation_status: "-FULLY_RECONCILED"]
    description: "Sum of the difference between payment_amount_due_usd and reconciled_amount_usd where reconciliation_status !=#FULLY_RECONCILED or null"
  }

  #}

  ####  Count measures ####
  #{

  measure: count_not_fully_reconciled_payment_statements {
    type: count_distinct
    group_label: "Count"
    sql: ${payment_statement_id};;
    filters: [reconciliation_status: "-FULLY_RECONCILED"]
    description: "count distinct of payment_statement_id where reconciliation_status = FULLY_RECONCILED"
  }

  #}

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
