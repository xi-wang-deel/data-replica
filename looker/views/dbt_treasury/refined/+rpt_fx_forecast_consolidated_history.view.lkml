include: "/looker/views/dbt_treasury/base/rpt_fx_forecast_consolidated_history.view.lkml"

view: +rpt_fx_forecast_consolidated_history {

##################
#---VIEW ADMIN---#
##################

## Owner: Antonin Janmot
## Created date: 2024-12-30
## Updated date: 2024-12-30


##################
#---PARAMETERS---#
##################

#{

  parameter: snapshot_date_1 {
    type: date
    description: "First snapshot date to perform comparison."
  }

  parameter: snapshot_date_2 {
    type: date
    description: "Second snapshot date to perform comparison."
  }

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

  measure: forecast_amount_lc {
    type: sum
    label: "Forecast Amount LC"
    sql: ${TABLE}.forecast_amount_lc ;;
    value_format_name: currency_value_format
    description: "Forecast amount in LC."
  }

  measure: forecast_amount_snapshot_date_1_usd {
    label: "Snapshot Date 1 - Forecast Amount USD"
    type: sum
    value_format_name: currency_value_format
    sql: case
          when ${TABLE}.partition_date = {% parameter snapshot_date_1 %} then ${TABLE}.forecast_amount_usd
         end;;
    description: "Forecasted amount for snapshot date 1."
  }

    measure: forecast_amount_snapshot_date_2_usd {
    label: "Snapshot Date 2 - Forecast Amount USD"
    type: sum
    value_format_name: currency_value_format
    sql: case
          when ${TABLE}.partition_date = {% parameter snapshot_date_2 %} then ${TABLE}.forecast_amount_usd
         end;;
    description: "Forecasted amount for snapshot date 2."
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
