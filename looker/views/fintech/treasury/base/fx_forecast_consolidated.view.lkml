view: fx_forecast_consolidated {
  sql_table_name:
   -- if dev -- dev_analytics.treasury.fx_forecast_consolidated
   -- if prod -- analytics.treasury.fx_forecast_consolidated
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ANTONIN_JANMOT' ;;
## Created date:11/26/24;;
## Updated date:11/26/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    sql: ${TABLE}.unique_key ;;
    description: "PK. Surrogate of currency, direction, forecast_type & forecast_date."
  }

  dimension: forecast_source {
    type: string
    sql: ${TABLE}.forecast_source ;;
    description: "Source of the forecast: machine_learning or heuristic"
  }

  dimension: forecast_type {
    type: string
    sql: ${TABLE}.forecast_type ;;
    description: "Entity being forecasted."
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
