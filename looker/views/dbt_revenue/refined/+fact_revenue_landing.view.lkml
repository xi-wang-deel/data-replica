include: "/looker/views/dbt_revenue/base/fact_revenue_landing.view.lkml"

view: +fact_revenue_landing {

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

  dimension: forecast_month_offset_amount {
    hidden: yes
    type: number
    sql: datediff(month,
          date_trunc(month, ${forecasted_date}::date),
          date_trunc(month, ${landing_forecast_month}::date)) ;;
    value_format_name: decimal_0
    description: "Number of months between when the forecast was made, and what month is getting forcasted.
      For example, If we are forecasting this month's revenue, then the offset is 0. If we are forecasting last month's revenue, the offset would be -1. If we are forecasting next month's revenue, the offset would be 1."
  }

  dimension: forecast_month_offset {
    type: string
    case: {
      when: {
        sql: ${forecast_month_offset_amount} = -1 ;;
        label: "Last Month"
      }
      when: {
        sql: ${forecast_month_offset_amount} = 0 ;;
        label: "This Month"
      }
    }
    description: "Which month to forecast, relative to when the landing forecast was made."
  }

#}

##################
#--- MEASURES ---#
##################

#{

  measure: pct_forecast_to_realized_revenue {
    type: number
    sql: ${sum_landing_forecast_amount_usd} / ${sum_realized_revenue_usd} ;;
    value_format_name: percent_1
    description: "Forecasted Amount divided by Realized Revenue."
  }

  measure: diff_forecast_to_realized_revenue {
    type: number
    sql: ${sum_landing_forecast_amount_usd} - ${sum_realized_revenue_usd} ;;
    value_format_name: usd_0
    description: "Forecasted Amount subtracted by Realized Revenue."
  }

  measure: pct_forecast_error {
    hidden: yes
    type: number
    sql: ${pct_forecast_to_realized_revenue} - 1 ;;
    value_format_name: percent_2
    description: "Pct Forecast to Realized Revenue subtracted by 1."
  }

#}

############################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
############################################

#{
#}


}
