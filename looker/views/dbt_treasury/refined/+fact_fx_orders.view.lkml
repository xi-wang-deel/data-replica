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
  measure: total_tms_executed_fx_orders {
    type: count_distinct
    value_format_name: decimal_0
    description: "count of is_fx_tms_executed = true"
    sql: iff(${is_fx_tms_executed}, ${fx_orders_id}, null) ;;
  }
  measure: perc_tms_executed_fx_orders {
    type: number
    description: "total_tms_executed_fx_orders / total_fx_orders"
    value_format_name: percent_2
    sql: ${total_tms_executed_fx_orders} / ${total_fx_orders} ;;
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}



}
