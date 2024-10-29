view: ic_forecast_model_output_daily_payin_snapshot {
  sql_table_name:
   -- if dev -- dev_analytics.treasury.ic_forecast_model_output_daily_payin_snapshot
   -- if prod -- analytics.treasury.ic_forecast_model_output_daily_payin_snapshot
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ANTONIN_JANMOT' ;;
## Created date:09/19/24;;
## Updated date:09/19/24;;
## Description:'Snapshot table of ic_forecast_model_output_daily_payin. Table providing IC's payin forecast per agg_type (financial_account or currency_and_method) agg_column (one financial account id or one combination of currency and payment method) payment_cycle_scale (one of monthly, weekly, biweekly, semimonthly) contract_type (one of fixed, milestone, payg) forecast_date (the date of the actual forecast).';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: ic_payin_forecast_snapshot_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.ic_payin_forecast_snapshot_id ;;
    description: "PK - Unique identifier of the snapshot. Surrogate of ic_payin_forecast_id and snapshot_saved_date."
  }

  dimension: ic_payin_forecast_id {
    type: string
    sql: ${TABLE}.ic_payin_forecast_id ;;
    description: "Unique identifier of the forecast, concatenation of the agg_type, agg_column, payment_cycle_scale, contract_type, forecast_type, is_eom_peak_heuristic and forecast_date."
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

  dimension: payment_cycle_scale {
    type: string
    sql: ${TABLE}.payment_cycle_scale ;;
    description: "Payment cycle scale for this given record (one of monthly, weekly, biweekly, semimonthly)."
  }

  dimension: contract_type {
    type: string
    sql: ${TABLE}.contract_type ;;
    description: "Contract type for this given record (one of payg, fixed, milestone)."
  }

  dimension: forecast_type {
    type: string
    sql: ${TABLE}.forecast_type ;;
    description: "Type of forecast for this given record. One of daily (in case of valley forecast) or monthly (in case of peak forecast)."
  }

  dimension: forecast_usd {
    type: number
    sql: ${TABLE}.forecast_usd ;;
    value_format_name: currency_value_format
    description: "Forecasted payin value for this date, agg_type and agg_column, payment_cycle_scale, contract_type, forecast_type, is_eom_peak_heuristic."
  }

  dimension: is_eom_peak_heuristic {
    type: yesno
    sql: ${TABLE}.is_eom_peak_heuristic ;;
    description: "Boolean defining if this forecast is made using the valley or peak logic (true if peak logic applied)."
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

  dimension_group: train_start {
    type: time
    timeframes: [
      date,
      week,
      month
    ]
    sql: ${TABLE}.train_start_date ;;
    description: "First date of the data used for this forecast."
  }

  dimension_group: train_end {
    type: time
    timeframes: [
      date,
      week,
      month
    ]
    sql: ${TABLE}.train_end_date ;;
    description: "Last date of the data used for this forecast."
  }


  dimension_group: batch_forecast_start {
    type: time
    timeframes: [
      date,
      week,
      month
    ]
    sql: ${TABLE}.batch_forecast_start_date ;;
    description: "Start date of the batch for this forecast. Typically start of the considered month."
  }


  dimension_group: batch_forecast_end {
    type: time
    timeframes: [
      date,
      week,
      month
    ]
    sql: ${TABLE}.batch_forecast_end_date ;;
    description: "End date of the batch for this forecast.  Typically end of the considered month."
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
