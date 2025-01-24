view: ic_forecast_model_output_monthly_payout {
  sql_table_name:
   -- if dev -- dev_analytics.treasury.ic_forecast_model_output_monthly_payout
   -- if prod -- analytics.treasury.ic_forecast_model_output_monthly_payout
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ANTONIN_JANMOT' ;;
## Created date:10/14/24;;
## Updated date:10/14/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "PK - Unique identifier of the monthly forecast, concatenation of the agg_type, agg_column and forecast_month."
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

  dimension_group: forecast {
    type: time
    timeframes: [
      month
    ]
    sql: ${TABLE}.forecast_month ;;
    description: "Month of the forecast."
  }

  dimension_group: saved_at {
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
