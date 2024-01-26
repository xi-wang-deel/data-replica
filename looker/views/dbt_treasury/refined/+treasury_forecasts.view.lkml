include: "/looker/views/dbt_treasury/base/treasury_forecasts.view.lkml"

view: +treasury_forecasts {

##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date: 2024-01-24
## Updated date: 2024-01-24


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

  dimension: amount {}
  dimension: amount_usd {}

#}

#################
#--- MEASURES ---#
#################

#{

  measure: sum_amount {
    type: sum
    value_format_name: million_thousand_value_format
    sql: ${amount} ;;
  }

  measure: avg_amount {
    type: average
    value_format_name: million_thousand_value_format
    sql: ${amount} ;;
  }

  measure: sum_amount_usd {
    type: sum
    value_format_name: million_thousand_value_format
    sql: ${amount_usd} ;;
  }

  measure: avg_amount_usd {
    type: sum
    value_format_name: million_thousand_value_format
    sql: ${amount_usd} ;;
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}



}
