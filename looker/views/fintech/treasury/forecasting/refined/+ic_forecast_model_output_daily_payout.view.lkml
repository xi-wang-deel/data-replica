include: "../base/ic_forecast_model_output_daily_payout.view.lkml"

view: +ic_forecast_model_output_daily_payout {

##################
#---VIEW ADMIN---#
##################

## Owner: Antonin Janmot
## Created date: 2024-09-19
## Updated date: 2025-07-21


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

  measure: sum_one_day_forecast_usd {
    label: "One Day Forecast Amount USD"
    group_label: "Forecast Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${one_day_forecast_usd} ;;
    description: "Forecasted payout value for this date, agg_type and agg_column."
  }

  measure: sum_two_day_forecast_usd {
    label: "Two Day Forecast Amount USD"
    group_label: "Forecast Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${two_day_forecast_usd} ;;
    description: "Forecasted payout value for this date and the next day, agg_type and agg_column in USD."
  }

  measure: sum_three_day_forecast_usd {
    label: "Three Day Forecast Amount USD"
    group_label: "Forecast Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${three_day_forecast_usd} ;;
    description: "Forecasted payout value for this date and the 2 next days, agg_type and agg_column."
  }

  measure: sum_four_day_forecast_usd {
    label: "Four Day Forecast Amount USD"
    group_label: "Forecast Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${four_day_forecast_usd} ;;
    description: "Forecasted payout value for this date and the 3 next days, agg_type and agg_column in USD."
  }

  measure: sum_five_day_forecast_usd {
    label: "Five Day Forecast Amount USD"
    group_label: "Forecast Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${five_day_forecast_usd} ;;
    description: "Forecasted payout value for this date and the 4 next days, agg_type and agg_column in USD."
  }

  measure: sum_six_day_forecast_usd {
    label: "Six Day Forecast Amount USD"
    group_label: "Forecast Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${six_day_forecast_usd} ;;
    description: "Forecasted payout value for this date and the 5 next days, agg_type and agg_column in USD."
  }

  measure: sum_seven_day_forecast_usd {
    label: "Seven Day Forecast Amount USD"
    group_label: "Forecast Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${seven_day_forecast_usd} ;;
    description: "Forecasted payout value for this date and the 6 next days, agg_type and agg_column in USD."
  }

  measure: sum_one_day_forecast_lc {
    label: "One Day Forecast Amount LC"
    group_label: "Forecast Amounts"
    type: sum
    value_format_name: million_thousand_value_format
    sql: ${one_day_forecast_lc} ;;
    description: "Forecasted payout value for this date, agg_type and agg_column in LC."
  }

  measure: sum_two_day_forecast_lc {
    label: "Two Day Forecast Amount LC"
    group_label: "Forecast Amounts"
    type: sum
    value_format_name: million_thousand_value_format
    sql: ${two_day_forecast_lc} ;;
    description: "Forecasted payout value for this date and the next day, agg_type and agg_column in LC."
  }

  measure: sum_three_day_forecast_lc {
    label: "Three Day Forecast Amount LC"
    group_label: "Forecast Amounts"
    type: sum
    value_format_name: million_thousand_value_format
    sql: ${three_day_forecast_lc} ;;
    description: "Forecasted payout value for this date and the 2 next days, agg_type and agg_column in LC."
  }

  measure: sum_four_day_forecast_lc {
    label: "Four Day Forecast Amount LC"
    group_label: "Forecast Amounts"
    type: sum
    value_format_name: million_thousand_value_format
    sql: ${four_day_forecast_lc} ;;
    description: "Forecasted payout value for this date and the 3 next days, agg_type and agg_column in LC."
  }

  measure: sum_five_day_forecast_lc {
    label: "Five Day Forecast Amount LC"
    group_label: "Forecast Amounts"
    type: sum
    value_format_name: million_thousand_value_format
    sql: ${five_day_forecast_lc} ;;
    description: "Forecasted payout value for this date and the 4 next days, agg_type and agg_column in LC."
  }

  measure: sum_six_day_forecast_lc {
    label: "Six Day Forecast Amount LC"
    group_label: "Forecast Amounts"
    type: sum
    value_format_name: million_thousand_value_format
    sql: ${six_day_forecast_lc} ;;
    description: "Forecasted payout value for this date and the 5 next days, agg_type and agg_column in LC."
  }

  measure: sum_seven_day_forecast_lc {
    label: "Seven Day Forecast Amount LC"
    group_label: "Forecast Amounts"
    type: sum
    value_format_name: million_thousand_value_format
    sql: ${seven_day_forecast_lc} ;;
    description: "Forecasted payout value for this date and the 6 next days, agg_type and agg_column in LC."
  }

  measure: sum_one_day_actual_usd {
    label: "One Day Actual Amount USD"
    group_label: "Actual Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${one_day_actual_usd} ;;
    description: "Actual payout value for this date, agg_type and agg_column in USD."
  }

  measure: sum_two_day_actual_usd {
    label: "Two Day Actual Amount USD"
    group_label: "Actual Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${two_day_actual_usd} ;;
    description: "Actual payout value for this date and the next day, agg_type and agg_column in USD."
  }

  measure: sum_three_day_actual_usd {
    label: "Three Day Actual Amount USD"
    group_label: "Actual Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${three_day_actual_usd} ;;
    description: "Actual payout value for this date and the 2 next days, agg_type and agg_column."
  }

  measure: sum_four_day_actual_usd {
    label: "Four Day Actual Amount USD"
    group_label: "Actual Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${four_day_actual_usd} ;;
    description: "Actual payout value for this date and the 3 next days, agg_type and agg_column in USD."
  }

  measure: sum_five_day_actual_usd {
    label: "Five Day Actual Amount USD"
    group_label: "Actual Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${five_day_actual_usd} ;;
    description: "Actual payout value for this date and the 4 next days, agg_type and agg_column in USD."
  }

  measure: sum_six_day_actual_usd {
    label: "Six Day Actual Amount USD"
    group_label: "Actual Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${six_day_actual_usd} ;;
    description: "Actual payout value for this date and the 5 next days, agg_type and agg_column in USD."
  }

  measure: sum_seven_day_actual_usd {
    label: "Seven Day Actual Amount USD"
    group_label: "Actual Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${seven_day_actual_usd} ;;
    description: "Actual payout value for this date and the 6 next days, agg_type and agg_column in USD."
  }

  measure: sum_one_day_actual_lc {
    label: "One Day Actual Amount LC"
    group_label: "Actual Amounts"
    type: sum
    value_format_name: million_thousand_value_format
    sql: ${one_day_actual_lc} ;;
    description: "Actual payout value for this date, agg_type and agg_column in LC."
  }

  measure: sum_two_day_actual_lc {
    label: "Two Day Actual Amount LC"
    group_label: "Actual Amounts"
    type: sum
    value_format_name: million_thousand_value_format
    sql: ${two_day_actual_lc} ;;
    description: "Actual payout value for this date and the next day, agg_type and agg_column in LC."
  }

  measure: sum_three_day_actual_lc {
    label: "Three Day Actual Amount LC"
    group_label: "Actual Amounts"
    type: sum
    value_format_name: million_thousand_value_format
    sql: ${three_day_actual_lc} ;;
    description: "Actual payout value for this date and the 2 next days, agg_type and agg_column in LC."
  }

  measure: sum_four_day_actual_lc {
    label: "Four Day Actual Amount LC"
    group_label: "Actual Amounts"
    type: sum
    value_format_name: million_thousand_value_format
    sql: ${four_day_actual_lc} ;;
    description: "Actual payout value for this date and the 3 next days, agg_type and agg_column in LC."
  }

  measure: sum_five_day_actual_lc {
    label: "Five Day Actual Amount LC"
    group_label: "Actual Amounts"
    type: sum
    value_format_name: million_thousand_value_format
    sql: ${five_day_actual_lc} ;;
    description: "Actual payout value for this date and the 4 next days, agg_type and agg_column in LC."
  }

  measure: sum_six_day_actual_lc {
    label: "Six Day Actual Amount LC"
    group_label: "Actual Amounts"
    type: sum
    value_format_name: million_thousand_value_format
    sql: ${six_day_actual_lc} ;;
    description: "Actual payout value for this date and the 5 next days, agg_type and agg_column in LC."
  }

  measure: sum_seven_day_actual_lc {
    label: "Seven Day Actual Amount LC"
    group_label: "Actual Amounts"
    type: sum
    value_format_name: million_thousand_value_format
    sql: ${seven_day_actual_lc} ;;
    description: "Actual payout value for this date and the 6 next days, agg_type and agg_column in LC."
  }


  measure: min_three_day_forecast_minus_one_day_actual_usd {
    label: "Min Three Day Forecast Minus One Day Actual Amount USD"
    group_label: "Buffer Amounts"
    type: min
    value_format_name: negative_currency_value_format
    sql: ${three_day_forecast_usd} - ${one_day_actual_usd} ;; # Use LookML references for clarity
    description: "Funding strategy buffer. Forecasted payout value for this date and the 2 next days, agg_type and agg_column minus Actual payout value for this date, agg_type and agg_column in USD."
  }

  measure: min_three_day_forecast_minus_one_day_actual_lc {
    label: "Min Three Day Forecast Minus One Day Actual Amount LC"
    group_label: "Buffer Amounts"
    type: min
    value_format_name: negative_million_thousand_value_format
    sql: ${three_day_forecast_lc} - ${one_day_actual_lc} ;; # Use LookML references for clarity
    description: "Funding strategy buffer. Forecasted payout value for this date and the 2 next days, agg_type and agg_column minus Actual payout value for this date, agg_type and agg_column in LC."
  }

  measure: sum_buffer_one_day_forecast_one_day_actual_usd {
    label: "Buffer: 1-Day Forecast vs 1-Day Actual USD"
    group_label: "Buffer Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${buffer_one_day_forecast_one_day_actual_usd} ;;
    description: "Calculated buffer for one-day forecast vs. one-day actual in USD."
  }

  measure: sum_buffer_two_day_forecast_one_day_actual_usd {
    label: "Buffer: 2-Day Forecast vs 1-Day Actual USD"
    group_label: "Buffer Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${buffer_two_day_forecast_one_day_actual_usd} ;;
    description: "Calculated buffer for two-day forecast vs. one-day actual in USD."
  }

  measure: sum_buffer_two_day_forecast_two_day_actual_usd {
    label: "Buffer: 2-Day Forecast vs 2-Day Actual USD"
    group_label: "Buffer Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${buffer_two_day_forecast_two_day_actual_usd} ;;
    description: "Calculated buffer for two-day forecast vs. two-day actual in USD."
  }

  measure: sum_buffer_three_day_forecast_one_day_actual_usd {
    label: "Buffer: 3-Day Forecast vs 1-Day Actual USD"
    group_label: "Buffer Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${buffer_three_day_forecast_one_day_actual_usd} ;;
    description: "Calculated buffer for three-day forecast vs. one-day actual in USD."
  }

  measure: sum_buffer_three_day_forecast_two_day_actual_usd {
    label: "Buffer: 3-Day Forecast vs 2-Day Actual USD"
    group_label: "Buffer Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${buffer_three_day_forecast_two_day_actual_usd} ;;
    description: "Calculated buffer for three-day forecast vs. two-day actual in USD."
  }

  measure: sum_buffer_three_day_forecast_three_day_actual_usd {
    label: "Buffer: 3-Day Forecast vs 3-Day Actual USD"
    group_label: "Buffer Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${buffer_three_day_forecast_three_day_actual_usd} ;;
    description: "Calculated buffer for three-day forecast vs. three-day actual in USD."
  }

  measure: sum_buffer_four_day_forecast_one_day_actual_usd {
    label: "Buffer: 4-Day Forecast vs 1-Day Actual USD"
    group_label: "Buffer Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${buffer_four_day_forecast_one_day_actual_usd} ;;
    description: "Calculated buffer for four-day forecast vs. one-day actual in USD."
  }

  measure: sum_buffer_four_day_forecast_two_day_actual_usd {
    label: "Buffer: 4-Day Forecast vs 2-Day Actual USD"
    group_label: "Buffer Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${buffer_four_day_forecast_two_day_actual_usd} ;;
    description: "Calculated buffer for four-day forecast vs. two-day actual in USD."
  }

  measure: sum_buffer_four_day_forecast_three_day_actual_usd {
    label: "Buffer: 4-Day Forecast vs 3-Day Actual USD"
    group_label: "Buffer Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${buffer_four_day_forecast_three_day_actual_usd} ;;
    description: "Calculated buffer for four-day forecast vs. three-day actual in USD."
  }

  measure: sum_buffer_four_day_forecast_four_day_actual_usd {
    label: "Buffer: 4-Day Forecast vs 4-Day Actual USD"
    group_label: "Buffer Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${buffer_four_day_forecast_four_day_actual_usd} ;;
    description: "Calculated buffer for four-day forecast vs. four-day actual in USD."
  }

  measure: sum_buffer_five_day_forecast_one_day_actual_usd {
    label: "Buffer: 5-Day Forecast vs 1-Day Actual USD"
    group_label: "Buffer Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${buffer_five_day_forecast_one_day_actual_usd} ;;
    description: "Calculated buffer for five-day forecast vs. one-day actual in USD."
  }

  measure: sum_buffer_five_day_forecast_two_day_actual_usd {
    label: "Buffer: 5-Day Forecast vs 2-Day Actual USD"
    group_label: "Buffer Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${buffer_five_day_forecast_two_day_actual_usd} ;;
    description: "Calculated buffer for five-day forecast vs. two-day actual in USD."
  }

  measure: sum_buffer_five_day_forecast_three_day_actual_usd {
    label: "Buffer: 5-Day Forecast vs 3-Day Actual USD"
    group_label: "Buffer Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${buffer_five_day_forecast_three_day_actual_usd} ;;
    description: "Calculated buffer for five-day forecast vs. three-day actual in USD."
  }

  measure: sum_buffer_five_day_forecast_four_day_actual_usd {
    label: "Buffer: 5-Day Forecast vs 4-Day Actual USD"
    group_label: "Buffer Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${buffer_five_day_forecast_four_day_actual_usd} ;;
    description: "Calculated buffer for five-day forecast vs. four-day actual in USD."
  }

  measure: sum_buffer_five_day_forecast_five_day_actual_usd {
    label: "Buffer: 5-Day Forecast vs 5-Day Actual USD"
    group_label: "Buffer Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${buffer_five_day_forecast_five_day_actual_usd} ;;
    description: "Calculated buffer for five-day forecast vs. five-day actual in USD."
  }

  measure: sum_buffer_six_day_forecast_one_day_actual_usd {
    label: "Buffer: 6-Day Forecast vs 1-Day Actual USD"
    group_label: "Buffer Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${buffer_six_day_forecast_one_day_actual_usd} ;;
    description: "Calculated buffer for six-day forecast vs. one-day actual in USD."
  }

  measure: sum_buffer_six_day_forecast_two_day_actual_usd {
    label: "Buffer: 6-Day Forecast vs 2-Day Actual USD"
    group_label: "Buffer Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${buffer_six_day_forecast_two_day_actual_usd} ;;
    description: "Calculated buffer for six-day forecast vs. two-day actual in USD."
  }

  measure: sum_buffer_six_day_forecast_three_day_actual_usd {
    label: "Buffer: 6-Day Forecast vs 3-Day Actual USD"
    group_label: "Buffer Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${buffer_six_day_forecast_three_day_actual_usd} ;;
    description: "Calculated buffer for six-day forecast vs. three-day actual in USD."
  }

  measure: sum_buffer_six_day_forecast_four_day_actual_usd {
    label: "Buffer: 6-Day Forecast vs 4-Day Actual USD"
    group_label: "Buffer Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${buffer_six_day_forecast_four_day_actual_usd} ;;
    description: "Calculated buffer for six-day forecast vs. four-day actual in USD."
  }

  measure: sum_buffer_six_day_forecast_five_day_actual_usd {
    label: "Buffer: 6-Day Forecast vs 5-Day Actual USD"
    group_label: "Buffer Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${buffer_six_day_forecast_five_day_actual_usd} ;;
    description: "Calculated buffer for six-day forecast vs. five-day actual in USD."
  }

  measure: sum_buffer_six_day_forecast_six_day_actual_usd {
    label: "Buffer: 6-Day Forecast vs 6-Day Actual USD"
    group_label: "Buffer Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${buffer_six_day_forecast_six_day_actual_usd} ;;
    description: "Calculated buffer for six-day forecast vs. six-day actual in USD."
  }

  measure: sum_buffer_seven_day_forecast_one_day_actual_usd {
    label: "Buffer: 7-Day Forecast vs 1-Day Actual USD"
    group_label: "Buffer Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${buffer_seven_day_forecast_one_day_actual_usd} ;;
    description: "Calculated buffer for seven-day forecast vs. one-day actual in USD."
  }

  measure: sum_buffer_seven_day_forecast_two_day_actual_usd {
    label: "Buffer: 7-Day Forecast vs 2-Day Actual USD"
    group_label: "Buffer Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${buffer_seven_day_forecast_two_day_actual_usd} ;;
    description: "Calculated buffer for seven-day forecast vs. two-day actual in USD."
  }

  measure: sum_buffer_seven_day_forecast_three_day_actual_usd {
    label: "Buffer: 7-Day Forecast vs 3-Day Actual USD"
    group_label: "Buffer Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${buffer_seven_day_forecast_three_day_actual_usd} ;;
    description: "Calculated buffer for seven-day forecast vs. three-day actual in USD."
  }

  measure: sum_buffer_seven_day_forecast_four_day_actual_usd {
    label: "Buffer: 7-Day Forecast vs 4-Day Actual USD"
    group_label: "Buffer Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${buffer_seven_day_forecast_four_day_actual_usd} ;;
    description: "Calculated buffer for seven-day forecast vs. four-day actual in USD."
  }

  measure: sum_buffer_seven_day_forecast_five_day_actual_usd {
    label: "Buffer: 7-Day Forecast vs 5-Day Actual USD"
    group_label: "Buffer Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${buffer_seven_day_forecast_five_day_actual_usd} ;;
    description: "Calculated buffer for seven-day forecast vs. five-day actual in USD."
  }

  measure: sum_buffer_seven_day_forecast_six_day_actual_usd {
    label: "Buffer: 7-Day Forecast vs 6-Day Actual USD"
    group_label: "Buffer Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${buffer_seven_day_forecast_six_day_actual_usd} ;;
    description: "Calculated buffer for seven-day forecast vs. six-day actual in USD."
  }

  measure: sum_buffer_seven_day_forecast_seven_day_actual_usd {
    label: "Buffer: 7-Day Forecast vs 7-Day Actual USD"
    group_label: "Buffer Amounts"
    type: sum
    value_format_name: currency_value_format
    sql: ${buffer_seven_day_forecast_seven_day_actual_usd} ;;
    description: "Calculated buffer for seven-day forecast vs. seven-day actual in USD."
  }

  measure: data_freshness {
    type: min
    group_label: "Metadata"
    description: "Data freshness calculated based on the most recent update from the model, in hours"
    value_format_name: decimal_1
    sql: datediff(minute, ${TABLE}.saved_at, CURRENT_TIMESTAMP()) / 60 ;;
  }

  dimension: ape_three_day {
    type: number
    group_label: "Errors"
    description: "APE Three Days"
    value_format_name: decimal_1
    sql: div0(abs((${three_day_forecast_usd} - ${three_day_actual_usd})), ${three_day_actual_usd}) ;;
  }

  dimension: ape_three_day_volume {
    type: number
    group_label: "Errors"
    description: "APE Three Days time volume"
    value_format_name: decimal_1
    sql: ${ape_three_day} * ${three_day_actual_usd} ;;
  }

  measure: weighted_mape_three_day {
    type: number
    group_label: "Errors"
    description: "Weigthed MAPE on actual amount."
    value_format_name: percent_2
    sql: div0(sum(${ape_three_day_volume}), sum(${three_day_actual_usd})) ;;
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}



}
