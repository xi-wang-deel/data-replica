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
    sql: ${is_financial_transaction_duplicated} = 'no' and ${is_duplicated_ipt} = 'no' and ${status} = 'no_issues_allocation_amount' and ${allocation_status} = 'FULLY_ALLOCATED';;
    description: "When there is not duplication in financial transaction and invoice payment transaction + no_issues_allocation_amount and the allocation_status is fully allocated"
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

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
