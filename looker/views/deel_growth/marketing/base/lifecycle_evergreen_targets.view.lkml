view: lifecycle_evergreen_targets {

  sql_table_name:
  -- if dev -- dev_analytics.marketing.lifecycle_evergreen_targets
  -- if prod -- analytics.marketing.lifecycle_evergreen_targets
  ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'GAVIN_FRIEL' ;;
## Created date:08/28/25;;
## Updated date:08/28/25;;
## Description:None;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    sql: ${TABLE}.unique_key ;;
    description: ""
    hidden: yes
  }

  dimension_group: reporting_date {
    label: "Date"
    type: time
    timeframes: [date, week, month, quarter, year]
    sql: ${TABLE}.reporting_date ;;
    description: ""
  }

  dimension: campaign_id {
    type: string
    sql: ${TABLE}.campaign_id ;;
    description: ""
  }

  dimension: campaign_name {
    type: string
    sql: ${TABLE}.campaign_name ;;
    description: ""
  }


##################
#----MEASURES----#
##################

  measure: opportunities_sales_qualified {
    type: sum
    group_label: "Conversions"
    label: "# SQO"
    sql: ${TABLE}.sqo_target_daily ;;
    description: ""
    value_format_name: decimal_1
  }

#}

}
