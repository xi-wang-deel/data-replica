include: "/looker/views/dbt_finance/base/contract_deposits.view.lkml"

view: +contract_deposits {

##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date: 2024-10-08
## Updated date: 2024-10-08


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
    fields: []
  }
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
  dimension: was_any_deposit_collected {
    type: yesno
    sql: coalesce(${deposit_amount_usd} > 0, false) ;;
    description: "if contract had at least one deposit"
  }
#}

#################
#--- MEASURES ---#
#################

#{
  measure: sum_refund_amount_usd {
    type: sum
    value_format_name: currency_value_format
    description: "aggregated refund amount in USD for contract"
    sql: ${refund_amount_usd} ;;
  }

  measure: sum_refund_for_contract_termination_amount_usd {
    type: sum
    value_format_name: currency_value_format
    description: "final refund based on termination / end of contract"
    sql: ${refund_for_contract_termination_amount_usd} ;;
  }

  measure: sum_refund_before_contract_termination_amount_usd {
    type: sum
    value_format_name: currency_value_format
    description: "aggregated refund amount in USD before end of contract"
    sql: ${refund_before_contract_termination_amount_usd} ;;
  }

  measure: sum_deposit_standard_accrual_amount_usd {
    type: sum
    value_format_name: currency_value_format
    description: "aggregated standard accrual deposit amount in USD"
    sql: ${deposit_standard_accrual_amount_usd} ;;
  }

  measure: sum_deposit_refund_repayment_amount_usd {
    type: sum
    value_format_name: currency_value_format
    description: "aggregated refund returned amount in USD"
    sql: ${deposit_refund_repayment_amount_usd} ;;
  }

  measure: sum_deposit_standard_amount_usd {
    type: sum
    value_format_name: currency_value_format
    description: "aggregated standard deposit amount in USD"
    sql: ${deposit_standard_amount_usd} ;;
  }

  measure: sum_deposit_amount_usd {
    type: sum
    value_format_name: currency_value_format
    description: "aggregated deposit amount in USD for contract deposit position"
    sql: ${deposit_amount_usd} ;;
  }

  measure: sum_net_amount_usd {
    type: sum
    value_format_name: currency_value_format
    description: "aggregated deposit and refund amount in USD for contract net position"
    sql: ${net_amount_usd} ;;
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{

#}

}
