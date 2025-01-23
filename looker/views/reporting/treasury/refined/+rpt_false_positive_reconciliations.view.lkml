include: "../base/rpt_false_positive_reconciliations.view.lkml"
include: "/looker/views/dbt_treasury/base/fact_treasury_transactions.view.lkml"

#include: "/looker/views/fintech/treasury/base/fact_treasury_transactions.view.lkml"

view: +rpt_false_positive_reconciliations {

##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date: 2024-01-17
## Updated date: 2024-01-17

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

##################
#---DIMENSIONS---#
##################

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
  measure: count_errors {
    type:  count_distinct
    description: "Count distinct of errors (count of false_positive_reconciliation_id)"
    sql: ${false_positive_reconciliation_id};;
  }
  measure: count_false_positive_transactions {
    type:  count_distinct
    label: "Count False positive transactions"
    description: "Count distinct of financial_transaction_id"
    sql: ${id};;
  }
  measure: sum_false_positive_amount_usd {
    type: sum
    value_format_name: currency_value_format
    description: "Sum of false positive usd amount"
    sql: ${usd_amount};;
  }
  measure: total_transactions {
    type:  count_distinct
    label: "Count transactions"
    description: "Count distinct of financial_transaction_id"
    sql: ${all_transactions.financial_transaction_id};;
  }
  measure: perc_false_positive_transactions {
    type:  number
    value_format_name: percent_2
    description: "count_false_positive_transactions / total_transactions"
    sql: ${count_false_positive_transactions} / ${total_transactions};;
  }
  measure: perc_transactions_without_errors {
    type:  number
    value_format_name: percent_2
    description: "1 - ${perc_false_positive_transactions}"
    sql: 1 - ${perc_false_positive_transactions} ;;
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{

#}
}
