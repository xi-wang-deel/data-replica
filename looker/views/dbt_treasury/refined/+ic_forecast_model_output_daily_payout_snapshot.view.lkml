include: "/looker/views/dbt_treasury/base/ic_forecast_model_output_daily_payout_snapshot.view.lkml"

view: +ic_forecast_model_output_daily_payout_snapshot {

##################
#---VIEW ADMIN---#
##################

## Owner: Antonin Janmot
## Created date: 2024-09-19
## Updated date: 2024-09-19



##################
#---PARAMETERS---#
##################

  parameter: snapshot_date_1 {
    type: date
    description: "First snapshot date to perform comparison."
  }

  parameter: snapshot_date_2 {
    type: date
    description: "Second snapshot date to perform comparison."
  }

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

  measure: sum_one_day_forecast_snapshot_date_1_usd {
    label: "Snapshot Date 1 - One Day Forecast Amount USD"
    type:  sum
    value_format_name: currency_value_format
    sql: case
          when ${TABLE}.snapshot_saved_date = {% parameter snapshot_date_1 %} then ${TABLE}.one_day_forecast_usd
         end;;
    description: "Forecasted payout value for this date, agg_type and agg_column and snapshot date 1."
  }

  measure: sum_one_day_forecast_snapshot_date_2_usd {
    label: "Snapshot Date 2 - One Day Forecast Amount USD"
    type:  sum
    value_format_name: currency_value_format
    sql: case
          when ${TABLE}.snapshot_saved_date = {% parameter snapshot_date_2 %} then ${TABLE}.one_day_forecast_usd
         end;;
    description: "Forecasted payout value for this date, agg_type and agg_column and snapshot date 2."
  }

  measure: sum_three_day_forecast_snapshot_date_1_usd {
    label: "Snapshot Date 1 - Three Day Forecast Amount USD"
    type:  sum
    value_format_name: currency_value_format
    sql: case
          when ${TABLE}.snapshot_saved_date = {% parameter snapshot_date_1 %} then ${TABLE}.three_day_forecast_usd
         end;;
    description: "Forecasted three day payout value for this date, agg_type and agg_column and snapshot date 1."
  }

  measure: sum_three_day_forecast_snapshot_date_2_usd {
    label: "Snapshot Date 2 - Three Day Forecast Amount USD"
    type:  sum
    value_format_name: currency_value_format
    sql: case
          when ${TABLE}.snapshot_saved_date = {% parameter snapshot_date_2 %} then ${TABLE}.three_day_forecast_usd
         end;;
    description: "Forecasted three day payout value for this date, agg_type and agg_column and snapshot date 2."
  }

  measure: data_freshness {
    type: min
    group_label: "Metadata"
    description: "Data freshness calculated based on the most recent update from the model, in hours"
    value_format_name: decimal_1
    sql: datediff(minute, ${TABLE}.saved_at, CURRENT_TIMESTAMP()) / 60 ;;
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}



}
