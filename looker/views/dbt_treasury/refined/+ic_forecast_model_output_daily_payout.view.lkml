include: "/looker/views/dbt_treasury/base/ic_forecast_model_output_daily_payout.view.lkml"

view: +ic_forecast_model_output_daily_payout {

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

  measure: sum_one_day_forecast_usd {
    label: "One Day Forecast Amount USD"
    type: sum
    value_format_name: currency_value_format
    sql: one_day_forecast_usd ;;
    description: "Forecasted payout value for this date, agg_type and agg_column."
  }

  measure: sum_three_day_forecast_usd {
    label: "Three Day Forecast Amount USD"
    type: sum
    value_format_name: currency_value_format
    sql: three_day_forecast_usd ;;
    description: "Forecasted payout value for this date and the 2 next days, agg_type and agg_column."
  }

  measure: sum_one_day_actual_usd {
    label: "One Day Actual Amount USD"
    type: sum
    value_format_name: currency_value_format
    sql: one_day_actual_usd ;;
    description: "Actual payout value for this date, agg_type and agg_column."
  }

  measure: sum_three_day_actual_usd {
    label: "Three Day Actual Amount USD"
    type: sum
    value_format_name: currency_value_format
    sql: three_day_actual_usd ;;
    description: "Actual payout value for this date and the 2 next days, agg_type and agg_column."
  }

  measure: sum_one_day_forecast_lc {
    label: "One Day Forecast Amount LC"
    type: sum
    value_format_name: million_thousand_value_format
    sql: one_day_forecast_lc ;;
    description: "Forecasted payout value for this date, agg_type and agg_column in LC."
  }

  measure: sum_three_day_forecast_lc {
    label: "Three Day Forecast Amount LC"
    type: sum
    value_format_name: million_thousand_value_format
    sql: three_day_forecast_lc ;;
    description: "Forecasted payout value for this date and the 2 next days, agg_type and agg_column in LC."
  }

  measure: sum_one_day_actual_lc {
    label: "One Day Actual Amount LC"
    type: sum
    value_format_name: million_thousand_value_format
    sql: one_day_actual_lc ;;
    description: "Actual payout value for this date, agg_type and agg_column in LC."
  }

  measure: sum_three_day_actual_lc {
    label: "Three Day Actual Amount LC"
    type: sum
    value_format_name: million_thousand_value_format
    sql: three_day_actual_lc ;;
    description: "Actual payout value for this date and the 2 next days, agg_type and agg_column in LC."
  }

  measure: min_three_day_forecast_minus_one_day_actual_usd {
    label: "Min Three Day Actual Minus One Day Actual Amount USD"
    type: min
    value_format_name: negative_currency_value_format
    sql: three_day_forecast_usd - one_day_actual_usd ;;
    description: "Funding strategy buffer. Forecasted payout value for this date and the 2 next days, agg_type and agg_column minus Actual payout value for this date, agg_type and agg_column in USD."
  }

  measure: min_three_day_forecast_minus_one_day_actual_lc {
    label: "Min Three Day Actual Minus One Day Actual Amount LC"
    type: min
    value_format_name: negative_million_thousand_value_format
    sql: three_day_forecast_lc - one_day_actual_lc ;;
    description: "Funding strategy buffer. Forecasted payout value for this date and the 2 next days, agg_type and agg_column minus Actual payout value for this date, agg_type and agg_column in LC."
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
