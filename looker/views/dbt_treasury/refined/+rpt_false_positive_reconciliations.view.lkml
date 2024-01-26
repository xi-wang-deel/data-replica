include: "/looker/views/dbt_treasury/base/rpt_false_positive_reconciliations.view.lkml"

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
  measure: count_transactions {
    type:  count_distinct
    description: "Count distinct of financial_transaction_id"
    sql: ${id};;
  }
  measure: sum_amount_usd {
    type: sum
    value_format_name: currency_value_format
    description: "Sum of usd_amount"
    sql: ${usd_amount};;
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{

#}
}
