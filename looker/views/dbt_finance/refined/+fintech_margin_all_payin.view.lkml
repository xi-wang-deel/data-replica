include: "/looker/views/dbt_finance/base/fintech_margin_all_payin.view.lkml"

view: +fintech_margin_all_payin {

##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date: 2024-07-15
## Updated date: 2024-07-15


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
  measure: total_fintech_revenue_usd {
    type: sum
    group_label: "Revenue"
    value_format_name: currency_value_format
    sql: ${fintech_revenue_usd} ;;
  }
  measure: total_amount {
    type: sum
    value_format_name: currency_value_format
    sql: ${amount} ;;
  }
  measure: total_amount_usd {
    type: sum
    value_format_name: currency_value_format
    sql: ${amount_usd} ;;
  }
  measure: total_payment_amount {
    type: sum
    value_format_name: currency_value_format
    sql: ${payment_amount} ;;
  }
  measure: total_payment_amount_usd {
    type: sum
    value_format_name: currency_value_format
    sql: ${payment_amount_usd} ;;
  }
  measure: total_fx_payin_spread_usd {
    type: sum
    group_label: "Revenue"
    value_format_name: currency_value_format
    sql: ${fx_payin_spread_usd} ;;
  }
  measure: total_payin_provider_fixed_revenue_usd {
    type: sum
    group_label: "Revenue"
    value_format_name: currency_value_format
    sql: ${payin_provider_fixed_revenue_usd} ;;
  }
  measure: total_provider_variable_revenue_usd {
    type: sum
    group_label: "Revenue"
    value_format_name: currency_value_format
    sql: ${provider_variable_revenue_usd} ;;
  }
  measure: total_payment_fees_revenue_usd {
    type: sum
    group_label: "Revenue"
    value_format_name: currency_value_format
    sql: ${payment_fees_revenue_usd} ;;
  }
  measure: total_late_payment_fee_revenue_usd {
    type: sum
    group_label: "Revenue"
    value_format_name: currency_value_format
    sql: ${late_payment_fee_revenue_usd} ;;
  }
  measure: total_service_fees_revenue_usd {
    type: sum
    group_label: "Revenue"
    value_format_name: currency_value_format
    sql: ${service_fees_revenue_usd} ;;
  }
  measure: total_shield_revenue_usd {
    type: sum
    group_label: "Revenue"
    value_format_name: currency_value_format
    sql: ${shield_revenue_usd} ;;
  }
  #}
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
