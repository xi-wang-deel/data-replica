view: ic_forecast_model_output_daily_payout_snapshot {
  sql_table_name:
   -- if dev -- dev_analytics.treasury.ic_forecast_model_output_daily_payout_snapshot
   -- if prod -- analytics.treasury.ic_forecast_model_output_daily_payout_snapshot
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ANTONIN_JANMOT' ;;
## Created date:09/19/24;;
## Updated date:09/19/24;;
## Description:'Daily snapshot table of ic_forecast_model_output_daily_payout. Table providing IC's payout forecast per agg_type (financial_account or currency_and_method) agg_column (one financial account id or one combination of currency and payment method) forecast_date (the date of the actual forecast).';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: ic_payout_forecast_snapshot_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.ic_payout_forecast_snapshot_id ;;
    description: "PK - Unique identifier of the snapshot. Surrogate of ic_payout_forecast_id and snapshot_saved_date."
  }

  dimension: ic_payout_forecast_id {
    type: string
    sql: ${TABLE}.ic_payout_forecast_id ;;
    description: "Unique identifier of the forecast, concatenation of the agg_type, agg_column and forecast_date."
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
    description: "Forecasted payout value for this date, agg_type and agg_column."
  }

  dimension: three_day_forecast_usd {
    type: number
    sql: ${TABLE}.three_day_forecast_usd ;;
    value_format_name: currency_value_format
    description: "Forecasted payout value for this date and the 2 next days, agg_type and agg_column."
  }

  dimension: one_day_actual_usd {
    type: number
    sql: ${TABLE}.one_day_actual_usd ;;
    value_format_name: currency_value_format
    description: "Actual payout value for this date, agg_type and agg_column."
  }

  dimension: three_day_actual_usd {
    type: number
    sql: ${TABLE}.three_day_actual_usd ;;
    value_format_name: currency_value_format
    description: "Actual payout value for this date and the 2 next days, agg_type and agg_column."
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

  dimension_group: snapshot_saved {
    type: time
    timeframes: [
      date
    ]
    sql: ${TABLE}.snapshot_saved_date ;;
    description: "Date of the snapshot."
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
