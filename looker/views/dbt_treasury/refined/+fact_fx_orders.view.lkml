include: "/looker/views/dbt_treasury/base/fact_fx_orders.view.lkml"

view: +fact_fx_orders {

##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date: 2024-04-15
## Updated date: 2024-04-15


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
  measure: total_fx_orders {
    type: count_distinct
    value_format_name: decimal_0
    description: "Count of fx_orders"
    sql: ${fx_orders_id} ;;
  }
  measure: total_source_amount {
    type: sum
    value_format_name: currency_value_format
    description: "Sum of source amount."
    sql: ${source_amount} ;;
  }
    measure: total_destination_amount {
    type: sum
    value_format_name: negative_currency_value_format
    description: "Sum of destination amount."
    sql: ${destination_amount} ;;
  }
  measure: total_admin_fx_trades {
    type: count_distinct
    value_format_name: decimal_0
    label: "Total Admin FX Trades"
    description: "count of creator_type = 'Admin'"
    sql: iff(${creator_type} = 'Admin', ${fx_orders_id}, null) ;;
  }
  measure: total_admin_executed_tms_fx_trades {
    type: count_distinct
    value_format_name: decimal_0
    label: "Total Admin Executed TMS FX Trades"
    description: "count of is_fx_tms_executed = true"
    sql: iff(${is_fx_tms_executed}, ${fx_orders_id}, null) ;;
  }
  measure: perc_admin_executed_tms_fx_trades {
    type: number
    label: "% Admin Executed TMS FX trades"
    description: "total_admin_executed_tms_fx_trades / total_admin_fx_trades"
    value_format_name: percent_2
    sql: div0(${total_admin_executed_tms_fx_trades}, ${total_admin_fx_trades}) ;;
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}



}
