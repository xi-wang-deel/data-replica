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

  measure: opportunities_sales_qualified_marketing_direct {
    type: number
    group_label: "Conversions"
    label: "# SQO - Marketing Direct"
    sql: case when ${has_product} then ${acquisition_marketing_performance_product_daily.opportunities_sales_qualified_marketing_direct_non_additive}
      else ${acquisition_marketing_performance_daily.opportunities_sales_qualified_marketing_direct} end ;;
    description: "The number of new logo opportunities qualified through direct marketing and stamped with sales qualified date."
    value_format_name: decimal_1
  }

  measure: opportunities_sales_qualified_marketing_influenced {
    type: number
    group_label: "Conversions"
    label: "# SQO - Marketing Influenced"
    sql: case when ${has_product} then ${acquisition_marketing_performance_product_daily.opportunities_sales_qualified_marketing_influenced_non_additive}
      else ${acquisition_marketing_performance_daily.opportunities_sales_qualified_marketing_influenced} end ;;
    description: "The number of new logo opportunities qualified through marketing influence and stamped with sales qualified date."
    value_format_name: decimal_1
  }

  measure: opportunities_closed_won_marketing_direct {
    type: number
    group_label: "Conversions"
    label: "# Opportunities Closed Won - Marketing Direct"
    sql: case when ${has_product} then ${acquisition_marketing_performance_product_daily.opportunities_closed_won_marketing_direct_non_additive}
    else ${acquisition_marketing_performance_daily.opportunities_closed_won_marketing_direct} end ;;
    description: "The number of new logo opportunities qualified through direct marketing, that have closed as won."
    value_format_name: decimal_1
  }

  measure: opportunities_closed_won_marketing_influenced {
    type: number
    group_label: "Conversions"
    label: "# Opportunities Closed Won - Marketing Influenced"
    sql: case when ${has_product} then ${acquisition_marketing_performance_product_daily.opportunities_closed_won_marketing_influenced_non_additive}
    else ${acquisition_marketing_performance_daily.opportunities_closed_won_marketing_influenced} end ;;
    description: "The number of new logo opportunities qualified through marketing influence, that have closed as won."
    value_format_name: decimal_1
  }

  measure: website_sessions {
    type: number
    group_label: "Sessions"
    label: "# Website Sessions"
    sql: case when ${has_product} then ${acquisition_marketing_performance_product_daily.website_sessions_non_additive}
      else ${acquisition_marketing_performance_daily.website_sessions} end ;;
    description: "Number of sessions on the Deel website"
  }

  measure: user_sessions {
    type: number
    group_label: "Sessions"
    label: "# User Sessions"
    sql: case when ${has_product} then ${acquisition_marketing_performance_product_daily.user_sessions_non_additive}
      else ${acquisition_marketing_performance_daily.user_sessions} end ;;
    description: "Number of sessions on the Deel website by a logged in user"
  }

  measure: demo_booked_sessions {
    type: number
    group_label: "Sessions"
    label: "# Sessions - Demo Booked"
    sql: case when ${has_product} then ${acquisition_marketing_performance_product_daily.demo_booked_sessions_non_additive}
      else ${acquisition_marketing_performance_daily.demo_booked_sessions} end ;;
    description: "Number of sessions on the Deel website where the user booked a demo"
  }

  measure: call_booked_sessions {
    type: number
    group_label: "Sessions"
    label: "# Sessions - Call Booked"
    sql: case when ${has_product} then ${acquisition_marketing_performance_product_daily.call_booked_sessions_non_additive}
      else ${acquisition_marketing_performance_daily.call_booked_sessions} end ;;
    description: "Number of sessions on the Deel website where the user booked a call"
  }

  measure: resource_download_sessions {
    type: number
    group_label: "Sessions"
    label: "# Sessions - Resource Downloaded"
    sql: case when ${has_product} then ${acquisition_marketing_performance_product_daily.resource_download_sessions_non_additive}
      else ${acquisition_marketing_performance_daily.resource_download_sessions} end ;;
    description: "Number of sessions on the Deel website where the user downloaded a resource"
  }

#---Ratios---#

  measure: sqo_to_closed_won_marketing_direct {
    group_label: "Pipeline Ratios"
    label: "% SQO to Closed Won  - Marketing Direct"
    type: number
    sql: ${opportunities_closed_won_marketing_direct} / nullif(${opportunities_sales_qualified_marketing_direct}, 0)  ;;
    description: "% of new logo SQOs qualified through direct marketing that where Won."
    value_format_name: percent_1
  }

  measure: sqo_to_closed_won_marketing_influenced {
    group_label: "Pipeline Ratios"
    label: "% SQO to Closed Won  - Marketing Influenced"
    type: number
    sql: ${opportunities_closed_won_marketing_influenced} / nullif(${opportunities_sales_qualified_marketing_influenced}, 0)  ;;
    description: "% of new logo SQOs qualified through marketing influence that where Won."
    value_format_name: percent_1
  }

  measure: roi {
    group_label: "Ratios"
    label: "% ROI"
    type: number
    sql: ${acquisition_marketing_performance_product_daily.estimated_arr_forecast_marketing_direct} / nullif(${acquisition_marketing_performance_product_daily.cost}, 0)  ;;
    description: "% expected ARR over Cost."
    value_format_name: percent_1
  }

  measure: impression_to_click {
    group_label: "Ratios"
    label: "% CTR"
    type: number
    sql: nullif(${acquisition_marketing_performance_product_daily.clicks}, 0) / nullif(${acquisition_marketing_performance_product_daily.impressions}, 0)  ;;
    description: "% impression to click conversion rate."
    value_format_name: percent_2
  }

  measure: engagement_rate {
    group_label: "Ratios"
    label: "% Engagement Rate"
    type: number
    sql: nullif(${acquisition_marketing_performance_product_daily.platform_engagements}, 0) / nullif(${acquisition_marketing_performance_product_daily.impressions}, 0)  ;;
    description: "Avg. ad engagement rate per impression"
    value_format_name: percent_2
  }

#---Cost per Metric---#

  measure: cost_per_sqo {
    group_label: "Cost per Metric"
    label: "$ Cost per SQO - Marketing Direct"
    type: number
    sql: nullif(${acquisition_marketing_performance_product_daily.cost}, 0) / nullif(${opportunities_sales_qualified_marketing_direct}, 0)  ;;
    description: "The average amount a SQO costs."
    value_format_name: usd_0
  }

  measure: cost_per_click {
    group_label: "Cost per Metric"
    label: "$ CPC"
    type: number
    sql: nullif(${acquisition_marketing_performance_product_daily.cost}, 0) / nullif(${acquisition_marketing_performance_product_daily.clicks}, 0)  ;;
    description: "The average amount charged per individual click on campaign."
    value_format_name: usd
  }

  measure: cost_per_mile {
    group_label: "Cost per Metric"
    label: "$ CPM"
    type: number
    sql: nullif(${acquisition_marketing_performance_product_daily.cost}, 0) / nullif((${acquisition_marketing_performance_product_daily.impressions}/1000), 0)  ;;
    description: "The average amount charged per individual click on campaign."
    value_format_name: usd
  }

  measure: cost_per_engagement {
    group_label: "Cost per Metric"
    label: "$ Cost per Engagement"
    type: number
    sql: nullif(${acquisition_marketing_performance_product_daily.cost}, 0) / nullif(${acquisition_marketing_performance_product_daily.platform_engagements}, 0)  ;;
    description: "The average amount charged per ad engagement on campaign."
    value_format_name: usd
  }

  measure: cost_per_download {
    group_label: "Cost per Download"
    label: "$ Cost per Download"
    type: number
    sql: nullif(${acquisition_marketing_performance_product_daily.cost}, 0) / nullif((${acquisition_marketing_performance_product_daily.downloads}/1000), 0)  ;;
    description: "The average amount charged per individual click on campaign."
    value_format_name: usd
  }

  measure: demo_booked_rate {
    group_label: "Ratios"
    label: "% Demo Booked"
    sql: ${demo_booked_sessions} / nullif(${website_sessions}, 0) ;;
    value_format_name: percent_1
    description: "% of website sessions where the user booked a demo"
  }

  measure: call_booked_rate {
    group_label: "Ratios"
    label: "% Call Booked"
    sql: ${call_booked_sessions} / nullif(${website_sessions}, 0) ;;
    value_format_name: percent_1
    description: "% of website sessions where the user booked a call"
  }

  measure: resource_download_rate {
    group_label: "Ratios"
    label: "% Resource Downloaded"
    sql: ${resource_download_sessions} / nullif(${website_sessions}, 0) ;;
    value_format_name: percent_1
    description: "% of website sessions where the user downloaded a resource"
  }

}
