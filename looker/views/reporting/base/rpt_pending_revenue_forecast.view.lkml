view: rpt_pending_revenue_forecast {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_payments.rpt_pending_revenue_forecast
    -- if prod -- analytics.dbt_payments.rpt_pending_revenue_forecast
    ;;
##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ISIN_PESCH' ;;
## Created date:11/08/23;;
## Updated date:11/08/23;;
## Description:Description: Requested by Markiyan in order to  predicts the monthly revenue that will be paid based on historic payments;;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension_group: month {
    type: time
    sql: ${TABLE}.month ;;
    timeframes: [month, quarter, year]
    datatype: date
    description: "Month of revenue"
  }

#}

##################
#----MEASURES----#
##################

#{
  measure: high_confidence_pending_revenue_amount {
    type: sum
    sql: ${TABLE}.high_confidence_pending_revenue_amount ;;
    description: "How much revenue we're still expecting to be paid with high probability (because these clients paid in last 2 months)"
  }

  measure: paid_revenue_amount {
    type: sum
    sql: ${TABLE}.paid_revenue_amount ;;
    description: "Revenue that was actually paid from Contractor fees category"
  }

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}
