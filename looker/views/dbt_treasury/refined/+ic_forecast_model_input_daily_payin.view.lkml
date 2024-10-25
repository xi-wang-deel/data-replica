include: "/looker/views/dbt_treasury/base/ic_forecast_model_input_daily_payin.view.lkml"

view: +ic_forecast_model_input_daily_payin {

##################
#---VIEW ADMIN---#
##################

## Owner: Antonin Janmot
## Created date: 2024-10-24
## Updated date: 2024-10-24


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

  measure: sum_payin_usd {
    label: "Payin Amount USD"
    type: sum
    value_format_name: currency_value_format
    sql: ${TABLE}.sum_payin_usd ;;
    description: "Actual payin for this agg_column and date."
  }

  measure: count_payin_contract {
    label: "Count Payin Contract"
    type: sum
    sql: ${TABLE}.count_payin_contract ;;
    description: "Count contract payed in for this agg_column and date."
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
