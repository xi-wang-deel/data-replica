include: "/looker/views/dbt_finance/base/intercompany_transactions.view.lkml"

view: +intercompany_transactions {


##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date: 2023-12-26
## Updated date: 2023-12-26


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
  measure: sum_buyer_fixed_fee_usd {
    type: sum
    group_label: "Buyer"
    description: "collection of all buyer fixed fees costs in USD, aggregated as a sum"
    sql: ${buyer_fixed_fee_usd} ;;
    value_format_name: currency_value_format
  }

  measure: sum_buyer_amount_usd {
    type: sum
    group_label: "Buyer"
    description: "Buyer amount in USD"
    sql: ${buyer_amount_usd} ;;
    value_format_name: currency_value_format
  }

  measure: sum_receiver_amount_usd {
    type: sum
    group_label: "Receiver"
    description: "recevier amount in USD"
    sql: ${receiver_amount_usd} ;;
    value_format_name: currency_value_format
  }

  measure: sum_receiver_fixed_fee_usd {
    type: sum
    group_label: "Receiver"
    description: "collection of all receiver fixed fees costs in USD, aggregated as a sum"
    sql: ${receiver_fixed_fee_usd} ;;
    value_format_name: currency_value_format
  }

  measure: sum_total_cost_usd {
    type: sum
    description: "aggregated sum of all costs included in transactions in USD"
    sql: ${total_costs_usd} ;;
    value_format_name: currency_value_format
  }

  measure: sum_unreconciled_amount_usd {
    type: sum
    description: "aggregated sum of all unreconciled amounts in USD"
    sql: ${unrec_amount_usd} ;;
    value_format_name: currency_value_format
  }

  measure: sum_conversion_fx_impact_receiver_usd {
    type: sum
    group_label: "Receiver"
    description: "aggreagated fx conversion impact cost in USD"
    sql: ${conversion_fx_impact_receiver_usd} ;;
    value_format_name: currency_value_format
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
