view: rpt_fx_forecast_consolidated_history {
  sql_table_name:
   -- if dev -- dev_analytics.rpt_treasury.rpt_fx_forecast_consolidated_history
   -- if prod -- analytics.rpt_treasury.rpt_fx_forecast_consolidated_history
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ANTONIN_JANMOT' ;;
## Created date:12/30/24;;
## Updated date:12/30/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "PK. Surrogate of currency, direction, forecast_type & forecast_date."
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

  dimension_group: partition {
    type: time
    timeframes: [
      date,
      week
    ]
    sql: ${TABLE}.partition_date ;;
    description: "Date of the snapshot"
  }

#}

}
