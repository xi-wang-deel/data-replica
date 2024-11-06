include: "/looker/views/dbt_marketing/base/acquisition_marketing_performance_product_daily.view.lkml"

view: +acquisition_marketing_performance_product_daily {

##################
#---DIMENSIONS---#
##################

  dimension: has_product {
    hidden: yes
    type: yesno
    sql: {% if primary_product_code._is_selected or primary_product_code._is_filtered%}
          true
        {% else %}
          false
        {% endif %} ;;
  }

##################
#---MEASURES---#
##################

  measure: num_sales_qualified {
    type: number
    group_label: "Conversions"
    label: "# SQO"
    sql: case when ${has_product} then ${acquisition_marketing_performance_product_daily.num_sales_qualified_non_additive}
      else ${acquisition_marketing_performance_daily.num_sales_qualified} end ;;
    description: "The number of new logo opportunities stamped with sales qualified date."
    value_format_name: decimal_1
  }

  measure: num_marketing_direct_sqo {
    type: number
    group_label: "Conversions"
    label: "# SQO - Marketing Direct"
    sql: case when ${has_product} then ${acquisition_marketing_performance_product_daily.num_marketing_direct_sqo_non_additive}
      else ${acquisition_marketing_performance_daily.num_marketing_direct_sqo} end ;;
    description: "The number of new logo opportunities qualified through direct marketing and stamped with sales qualified date."
    value_format_name: decimal_1
  }

  measure: num_marketing_influenced_sqo {
    type: number
    group_label: "Conversions"
    label: "# SQO - Marketing Influenced"
    sql: case when ${has_product} then ${acquisition_marketing_performance_product_daily.num_marketing_influenced_sqo_non_additive}
      else ${acquisition_marketing_performance_daily.num_marketing_influenced_sqo} end ;;
    description: "The number of new logo opportunities qualified through marketing influence and stamped with sales qualified date."
    value_format_name: decimal_1
  }

  measure: num_closed_won {
    type: number
    group_label: "Conversions"
    label: "# Opportunities Closed Won"
    sql: case when ${has_product} then ${acquisition_marketing_performance_product_daily.num_closed_won_non_additive}
    else ${acquisition_marketing_performance_daily.num_closed_won} end ;;
    description: "The number of new logo opportunities that have closed as won."
    value_format_name: decimal_1
  }

  measure: num_marketing_direct_closed_won {
    type: number
    group_label: "Conversions"
    label: "# Opportunities Closed Won - Marketing Direct"
    sql: case when ${has_product} then ${acquisition_marketing_performance_product_daily.num_marketing_direct_closed_won_non_additive}
    else ${acquisition_marketing_performance_daily.num_marketing_direct_closed_won} end ;;
    description: "The number of new logo opportunities qualified through direct marketing, that have closed as won."
    value_format_name: decimal_1
  }

  measure: num_marketing_influenced_closed_won {
    type: number
    group_label: "Conversions"
    label: "# Opportunities Closed Won - Marketing Influenced"
    sql: case when ${has_product} then ${acquisition_marketing_performance_product_daily.num_marketing_influenced_closed_won_non_additive}
    else ${acquisition_marketing_performance_daily.num_marketing_influenced_closed_won} end ;;
    description: "The number of new logo opportunities qualified through marketing influence, that have closed as won."
    value_format_name: decimal_1
  }


#---Ratios---#

  measure: sqo_to_closed_won {
    group_label: "Pipeline Ratios"
    label: "% SQO to Closed Won"
    type: number
    sql: ${num_closed_won} / nullif(${num_sales_qualified}, 0)  ;;
    description: "% of new logo SQOs that where Won."
    value_format_name: percent_2
  }

  measure: sqo_to_closed_won_marketing_direct {
    group_label: "Pipeline Ratios"
    label: "% SQO to Closed Won  - Marketing Direct"
    type: number
    sql: ${num_marketing_direct_closed_won} / nullif(${num_marketing_direct_sqo}, 0)  ;;
    description: "% of new logo SQOs qualified through direct marketing that where Won."
    value_format_name: percent_2
  }

  measure: sqo_to_closed_won_marketing_influenced {
    group_label: "Pipeline Ratios"
    label: "% SQO to Closed Won  - Marketing Influenced"
    type: number
    sql: ${num_marketing_influenced_closed_won} / nullif(${num_marketing_influenced_sqo}, 0)  ;;
    description: "% of new logo SQOs qualified through marketing influence that where Won."
    value_format_name: percent_2
  }

  measure: roi {
    group_label: "Ratios"
    label: "% ROI"
    type: number
    sql: ${acquisition_marketing_performance_product_daily.estimated_arr_forecast_sales_qualified} / nullif(${acquisition_marketing_performance_product_daily.cost}, 0)  ;;
    description: "% expected ARR over Cost."
    value_format_name: percent_2
  }

  measure: impression_to_click {
    group_label: "Ratios"
    label: "% CTR"
    type: number
    sql: nullif(${acquisition_marketing_performance_product_daily.num_clicks}, 0) / nullif(${acquisition_marketing_performance_product_daily.num_impressions}, 0)  ;;
    description: "% impression to click conversion rate."
    value_format_name: percent_2
  }

#---Cost per Metric---#

  measure: cost_per_sqo {
    group_label: "Cost per Metric"
    label: "$ Cost per SQO"
    type: number
    sql: nullif(${acquisition_marketing_performance_product_daily.cost}, 0) / nullif(${num_sales_qualified}, 0)  ;;
    description: "The average amount a SQO costs."
    value_format_name: usd
  }

  measure: cost_per_click {
    group_label: "Cost per Metric"
    label: "$ CPC"
    type: number
    sql: nullif(${acquisition_marketing_performance_product_daily.cost}, 0) / nullif(${acquisition_marketing_performance_product_daily.num_clicks}, 0)  ;;
    description: "The average amount charged per individual click on campaign."
    value_format_name: usd
  }

  measure: cost_per_mile {
    group_label: "Cost per Metric"
    label: "$ CPM"
    type: number
    sql: nullif(${acquisition_marketing_performance_product_daily.cost}, 0) / nullif((${acquisition_marketing_performance_product_daily.num_impressions}/1000), 0)  ;;
    description: "The average amount charged per individual click on campaign."
    value_format_name: usd
  }

}
