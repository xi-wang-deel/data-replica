view: ic_forecast_model_output_daily_payout {
  sql_table_name:
   -- if dev -- dev_analytics.treasury.ic_forecast_model_output_daily_payout
   -- if prod -- analytics.treasury.ic_forecast_model_output_daily_payout
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ANTONIN_JANMOT' ;;
## Created date:09/19/24;;
## Updated date:07/21/25;;
## Description:'Table providing IC's payout forecast per agg_type (financial_account or currency_and_method) agg_column (one financial account id or one combination of currency and payment method) forecast_date (the date of the actual forecast).';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: ic_payout_forecast_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.ic_payout_forecast_id ;;
    description: "PK - Unique identifier of the forecast, concatenation of the agg_type, agg_column and forecast_date."
  }

  dimension: agg_type {
    type: string
    sql: ${TABLE}.agg_type ;;
    description: "Type of aggregation for the forecast (one of: financial_account or currency_and_method).
    * financial_account: payout forecast computed for each of the financial account.
    * currency_and_method: payout forecast computed for each of the currencies and payment method."
  }

  dimension: agg_column {
    type: string
    sql: ${TABLE}.agg_column ;;
    description: "Identifier of the targeted entity forecasted.
    * if agg_type=financial_account: agg_column is a financial_account_id.
    * if agg_type=currency_and_method: agg_column is the concatenation of the currency code and the payment method."
  }

  dimension: agg_column_display_name {
    type: string
    sql: ${TABLE}.agg_column_display_name ;;
    description: "Display name of the targeted entity forecasted.
    * if agg_type=financial_account: agg_column is the name of the financial account.
    * if agg_type=currency_and_method: agg_column is the concatenation of the currency code and the payment method."
  }

  dimension: one_day_forecast_usd {
    type: number
    sql: ${TABLE}.one_day_forecast_usd ;;
    value_format_name: currency_value_format
    group_label: "Forecast Amounts"
    description: "Forecasted payout value for this date, agg_type and agg_column in USD."
  }

  dimension: three_day_forecast_usd {
    type: number
    sql: ${TABLE}.three_day_forecast_usd ;;
    value_format_name: currency_value_format
    group_label: "Forecast Amounts"
    description: "Forecasted payout value for this date and the 2 next days, agg_type and agg_column in USD."
  }

  dimension: one_day_actual_usd {
    type: number
    sql: ${TABLE}.one_day_actual_usd ;;
    value_format_name: currency_value_format
    group_label: "Actual Amounts"
    description: "Actual payout value for this date, agg_type and agg_column in USD."
  }

  dimension: three_day_actual_usd {
    type: number
    sql: ${TABLE}.three_day_actual_usd ;;
    value_format_name: currency_value_format
    group_label: "Actual Amounts"
    description: "Actual payout value for this date and the 2 next days, agg_type and agg_column in USD."
  }

  dimension: fx_rate_to_lc {
    type: number
    sql: ${TABLE}.fx_rate_to_lc ;;
    value_format_name: decimal_2
    description: "Fx rate used to convert from USD to LC."
  }

  dimension: fx_rate_used {
    type: string
    sql: ${TABLE}.fx_rate_used ;;
    description: "Rationale behind the fx rate used to convert to LC. One of forecast_date or today."
  }

  dimension: forecast_local_currency_code {
    type: string
    sql: ${TABLE}.forecast_local_currency_code ;;
    group_label: "Forecast Amounts"
    description: "Currency code of forecast, if financial_account takes it from the account currency."
  }

  dimension: one_day_forecast_lc {
    type: number
    sql: ${TABLE}.one_day_forecast_lc ;;
    value_format_name: million_thousand_value_format
    group_label: "Forecast Amounts"
    description: "Forecasted payout value for this date, agg_type and agg_column in LC."
  }

  dimension: three_day_forecast_lc {
    type: number
    sql: ${TABLE}.three_day_forecast_lc ;;
    value_format_name: million_thousand_value_format
    group_label: "Forecast Amounts"
    description: "Forecasted payout value for this date and the 2 next days, agg_type and agg_column in LC."
  }

  dimension: one_day_actual_lc {
    type: number
    sql: ${TABLE}.one_day_actual_lc ;;
    value_format_name: million_thousand_value_format
    group_label: "Actual Amounts"
    description: "Actual payout value for this date, agg_type and agg_column in LC."
  }

  dimension: three_day_actual_lc {
    type: number
    sql: ${TABLE}.three_day_actual_lc ;;
    value_format_name: million_thousand_value_format
    group_label: "Actual Amounts"
    description: "Actual payout value for this date and the 2 next days, agg_type and agg_column in LC."
  }

  dimension: manual_adjustment_buffer {
    type: number
    sql: ${TABLE}.manual_adjustment_buffer ;;
    value_format_name: decimal_2
    description: "Manual adjustment buffer applied to forecasts."
  }

  dimension: two_day_forecast_usd {
    type: number
    sql: ${TABLE}.two_day_forecast_usd ;;
    value_format_name: currency_value_format
    group_label: "Forecast Amounts"
    description: "Forecasted payout value for this date and the next day, agg_type and agg_column in USD."
  }

  dimension: two_day_forecast_lc {
    type: number
    sql: ${TABLE}.two_day_forecast_lc ;;
    value_format_name: million_thousand_value_format
    group_label: "Forecast Amounts"
    description: "Forecasted payout value for this date and the next day, agg_type and agg_column in LC."
  }

  dimension: two_day_actual_usd {
    type: number
    sql: ${TABLE}.two_day_actual_usd ;;
    value_format_name: currency_value_format
    group_label: "Actual Amounts"
    description: "Actual payout value for this date and the next day, agg_type and agg_column in USD."
  }

  dimension: two_day_actual_lc {
    type: number
    sql: ${TABLE}.two_day_actual_lc ;;
    value_format_name: million_thousand_value_format
    group_label: "Actual Amounts"
    description: "Actual payout value for this date and the next day, agg_type and agg_column in LC."
  }

  dimension: four_day_forecast_usd {
    type: number
    sql: ${TABLE}.four_day_forecast_usd ;;
    value_format_name: currency_value_format
    group_label: "Forecast Amounts"
    description: "Forecasted payout value for this date and the 3 next days, agg_type and agg_column in USD."
  }

  dimension: four_day_forecast_lc {
    type: number
    sql: ${TABLE}.four_day_forecast_lc ;;
    value_format_name: million_thousand_value_format
    group_label: "Forecast Amounts"
    description: "Forecasted payout value for this date and the 3 next days, agg_type and agg_column in LC."
  }

  dimension: four_day_actual_usd {
    type: number
    sql: ${TABLE}.four_day_actual_usd ;;
    value_format_name: currency_value_format
    group_label: "Actual Amounts"
    description: "Actual payout value for this date and the 3 next days, agg_type and agg_column in USD."
  }

  dimension: four_day_actual_lc {
    type: number
    sql: ${TABLE}.four_day_actual_lc ;;
    value_format_name: million_thousand_value_format
    group_label: "Actual Amounts"
    description: "Actual payout value for this date and the 3 next days, agg_type and agg_column in LC."
  }

  dimension: five_day_forecast_usd {
    type: number
    sql: ${TABLE}.five_day_forecast_usd ;;
    value_format_name: currency_value_format
    group_label: "Forecast Amounts"
    description: "Forecasted payout value for this date and the 4 next days, agg_type and agg_column in USD."
  }

  dimension: five_day_forecast_lc {
    type: number
    sql: ${TABLE}.five_day_forecast_lc ;;
    value_format_name: million_thousand_value_format
    group_label: "Forecast Amounts"
    description: "Forecasted payout value for this date and the 4 next days, agg_type and agg_column in LC."
  }

  dimension: five_day_actual_usd {
    type: number
    sql: ${TABLE}.five_day_actual_usd ;;
    value_format_name: currency_value_format
    group_label: "Actual Amounts"
    description: "Actual payout value for this date and the 4 next days, agg_type and agg_column in USD."
  }

  dimension: five_day_actual_lc {
    type: number
    sql: ${TABLE}.five_day_actual_lc ;;
    value_format_name: million_thousand_value_format
    group_label: "Actual Amounts"
    description: "Actual payout value for this date and the 4 next days, agg_type and agg_column in LC."
  }

  dimension: six_day_forecast_usd {
    type: number
    sql: ${TABLE}.six_day_forecast_usd ;;
    value_format_name: currency_value_format
    group_label: "Forecast Amounts"
    description: "Forecasted payout value for this date and the 5 next days, agg_type and agg_column in USD."
  }

  dimension: six_day_forecast_lc {
    type: number
    sql: ${TABLE}.six_day_forecast_lc ;;
    value_format_name: million_thousand_value_format
    group_label: "Forecast Amounts"
    description: "Forecasted payout value for this date and the 5 next days, agg_type and agg_column in LC."
  }

  dimension: six_day_actual_usd {
    type: number
    sql: ${TABLE}.six_day_actual_usd ;;
    value_format_name: currency_value_format
    group_label: "Actual Amounts"
    description: "Actual payout value for this date and the 5 next days, agg_type and agg_column in USD."
  }

  dimension: six_day_actual_lc {
    type: number
    sql: ${TABLE}.six_day_actual_lc ;;
    value_format_name: million_thousand_value_format
    group_label: "Actual Amounts"
    description: "Actual payout value for this date and the 5 next days, agg_type and agg_column in LC."
  }

  dimension: seven_day_forecast_usd {
    type: number
    sql: ${TABLE}.seven_day_forecast_usd ;;
    value_format_name: currency_value_format
    group_label: "Forecast Amounts"
    description: "Forecasted payout value for this date and the 6 next days, agg_type and agg_column in USD."
  }

  dimension: seven_day_forecast_lc {
    type: number
    sql: ${TABLE}.seven_day_forecast_lc ;;
    value_format_name: million_thousand_value_format
    group_label: "Forecast Amounts"
    description: "Forecasted payout value for this date and the 6 next days, agg_type and agg_column in LC."
  }

  dimension: seven_day_actual_usd {
    type: number
    sql: ${TABLE}.seven_day_actual_usd ;;
    value_format_name: currency_value_format
    group_label: "Actual Amounts"
    description: "Actual payout value for this date and the 6 next days, agg_type and agg_column in USD."
  }

  dimension: seven_day_actual_lc {
    type: number
    sql: ${TABLE}.seven_day_actual_lc ;;
    value_format_name: million_thousand_value_format
    group_label: "Actual Amounts"
    description: "Actual payout value for this date and the 6 next days, agg_type and agg_column in LC."
  }

  dimension: buffer_one_day_forecast_one_day_actual_usd {
    type: number
    sql: ${TABLE}.buffer_one_day_forecast_one_day_actual_usd ;;
    value_format_name: currency_value_format
    group_label: "Buffer Amounts"
    description: "Calculated buffer for one-day forecast vs. one-day actual in USD."
  }

  dimension: buffer_two_day_forecast_one_day_actual_usd {
    type: number
    sql: ${TABLE}.buffer_two_day_forecast_one_day_actual_usd ;;
    value_format_name: currency_value_format
    group_label: "Buffer Amounts"
    description: "Calculated buffer for two-day forecast vs. one-day actual in USD."
  }

  dimension: buffer_two_day_forecast_two_day_actual_usd {
    type: number
    sql: ${TABLE}.buffer_two_day_forecast_two_day_actual_usd ;;
    value_format_name: currency_value_format
    group_label: "Buffer Amounts"
    description: "Calculated buffer for two-day forecast vs. two-day actual in USD."
  }

  dimension: buffer_three_day_forecast_one_day_actual_usd {
    type: number
    sql: ${TABLE}.buffer_three_day_forecast_one_day_actual_usd ;;
    value_format_name: currency_value_format
    group_label: "Buffer Amounts"
    description: "Calculated buffer for three-day forecast vs. one-day actual in USD."
  }

  dimension: buffer_three_day_forecast_two_day_actual_usd {
    type: number
    sql: ${TABLE}.buffer_three_day_forecast_two_day_actual_usd ;;
    value_format_name: currency_value_format
    group_label: "Buffer Amounts"
    description: "Calculated buffer for three-day forecast vs. two-day actual in USD."
  }

  dimension: buffer_three_day_forecast_three_day_actual_usd {
    type: number
    sql: ${TABLE}.buffer_three_day_forecast_three_day_actual_usd ;;
    value_format_name: currency_value_format
    group_label: "Buffer Amounts"
    description: "Calculated buffer for three-day forecast vs. three-day actual in USD."
  }

  dimension: buffer_four_day_forecast_one_day_actual_usd {
    type: number
    sql: ${TABLE}.buffer_four_day_forecast_one_day_actual_usd ;;
    value_format_name: currency_value_format
    group_label: "Buffer Amounts"
    description: "Calculated buffer for four-day forecast vs. one-day actual in USD."
  }

  dimension: buffer_four_day_forecast_two_day_actual_usd {
    type: number
    sql: ${TABLE}.buffer_four_day_forecast_two_day_actual_usd ;;
    value_format_name: currency_value_format
    group_label: "Buffer Amounts"
    description: "Calculated buffer for four-day forecast vs. two-day actual in USD."
  }

  dimension: buffer_four_day_forecast_three_day_actual_usd {
    type: number
    sql: ${TABLE}.buffer_four_day_forecast_three_day_actual_usd ;;
    value_format_name: currency_value_format
    group_label: "Buffer Amounts"
    description: "Calculated buffer for four-day forecast vs. three-day actual in USD."
  }

  dimension: buffer_four_day_forecast_four_day_actual_usd {
    type: number
    sql: ${TABLE}.buffer_four_day_forecast_four_day_actual_usd ;;
    value_format_name: currency_value_format
    group_label: "Buffer Amounts"
    description: "Calculated buffer for four-day forecast vs. four-day actual in USD."
  }

  dimension: buffer_five_day_forecast_one_day_actual_usd {
    type: number
    sql: ${TABLE}.buffer_five_day_forecast_one_day_actual_usd ;;
    value_format_name: currency_value_format
    group_label: "Buffer Amounts"
    description: "Calculated buffer for five-day forecast vs. one-day actual in USD."
  }

  dimension: buffer_five_day_forecast_two_day_actual_usd {
    type: number
    sql: ${TABLE}.buffer_five_day_forecast_two_day_actual_usd ;;
    value_format_name: currency_value_format
    group_label: "Buffer Amounts"
    description: "Calculated buffer for five-day forecast vs. two-day actual in USD."
  }

  dimension: buffer_five_day_forecast_three_day_actual_usd {
    type: number
    sql: ${TABLE}.buffer_five_day_forecast_three_day_actual_usd ;;
    value_format_name: currency_value_format
    group_label: "Buffer Amounts"
    description: "Calculated buffer for five-day forecast vs. three-day actual in USD."
  }

  dimension: buffer_five_day_forecast_four_day_actual_usd {
    type: number
    sql: ${TABLE}.buffer_five_day_forecast_four_day_actual_usd ;;
    value_format_name: currency_value_format
    group_label: "Buffer Amounts"
    description: "Calculated buffer for five-day forecast vs. four-day actual in USD."
  }

  dimension: buffer_five_day_forecast_five_day_actual_usd {
    type: number
    sql: ${TABLE}.buffer_five_day_forecast_five_day_actual_usd ;;
    value_format_name: currency_value_format
    group_label: "Buffer Amounts"
    description: "Calculated buffer for five-day forecast vs. five-day actual in USD."
  }

  dimension: buffer_six_day_forecast_one_day_actual_usd {
    type: number
    sql: ${TABLE}.buffer_six_day_forecast_one_day_actual_usd ;;
    value_format_name: currency_value_format
    group_label: "Buffer Amounts"
    description: "Calculated buffer for six-day forecast vs. one-day actual in USD."
  }

  dimension: buffer_six_day_forecast_two_day_actual_usd {
    type: number
    sql: ${TABLE}.buffer_six_day_forecast_two_day_actual_usd ;;
    value_format_name: currency_value_format
    group_label: "Buffer Amounts"
    description: "Calculated buffer for six-day forecast vs. two-day actual in USD."
  }

  dimension: buffer_six_day_forecast_three_day_actual_usd {
    type: number
    sql: ${TABLE}.buffer_six_day_forecast_three_day_actual_usd ;;
    value_format_name: currency_value_format
    group_label: "Buffer Amounts"
    description: "Calculated buffer for six-day forecast vs. three-day actual in USD."
  }

  dimension: buffer_six_day_forecast_four_day_actual_usd {
    type: number
    sql: ${TABLE}.buffer_six_day_forecast_four_day_actual_usd ;;
    value_format_name: currency_value_format
    group_label: "Buffer Amounts"
    description: "Calculated buffer for six-day forecast vs. four-day actual in USD."
  }

  dimension: buffer_six_day_forecast_five_day_actual_usd {
    type: number
    sql: ${TABLE}.buffer_six_day_forecast_five_day_actual_usd ;;
    value_format_name: currency_value_format
    group_label: "Buffer Amounts"
    description: "Calculated buffer for six-day forecast vs. five-day actual in USD."
  }

  dimension: buffer_six_day_forecast_six_day_actual_usd {
    type: number
    sql: ${TABLE}.buffer_six_day_forecast_six_day_actual_usd ;;
    value_format_name: currency_value_format
    group_label: "Buffer Amounts"
    description: "Calculated buffer for six-day forecast vs. six-day actual in USD."
  }

  dimension: buffer_seven_day_forecast_one_day_actual_usd {
    type: number
    sql: ${TABLE}.buffer_seven_day_forecast_one_day_actual_usd ;;
    value_format_name: currency_value_format
    group_label: "Buffer Amounts"
    description: "Calculated buffer for seven-day forecast vs. one-day actual in USD."
  }

  dimension: buffer_seven_day_forecast_two_day_actual_usd {
    type: number
    sql: ${TABLE}.buffer_seven_day_forecast_two_day_actual_usd ;;
    value_format_name: currency_value_format
    group_label: "Buffer Amounts"
    description: "Calculated buffer for seven-day forecast vs. two-day actual in USD."
  }

  dimension: buffer_seven_day_forecast_three_day_actual_usd {
    type: number
    sql: ${TABLE}.buffer_seven_day_forecast_three_day_actual_usd ;;
    value_format_name: currency_value_format
    group_label: "Buffer Amounts"
    description: "Calculated buffer for seven-day forecast vs. three-day actual in USD."
  }

  dimension: buffer_seven_day_forecast_four_day_actual_usd {
    type: number
    sql: ${TABLE}.buffer_seven_day_forecast_four_day_actual_usd ;;
    value_format_name: currency_value_format
    group_label: "Buffer Amounts"
    description: "Calculated buffer for seven-day forecast vs. four-day actual in USD."
  }

  dimension: buffer_seven_day_forecast_five_day_actual_usd {
    type: number
    sql: ${TABLE}.buffer_seven_day_forecast_five_day_actual_usd ;;
    value_format_name: currency_value_format
    group_label: "Buffer Amounts"
    description: "Calculated buffer for seven-day forecast vs. five-day actual in USD."
  }

  dimension: buffer_seven_day_forecast_six_day_actual_usd {
    type: number
    sql: ${TABLE}.buffer_seven_day_forecast_six_day_actual_usd ;;
    value_format_name: currency_value_format
    group_label: "Buffer Amounts"
    description: "Calculated buffer for seven-day forecast vs. six-day actual in USD."
  }

  dimension: buffer_seven_day_forecast_seven_day_actual_usd {
    type: number
    sql: ${TABLE}.buffer_seven_day_forecast_seven_day_actual_usd ;;
    value_format_name: currency_value_format
    group_label: "Buffer Amounts"
    description: "Calculated buffer for seven-day forecast vs. seven-day actual in USD."
  }

  dimension_group: forecast {
    type: time
    timeframes: [
      date,
      week,
      month
    ]
    sql: ${TABLE}.forecast_date ;;
    description: "Date of the forecast."
  }

  dimension_group: saved {
    type: time
    timeframes: [
      time,
      date
    ]
    sql: ${TABLE}.saved_at ;;
    description: "Timestamp at which the forecast was saved in transformation."
  }

#}

}
