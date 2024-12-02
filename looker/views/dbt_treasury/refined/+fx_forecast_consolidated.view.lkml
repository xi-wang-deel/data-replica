include: "/looker/views/dbt_treasury/base/fx_forecast_consolidated.view.lkml"

view: +fx_forecast_consolidated {

##################
#---VIEW ADMIN---#
##################

## Owner: Antonin Janmot
## Created date: 2024-09-19
## Updated date: 2024-09-19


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

  measure: forecast_amount_usd {
    type: sum
    label: "Forecast Amount USD"
    sql: ${TABLE}.forecast_amount_usd ;;
    value_format_name: currency_value_format
    description: "Forecast amount in USD."
  }

  measure: signed_forecast_amount_usd {
    type: sum
    label: "Signed Forecast Amount USD"
    sql: ${TABLE}.signed_forecast_amount_usd ;;
    value_format_name: currency_value_format
    description: "Forecasted amount in USD. If the direction is OUTGOING the value will be negative."
  }

  measure: fact_amount_usd {
    type: sum
    label: "Fact Amount USD"
    sql: ${TABLE}.fact_amount_usd ;;
    value_format_name: currency_value_format
    description: "Fact amount in USD."
  }

  measure: signed_fact_amount_usd {
    type: sum
    label: "Signed Fact Amount USD"
    sql: ${TABLE}.signed_fact_amount_usd ;;
    value_format_name: currency_value_format
    description: "Fact amount in USD. If the direction is OUTGOING the value will be negative."
  }

  measure: forecast_amount_lc {
    type: sum
    label: "Forecast Amount LC"
    sql: ${TABLE}.forecast_amount_lc ;;
    value_format_name: currency_value_format
    description: "Forecast amount in LC."
  }

  measure: signed_forecast_amount_lc {
    type: sum
    label: "Signed Forecast Amount LC"
    sql: ${TABLE}.signed_forecast_amount_lc ;;
    value_format_name: currency_value_format
    description: "Forecasted amount in LC. If the direction is OUTGOING the value will be negative."
  }

  measure: fact_amount_lc {
    type: sum
    label: "Fact Amount LC"
    sql: ${TABLE}.fact_amount_lc ;;
    value_format_name: currency_value_format
    description: "Fact amount in LC."
  }

  measure: signed_fact_amount_lc {
    type: sum
    label: "Signed Fact Amount LC"
    sql: ${TABLE}.signed_fact_amount_lc ;;
    value_format_name: currency_value_format
    description: "Fact amount in LC. If the direction is OUTGOING the value will be negative."
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
