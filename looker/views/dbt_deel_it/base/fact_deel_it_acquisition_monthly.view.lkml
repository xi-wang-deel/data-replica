view: fact_deel_it_acquisition_monthly {
  sql_table_name:
   -- if dev -- dev_analytics.deel_it.fact_deel_it_acquisition_monthly
   -- if prod -- analytics.deel_it.fact_deel_it_acquisition_monthly
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PETE_OWLETT' ;;
## Created date:09/27/24;;
## Updated date:09/27/24;;
## Description:'Monthly acquisition metrics for Deel IT';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique key for Hofy revenue data load on organization, revenue stream and date."
  }

  dimension_group: date_month {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.date_month ;;
    description: "The calendar month in which the metric value was achieved. This is attributed to each metric events. E.g. when we count SQLs in january, we count the number of opportuntities that converted to SQLs in january, NOT the number of opportunities initially created in january that eventually converted to SQLs in later months."
  }

  dimension: customer_acquisition_channel_l1 {
    type: string
    sql: ${TABLE}.customer_acquisition_channel_l1 ;;
    description: "Legacy Hofy acquisition channels https://www.notion.so/hofy/Customer-Acquisition-Channels-44fe65c5e7eb43168c1081deed08c99e?pvs=4"
  }

  dimension: metric_name {
    type: string
    sql: ${TABLE}.metric_name ;;
    description: "The attribution report is stored in long form, so we have a row for each value of each metric. This column holds the label for the metric name."
  }

  dimension: metric_value {
    type: number
    sql: ${TABLE}.metric_value ;;
    description: "The attribution report is stored in long form, so we have a row for each value of each metric. This column holds the value for the metric outputs itself."
  }

#}

}
