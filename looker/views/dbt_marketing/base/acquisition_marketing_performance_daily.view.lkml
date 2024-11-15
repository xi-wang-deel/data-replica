view: acquisition_marketing_performance_daily {
  fields_hidden_by_default: yes
  sql_table_name:
  -- if dev -- dev_analytics.marketing.acquisition_marketing_performance_daily
  -- if prod -- analytics.marketing.acquisition_marketing_performance_daily
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'NILAY TURMEN' ;;
## Created date:04/11/24;;
## Updated date:04/11/24;;
## Description:'Model that integrates cost, click, and impression data from paid platform APIs with conversions attributed to acquisition marketing efforts.';;

#}

##################
#---DIMENSIONS---#
##################

  dimension: unique_key {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.unique_key ;;
  }

##################
#---MEASURES---#
##################

  measure: opportunities_closed_won_marketing_direct {
    type: sum
    group_label: "Conversions"
    label: "# Opportunities Closed Won - Marketing Direct"
    sql: ${TABLE}.opportunities_closed_won_marketing_direct ;;
    description: "The number of new logo opportunities qualified through direct marketing, that have closed as won."
    value_format_name: decimal_1
  }

  measure: opportunities_closed_won_marketing_influenced {
    type: sum
    group_label: "Conversions"
    label: "# Opportunities Closed Won - Marketing Influenced"
    sql: ${TABLE}.opportunities_closed_won_marketing_influenced ;;
    description: "The number of new logo opportunities qualified through marketing influence, that have closed as won."
    value_format_name: decimal_1
  }

  measure: opportunities_sales_qualified_marketing_direct {
    type: sum
    group_label: "Conversions"
    label: "# SQO - Marketing Direct"
    sql: ${TABLE}.opportunities_sales_qualified_marketing_direct ;;
    description: "The number of new logo opportunities qualified through direct marketing and stamped with sales qualified date."
    value_format_name: decimal_1
  }

  measure: opportunities_sales_qualified_marketing_influenced {
    type: sum
    group_label: "Conversions"
    label: "# SQO - Marketing Influenced"
    sql: ${TABLE}.opportunities_sales_qualified_marketing_influenced ;;
    description: "The number of new logo opportunities qualified through marketing influence and stamped with sales qualified date."
    value_format_name: decimal_1
  }

  measure: website_sessions {
    type: sum
    hidden: yes
    sql: ${TABLE}.website_sessions ;;
  }

  measure: user_sessions {
    type: sum
    hidden: yes
    sql: ${TABLE}.user_sessions ;;
  }


measure: demo_booked_sessions {
  type: sum
  hidden: yes
  sql: ${TABLE}.demo_booked_sessions ;;
}

measure: call_booked_sessions {
  type: sum
  hidden: yes
  sql: ${TABLE}.call_booked_sessions ;;
}

measure: resource_download_sessions {
  type: sum
  hidden: yes
  sql: ${TABLE}.resource_download_sessions ;;
}

}
