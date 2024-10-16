include: "/looker/views/dbt_treasury/base/ic_forecast_model_output_monthly_payout.view.lkml"

view: +ic_forecast_model_output_monthly_payout {

##################
#---VIEW ADMIN---#
##################

## Owner: Antonin Janmot
## Created date: 2024-10-14
## Updated date: 2024-10-14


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
    type: sum
    sql: ${TABLE}.sum_one_day_forecast_usd ;;
    value_format_name: negative_currency_value_format
    group_label: "1D Error"
    description: "Sum of one day forecast for this month, agg_type and agg_column."
  }

  measure: sum_one_day_actual_usd {
    type: sum
    sql: ${TABLE}.sum_one_day_actual_usd ;;
    value_format_name: negative_currency_value_format
    group_label: "1D Error"
    description: "Sum of one day actual for this month, agg_type and agg_column."
  }

  measure: sum_one_day_absolute_error_usd {
    type: sum
    sql: ${TABLE}.sum_one_day_absolute_error_usd ;;
    value_format_name: negative_currency_value_format
    group_label: "1D Error"
    description: "Sum of one day absolute error for this month, agg_type and agg_column."
  }

  measure: pct_mean_one_day_absolute_percentual_error {
    type: average
    sql: ${TABLE}.pct_mean_one_day_absolute_percentual_error ;;
    value_format_name: percent_2
    group_label: "1D Error"
    description: "MAPE on one day forecast this month, agg_type and agg_column."
  }

  measure: pct_min_one_day_percentual_error {
    type: min
    sql: ${TABLE}.pct_min_one_day_percentual_error ;;
    value_format_name: percent_2
    group_label: "1D Error"
    description: "Lowest daily percentual error on one day forecast for this month, agg_type and agg_column."
  }

  measure: pct_p05_one_day_percentual_error {
    type: min
    sql: ${TABLE}.pct_p05_one_day_percentual_error ;;
    value_format_name: percent_2
    group_label: "1D Error"
    description: "Percentile 0.05 daily percentual error on one day forecast for this month, agg_type and agg_column."
  }

  measure: pct_p10_one_day_percentual_error {
    type: min
    sql: ${TABLE}.pct_p10_one_day_percentual_error ;;
    value_format_name: percent_2
    group_label: "1D Error"
    description: "Percentile 0.10 daily percentual error on one day forecast for this month, agg_type and agg_column."
  }

  measure: min_one_day_error_usd {
    type: min
    sql: ${TABLE}.min_one_day_error_usd ;;
    value_format_name: negative_currency_value_format
    group_label: "1D Error"
    description: "Lowest daily error on one day forecast for this month, agg_type and agg_column."
  }

  measure: p05_one_day_error_usd {
    type: min
    sql: ${TABLE}.p05_one_day_error_usd ;;
    value_format_name: negative_currency_value_format
    group_label: "1D Error"
    description: "Percentile 0.05 daily error on one day forecast for this month, agg_type and agg_column."
  }

  measure: p10_one_day_error_usd {
    type: min
    sql: ${TABLE}.p10_one_day_error_usd ;;
    value_format_name: negative_currency_value_format
    group_label: "1D Error"
    description: "Percentile 0.10 daily error on one day forecast for this month, agg_type and agg_column."
  }

  measure: sum_three_day_forecast_usd {
    type: sum
    sql: ${TABLE}.sum_three_day_forecast_usd ;;
    value_format_name: negative_currency_value_format
    group_label: "3D Error"
    description: "Sum of three days forecast for this month, agg_type and agg_column."
  }

  measure: sum_three_day_actual_usd {
    type: sum
    sql: ${TABLE}.sum_three_day_actual_usd ;;
    value_format_name: negative_currency_value_format
    group_label: "3D Error"
    description: "Sum of three days actual for this month, agg_type and agg_column."
  }

  measure: sum_three_day_absolute_error_usd {
    type: sum
    sql: ${TABLE}.sum_three_day_absolute_error_usd ;;
    value_format_name: negative_currency_value_format
    group_label: "3D Error"
    description: "Sum of three days absolute error for this month, agg_type and agg_column."
  }

  measure: pct_mean_three_day_absolute_percentual_error {
    type: average
    sql: ${TABLE}.pct_mean_three_day_absolute_percentual_error ;;
    value_format_name: percent_2
    group_label: "3D Error"
    description: "MAPE on three days forecast this month, agg_type and agg_column."
  }

  measure: pct_min_three_day_percentual_error {
    type: min
    sql: ${TABLE}.pct_min_three_day_percentual_error ;;
    value_format_name: percent_2
    group_label: "3D Error"
    description: "Lowest daily percentual error on three days forecast for this month, agg_type and agg_column."
  }

  measure: pct_p05_three_day_percentual_error {
    type: min
    sql: ${TABLE}.pct_p05_three_day_percentual_error ;;
    value_format_name: percent_2
    group_label: "3D Error"
    description: "Percentile 0.05 daily percentual error on three days forecast for this month, agg_type and agg_column."
  }

  measure: pct_p10_three_day_percentual_error {
    type: min
    sql: ${TABLE}.pct_p10_three_day_percentual_error ;;
    value_format_name: percent_2
    group_label: "3D Error"
    description: "Percentile 0.10 daily percentual error on three days forecast for this month, agg_type and agg_column."
  }

  measure: min_three_day_error_usd {
    type: min
    sql: ${TABLE}.min_three_day_error_usd ;;
    value_format_name: negative_currency_value_format
    group_label: "3D Error"
    description: "Lowest daily error on three days forecast for this month, agg_type and agg_column."
  }

  measure: p05_three_day_error_usd {
    type: min
    sql: ${TABLE}.p05_three_day_error_usd ;;
    value_format_name: negative_currency_value_format
    group_label: "3D Error"
    description: "Percentile 0.05 daily error on three days forecast for this month, agg_type and agg_column."
  }

  measure: p10_three_day_error_usd {
    type: min
    sql: ${TABLE}.p10_three_day_error_usd ;;
    value_format_name: negative_currency_value_format
    group_label: "3D Error"
    description: "Percentile 0.10 daily error on three days forecast for this month, agg_type and agg_column."
  }

  measure: last_month_min_one_day_error_usd {
    type: min
    sql: ${TABLE}.last_month_min_one_day_error_usd ;;
    value_format_name: negative_currency_value_format
    group_label: "LM Error"
    description: "Lowest daily error on the one day forecast for the last month for this month, agg_type and agg_column."
  }

  measure: pct_last_month_min_one_day_percentual_error {
    type: min
    sql: ${TABLE}.pct_last_month_min_one_day_percentual_error ;;
    value_format_name: percent_2
    group_label: "LM Error"
    description: "Lowest percentual error on the one day forecast for the last month for this month, agg_type and agg_column."
  }

  measure: last_month_min_three_day_error_usd {
    type: min
    sql: ${TABLE}.last_month_min_three_day_error_usd ;;
    value_format_name: negative_currency_value_format
    group_label: "LM Error"
    description: "Lowest daily error on the three days forecast for the last month for this month, agg_type and agg_column."
  }

  measure: pct_last_month_min_three_day_percentual_error {
    type: min
    sql: ${TABLE}.pct_last_month_min_three_day_percentual_error ;;
    value_format_name: percent_2
    group_label: "LM Error"
    description: "Lowest percentual error on the three days forecast for the last month for this month, agg_type and agg_column."
  }

  measure: last_three_months_min_one_day_error_usd {
    type: min
    sql: ${TABLE}.last_three_months_min_one_day_error_usd ;;
    value_format_name: negative_currency_value_format
    group_label: "L3M Error"
    description: "Lowest daily error on the one day forecast for the last three months for this month, agg_type and agg_column."
  }

  measure: pct_last_three_months_min_one_day_percentual_error {
    type: min
    sql: ${TABLE}.pct_last_three_months_min_one_day_percentual_error ;;
    value_format_name: percent_2
    group_label: "L3M Error"
    description: "Lowest percentual error on the one day forecast for the last three months for this month, agg_type and agg_column."
  }

  measure: last_three_months_min_three_day_error_usd {
    type: min
    sql: ${TABLE}.last_three_months_min_three_day_error_usd ;;
    value_format_name: negative_currency_value_format
    group_label: "L3M Error"
    description: "Lowest daily error on the three days forecast for the last three months for this month, agg_type and agg_column."
  }

  measure: pct_last_three_months_min_three_day_percentual_error {
    type: min
    sql: ${TABLE}.pct_last_three_months_min_three_day_percentual_error ;;
    value_format_name: percent_2
    group_label: "L3M Error"
    description: "Lowest percentual error on the three days forecast for the last three months for this month, agg_type and agg_column."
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
