include: "/looker/views/dbt_treasury/base/ic_forecast_model_output_daily_payin.view.lkml"

view: +ic_forecast_model_output_daily_payin {

##################
#---VIEW ADMIN---#
##################

## Owner: Antonin Janmot
## Created date: 2024-09-19
## Updated date: 2024-09-19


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

  measure: sum_forecast_usd {
    label: "One Day Forecast Amount USD"
    type: sum
    value_format_name: currency_value_format
    sql: forecast_usd ;;
    description: "Forecasted payin value for this date, agg_type and agg_column, payment_cycle_scale, contract_type, forecast_type, is_eom_peak_heuristic."
  }

  measure: data_freshness {
    type: min
    group_label: "Metadata"
    description: "Data freshness calculated based on the most recent update from the model, in hours"
    value_format_name: decimal_1
    sql: datediff(minute, ${TABLE}.saved_at, CURRENT_TIMESTAMP()) / 60 ;;
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
