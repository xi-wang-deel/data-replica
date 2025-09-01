view: fx_forecast_cash_classified_comparison {
  sql_table_name:
   -- if dev -- dev_analytics.treasury.fx_forecast_cash_classified_comparison
   -- if prod -- analytics.treasury.fx_forecast_cash_classified_comparison
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ANTONIN_JANMOT' ;;
## Created date:08/27/25;;
## Updated date:08/27/25;;
## Description:None;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "PK. Surrogate of currency, direction, forecast_type_aggregated & forecast_date."
  }

  dimension: forecast_type_aggregated {
    type: string
    sql: ${TABLE}.forecast_type_aggregated ;;
    description: "Entity being forecasted, aggregated to match with cash classification."
  }

  dimension: direction {
    type: string
    sql: ${TABLE}.direction ;;
    description: "Direction of the entity reported. Help to know if the money will be a positive or negative impact on the balance."
  }

  dimension: currency {
    type: string
    sql: ${TABLE}.currency ;;
    description: "Currency of the forecast."
  }

  dimension_group: forecast {
    type: time
    timeframes: [
      date,
      week,
      month
    ]
    sql: ${TABLE}.forecast_date ;;
    description: "Date of the forecast"
  }

#}

}
