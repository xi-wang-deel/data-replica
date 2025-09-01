include: "../base/fx_forecast_consolidated.view.lkml"

view: +fx_forecast_consolidated {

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

  parameter: rolling_time_period_parameter {
    type: unquoted
    default_value: "one"
    allowed_value: {
      label: "One Day"
      value: "one"
    }
    allowed_value: {
      label: "Two Days"
      value: "two"
    }
    allowed_value: {
      label: "Three Days"
      value: "three"
    }
    allowed_value: {
      label: "Four Days"
      value: "four"
    }
    allowed_value: {
      label: "Five Days"
      value: "five"
    }
    allowed_value: {
      label: "Six Days"
      value: "six"
    }
    allowed_value: {
      label: "Seven Days"
      value: "seven"
    }
    group_label: "Rolling Parameters"
    description: "Indicates the number of day to use for rolling forecast and fact amounts."
  }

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

  dimension: dynamic_rolling_forecast_amount_usd {
    type: number
    label: "Dynamic Rolling Forecast Amount USD"
    group_label: "Dynamic Rolling Forecast Measures"
    sql: ${TABLE}.{{ rolling_time_period_parameter._parameter_value }}_day_rolling_forecast_amount_usd ;;
    value_format_name: currency_value_format
    description: "Forecast amount in USD based on the selected rolling period."
  }

  dimension: dynamic_rolling_fact_amount_usd {
    type: number
    label: "Dynamic Rolling Fact Amount USD"
    group_label: "Dynamic Rolling Fact Measures"
    sql: ${TABLE}.{{ rolling_time_period_parameter._parameter_value }}_day_rolling_fact_amount_usd ;;
    value_format_name: currency_value_format
    description: "Fact amount in USD based on the selected rolling period."
  }

  dimension: dynamic_rolling_absolute_error {
    type: number
    label: "AE (Absolute Error)"
    group_label: "Dynamic Rolling Errors"
    description: "Absolute percentage difference between forecast and actual values."
    sql: ABS(${dynamic_rolling_fact_amount_usd} - ${dynamic_rolling_forecast_amount_usd}) ;;
    value_format_name: decimal_2
  }

  dimension: dynamic_rolling_absolute_percentual_error {
    type: number
    label: "APE (Absolute Percentage Error)"
    group_label: "Dynamic Rolling Errors"
    description: "Absolute percentage difference between forecast and actual values."
    sql: ${dynamic_rolling_absolute_error} / nullif(abs(${dynamic_rolling_fact_amount_usd}), 0) ;;
    value_format_name: percent_2
  }

#}

#################
#--- MEASURES ---#
#################

#{

  measure: sum_dynamic_rolling_forecast_amount_usd {
    type: sum
    label: "Sum Dynamic Rolling Forecast Amount USD"
    group_label: "Dynamic Rolling Forecast Measures"
    sql: ${dynamic_rolling_forecast_amount_usd} ;;
    value_format_name: currency_value_format
    description: "Sum of forecast amount in USD based on the selected rolling period."
  }

  measure: sum_dynamic_rolling_fact_amount_usd {
    type: sum
    label: "Sum Dynamic Rolling Fact Amount USD"
    group_label: "Dynamic Rolling Fact Measures"
    sql: ${dynamic_rolling_fact_amount_usd} ;;
    value_format_name: currency_value_format
    description: "Sum of Fact amount in USD based on the selected rolling period."
  }

  measure: dynamcic_rolling_mean_absolute_percentual_error {
    type: average
    label: "MAPE"
    group_label: "Dynamic Rolling Errors"
    description: "Average absolute percentage difference between forecast and actual values."
    sql: ${dynamic_rolling_absolute_percentual_error} ;;
    value_format_name: percent_0
  }

  measure: dynamcic_rolling_weighted_mean_absolute_percentual_error {
    type: number
    label: "Weighted MAPE"
    group_label: "Dynamic Rolling Errors"
    description: "Weighted average absolute percentage difference between forecast and actual values."
    sql: sum(${dynamic_rolling_absolute_percentual_error} * ${dynamic_rolling_fact_amount_usd}) / sum(nullif(abs(${dynamic_rolling_fact_amount_usd}), 0)) ;;
    value_format_name: percent_0
  }

  measure: forecast_amount_usd {
    type: sum
    label: "Forecast Amount USD"
    sql: ${TABLE}.forecast_amount_usd ;;
    value_format_name: currency_value_format
    description: "Forecast amount in USD."
  }

  measure: signed_forecast_amount_usd {
    type: sum
    label: "Signed Forecast Amount USD"
    sql: ${TABLE}.signed_forecast_amount_usd ;;
    value_format_name: currency_value_format
    description: "Forecasted amount in USD. If the direction is OUTGOING the value will be negative."
  }

  measure: fact_amount_usd {
    type: sum
    label: "Fact Amount USD"
    sql: ${TABLE}.fact_amount_usd ;;
    value_format_name: currency_value_format
    description: "Fact amount in USD."
  }

  measure: tms_cash_amount_usd {
    type: sum
    label: "TMS Cash Amount USD"
    sql: ${TABLE}.tms_cash_amount_usd ;;
    value_format_name: currency_value_format
    description: "TMS Cash amount in USD."
  }

  measure: signed_fact_amount_usd {
    type: sum
    label: "Signed Fact Amount USD"
    sql: ${TABLE}.signed_fact_amount_usd ;;
    value_format_name: currency_value_format
    description: "Fact amount in USD. If the direction is OUTGOING the value will be negative."
  }

  measure: forecast_amount_lc {
    type: sum
    label: "Forecast Amount LC"
    sql: ${TABLE}.forecast_amount_lc ;;
    value_format_name: currency_value_format
    description: "Forecast amount in LC."
  }

  measure: signed_forecast_amount_lc {
    type: sum
    label: "Signed Forecast Amount LC"
    sql: ${TABLE}.signed_forecast_amount_lc ;;
    value_format_name: currency_value_format
    description: "Forecasted amount in LC. If the direction is OUTGOING the value will be negative."
  }

  measure: fact_amount_lc {
    type: sum
    label: "Fact Amount LC"
    sql: ${TABLE}.fact_amount_lc ;;
    value_format_name: currency_value_format
    description: "Fact amount in LC."
  }

  measure: signed_fact_amount_lc {
    type: sum
    label: "Signed Fact Amount LC"
    sql: ${TABLE}.signed_fact_amount_lc ;;
    value_format_name: currency_value_format
    description: "Fact amount in LC. If the direction is OUTGOING the value will be negative."
  }

  measure: two_day_rolling_forecast_amount_usd {
    type: sum
    label: "Two Day Forecast Amount USD"
    group_label: "Dynamic Rolling Forecast Measures"
    sql: ${TABLE}.two_day_rolling_forecast_amount_usd ;;
    value_format_name: currency_value_format
    description: "Forecast amount in USD for 2 day(s) ahead."
  }

  measure: two_day_rolling_fact_amount_usd {
    type: sum
    label: "Two Day Fact Amount USD"
    group_label: "Dynamic Rolling Fact Measures"
    sql: ${TABLE}.two_day_rolling_fact_amount_usd ;;
    value_format_name: currency_value_format
    description: "Fact amount in USD for 2 day(s) ahead."
  }

  measure: three_day_rolling_forecast_amount_usd {
    type: sum
    label: "Three Day Forecast Amount USD"
    group_label: "Dynamic Rolling Forecast Measures"
    sql: ${TABLE}.three_day_rolling_forecast_amount_usd ;;
    value_format_name: currency_value_format
    description: "Forecast amount in USD for 3 day(s) ahead."
  }

  measure: three_day_rolling_fact_amount_usd {
    type: sum
    label: "Three Day Fact Amount USD"
    group_label: "Dynamic Rolling Fact Measures"
    sql: ${TABLE}.three_day_rolling_fact_amount_usd ;;
    value_format_name: currency_value_format
    description: "Fact amount in USD for 3 day(s) ahead."
  }

  measure: four_day_rolling_forecast_amount_usd {
    type: sum
    label: "Four Day Forecast Amount USD"
    group_label: "Dynamic Rolling Forecast Measures"
    sql: ${TABLE}.four_day_rolling_forecast_amount_usd ;;
    value_format_name: currency_value_format
    description: "Forecast amount in USD for 4 day(s) ahead."
  }

  measure: four_day_rolling_fact_amount_usd {
    type: sum
    label: "Four Day Fact Amount USD"
    group_label: "Dynamic Rolling Fact Measures"
    sql: ${TABLE}.four_day_rolling_fact_amount_usd ;;
    value_format_name: currency_value_format
    description: "Fact amount in USD for 4 day(s) ahead."
  }

  measure: five_day_rolling_forecast_amount_usd {
    type: sum
    label: "Five Day Forecast Amount USD"
    group_label: "Dynamic Rolling Forecast Measures"
    sql: ${TABLE}.five_day_rolling_forecast_amount_usd ;;
    value_format_name: currency_value_format
    description: "Forecast amount in USD for 5 day(s) ahead."
  }

  measure: five_day_rolling_fact_amount_usd {
    type: sum
    label: "Five Day Fact Amount USD"
    group_label: "Dynamic Rolling Fact Measures"
    sql: ${TABLE}.five_day_rolling_fact_amount_usd ;;
    value_format_name: currency_value_format
    description: "Fact amount in USD for 5 day(s) ahead."
  }

  measure: six_day_rolling_forecast_amount_usd {
    type: sum
    label: "Six Day Forecast Amount USD"
    group_label: "Dynamic Rolling Forecast Measures"
    sql: ${TABLE}.six_day_rolling_forecast_amount_usd ;;
    value_format_name: currency_value_format
    description: "Forecast amount in USD for 6 day(s) ahead."
  }

  measure: six_day_rolling_fact_amount_usd {
    type: sum
    label: "Six Day Fact Amount USD"
    group_label: "Dynamic Rolling Fact Measures"
    sql: ${TABLE}.six_day_rolling_fact_amount_usd ;;
    value_format_name: currency_value_format
    description: "Fact amount in USD for 6 day(s) ahead."
  }

  measure: seven_day_rolling_forecast_amount_usd {
    type: sum
    label: "Seven Day Forecast Amount USD"
    group_label: "Dynamic Rolling Forecast Measures"
    sql: ${TABLE}.seven_day_rolling_forecast_amount_usd ;;
    value_format_name: currency_value_format
    description: "Forecast amount in USD for 7 day(s) ahead."
  }

  measure: seven_day_rolling_fact_amount_usd {
    type: sum
    label: "Seven Day Fact Amount USD"
    group_label: "Dynamic Rolling Fact Measures"
    sql: ${TABLE}.seven_day_rolling_fact_amount_usd ;;
    value_format_name: currency_value_format
    description: "Fact amount in USD for 7 day(s) ahead."
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
