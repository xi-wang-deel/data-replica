view: ic_forecast_model_input_daily_payin {
  sql_table_name:
   -- if dev -- dev_analytics.treasury.ic_forecast_model_input_daily_payin
   -- if prod -- analytics.treasury.ic_forecast_model_input_daily_payin
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ANTONIN_JANMOT' ;;
## Created date:10/24/24;;
## Updated date:10/24/24;;
## Description:'TBD';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    primary_key: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: ""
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

  dimension_group: created {
    type: time
    timeframes: [
      date,
      week,
      month
    ]
    sql: ${TABLE}.created_date ;;
    description: "Date of payin creation."
  }

#}

}
