view: fact_revenue_landing {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_revenue.fact_revenue_landing
   -- if prod -- analytics.dbt_revenue.fact_revenue_landing
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Thomas Chan, GTM Team ;;
## Created date: 2024-08-20;;
## Updated date: 2024-08-20;;
## Description: This model forecasts gives the revenue forecast for particular revenue streams. ;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: landing_forecast_month {
    type: date
    datatype: date
    sql: ${TABLE}.landing_forecast_month ;;
    description: "Month we are trying to forecast the landing revenue for."
  }

  dimension: contract_id {
    type: number
    sql: ${TABLE}.contract_id ;;
    description: "Contract ID of a given revenue we are predicting."
  }

  dimension: new_revenue_stream {
    type: string
    sql: ${TABLE}.new_revenue_stream ;;
    description: "Revenue stream name to be forecasted."
  }

  dimension: landing_forecast_amount_usd {
    hidden: yes
    type: string
    sql: ${TABLE}.landing_forecast_amount_usd ;;
    description: "Amount in USD we are predicting for a given product and contract to land in the end of the month for revenues."
  }

  dimension: realized_revenue_usd {
    hidden: yes
    type: string
    sql: ${TABLE}.realized_revenue_usd ;;
    description: "Amount in USD of actual revenue made in a given month."
  }

  dimension: unique_key {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: ""
  }

  dimension: forecasted_date {
    type: date
    datatype: date
    sql: ${TABLE}.partition_date ;;
    description: "Date on which the landing forecast was made."
  }

#}


##################
#--- MEASURES ---#
##################

#{

  measure: sum_landing_forecast_amount_usd {
    type: sum
    sql: ${landing_forecast_amount_usd} ;;
    value_format_name: usd_0
    description: "Forecasted Amount for the specific contract and revenue stream in the given landing month."
  }

  measure: sum_realized_revenue_usd {
    type: sum
    sql: ${realized_revenue_usd} ;;
    value_format_name: usd_0
    description: "Actual Revenue on the contract and revenue stream in the given landing month."
  }

#}


}
