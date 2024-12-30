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

  measure: opportunities_sales_qualified_marketing_total {
    type: number
    group_label: "Conversions"
    label: "# SQOs"
    sql: case
          when ${has_product} then (${acquisition_marketing_performance_product_daily.opportunities_sales_qualified_marketing_influenced_non_additive} + ${acquisition_marketing_performance_product_daily.opportunities_sales_qualified_marketing_direct_non_additive})
          else (${acquisition_marketing_performance_daily.opportunities_sales_qualified_marketing_influenced} + ${acquisition_marketing_performance_daily.opportunities_sales_qualified_marketing_direct})
        end ;;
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

  measure: opportunities_closed_won_marketing_total {
    type: number
    group_label: "Conversions"
    label: "# Opportunities Closed Won - Marketing Total"
    sql: case when ${has_product} then (${acquisition_marketing_performance_product_daily.opportunities_closed_won_marketing_influenced_non_additive} + ${acquisition_marketing_performance_product_daily.opportunities_closed_won_marketing_direct_non_additive})
      else (${acquisition_marketing_performance_daily.opportunities_closed_won_marketing_influenced} + ${acquisition_marketing_performance_daily.opportunities_closed_won_marketing_direct})  end ;;
    description: "The total number opportunities, that have closed as won."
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
    label: "% SQO to Closed Won - Marketing Direct"
    type: number
    sql: ${opportunities_closed_won_marketing_direct} / nullif(${opportunities_sales_qualified_marketing_direct}, 0)  ;;
    description: "% of new logo SQOs qualified through direct marketing that where Won."
    value_format_name: percent_1
  }

  measure: sqo_to_closed_won_marketing_influenced {
    group_label: "Pipeline Ratios"
    label: "% SQO to Closed Won - Marketing Influenced"
    type: number
    sql: ${opportunities_closed_won_marketing_influenced} / nullif(${opportunities_sales_qualified_marketing_influenced}, 0)  ;;
    description: "% of new logo SQOs qualified through marketing influence that where Won."
    value_format_name: percent_1
  }

  measure: sqo_to_closed_won_marketing_total {
    group_label: "Pipeline Ratios"
    label: "% SQO to Closed Won - Marketing Total"
    type: number
    sql: ${opportunities_closed_won_marketing_total} / nullif(${opportunities_sales_qualified_marketing_total}, 0)  ;;
    description: "% of new logo SQOs qualified through marketing influence that where Won."
    value_format_name: percent_1
  }

  measure: roi {
    group_label: "Ratios"
    label: "% ROI"
    type: number
    sql: ${acquisition_marketing_performance_product_daily.estimated_arr_forecast_marketing_total} / nullif(${acquisition_marketing_performance_product_daily.cost}, 0)  ;;
    description: "% expected ARR over Cost."
    value_format_name: percent_1
  }

  measure: roi_acq {
    group_label: "Ratios"
    label: "% ROI: Acq"
    type: number
    sql: ${acquisition_marketing_performance_product_daily.estimated_arr_forecast_marketing_total} / nullif(${acquisition_marketing_performance_product_daily.cost_acq}, 0)  ;;
    description: "% expected ARR over $ Acq. Cost."
    value_format_name: percent_1
  }

  measure: est_arr_per_sqo_marketing_direct {
    group_label: "MRR / ARR"
    label: "$ Est. ARR per SQO [$]: Marketing Direct"
    type: number
    sql:  ${acquisition_marketing_performance_product_daily.estimated_arr_forecast_marketing_direct} / nullif(${opportunities_sales_qualified_marketing_direct}, 0)  ;;
    description: "% Est. ARR per SQO: Marketing Direct"
    value_format_name: usd_0
  }

  measure: est_arr_per_sqo_marketing_total {
    group_label: "MRR / ARR"
    label: "$ Est. ARR per SQO [$]: Marketing Total"
    type: number
    sql:  ${acquisition_marketing_performance_product_daily.estimated_arr_forecast_marketing_total} / nullif(${opportunities_sales_qualified_marketing_total}, 0)  ;;
    description: "% Est. ARR per SQO: Marketing Total"
    value_format_name: usd_0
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

  measure: download_to_srl_ratio {
    group_label: "Ratios"
    label: "% Download to SRL"
    type: number
    sql: nullif(${acquisition_marketing_performance_product_daily.prospects_sales_ready}, 0) / nullif(${acquisition_marketing_performance_product_daily.downloads}, 0)  ;;
    description: "Avg. percentage of Downloads which turn to SRL"
    value_format_name: percent_2
  }

  measure: download_to_sqo_ratio {
    group_label: "Ratios"
    label: "% Download to SQO"
    type: number
    sql: nullif(${opportunities_sales_qualified_marketing_total}, 0) / nullif(${acquisition_marketing_performance_product_daily.downloads}, 0)  ;;
    description: "Avg. percentage of Downloads which turn to SQO"
    value_format_name: percent_2
  }

  measure: demo_to_sqo_ratio {
    group_label: "Ratios"
    label: "% Demo to SQO"
    type: number
    sql: nullif(${opportunities_sales_qualified_marketing_total}, 0) / nullif(${acquisition_marketing_performance_product_daily.prospects_demo_occurred}, 0)  ;;
    description: "Avg. percentage of Demos which turn to SQO"
    value_format_name: percent_2
  }

#---Cost per Metric---#

  measure: cost_per_closed_won {
    group_label: "Cost per Metric"
    label: "$ Cost per Closed Won - Marketing Direct"
    type: number
    sql: nullif(${acquisition_marketing_performance_product_daily.cost}, 0) / nullif(${opportunities_closed_won_marketing_direct}, 0)  ;;
    description: "The average amount a Closed Won Opportunity costs."
    value_format_name: usd_0
  }

  measure: cost_per_closed_won_total {
    group_label: "Cost per Metric"
    label: "$ Cost per Closed Won - Marketing Total"
    type: number
    sql: nullif(${acquisition_marketing_performance_product_daily.cost}, 0) / nullif(${opportunities_closed_won_marketing_total}, 0)  ;;
    description: "The average amount a Closed Won Opportunity costs."
    value_format_name: usd_0
  }

  measure: cost_per_prospects_demo {
    group_label: "Cost per Metric"
    label: "$ Cost per Prospect: Demo"
    type: number
    sql: nullif(${acquisition_marketing_performance_product_daily.cost}, 0) / nullif(${acquisition_marketing_performance_product_daily.prospects_demo_occurred}, 0)  ;;
    description: "The average amount a Prospect Demo costs."
    value_format_name: usd_0
  }

  measure: cost_per_prospects_sales_working {
    group_label: "Cost per Metric"
    label: "$ Cost per Prospect: Sales Working"
    type: number
    sql: nullif(${acquisition_marketing_performance_product_daily.cost}, 0) / nullif(${acquisition_marketing_performance_product_daily.prospects_sales_working}, 0)  ;;
    description: "The average amount a Sales Working Prospect costs."
    value_format_name: usd_0
  }

  measure: cost_per_prospects_sales_ready {
    group_label: "Cost per Metric"
    label: "$ Cost per Prospect: Sales Ready"
    type: number
    sql: nullif(${acquisition_marketing_performance_product_daily.cost}, 0) / nullif(${acquisition_marketing_performance_product_daily.prospects_sales_ready}, 0)  ;;
    description: "The average amount a Sales Ready Prospect costs."
    value_format_name: usd_0
  }

  measure: cost_per_sqo {
    group_label: "Cost per Metric"
    label: "$ Cost per SQO - Marketing Total"
    type: number
    sql: nullif(${acquisition_marketing_performance_product_daily.cost}, 0) / nullif(${opportunities_sales_qualified_marketing_total}, 0)  ;;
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
    group_label: "Cost per Metric"
    label: "$ Cost per Download"
    type: number
    sql: nullif(${acquisition_marketing_performance_product_daily.cost}, 0) / nullif(${acquisition_marketing_performance_product_daily.downloads}, 0)  ;;
    description: "The average amount charged per individual click on campaign."
    value_format_name: usd
  }

  measure: cost_per_video_view_75 {
    label: "Cost per 75% Video View"
    type:  number
    group_label: "Cost per Metric"
    sql: nullif(${acquisition_marketing_performance_product_daily.cost}, 0) / nullif(${acquisition_marketing_performance_product_daily.platform_video_views_75}, 0)  ;;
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

  measure: video_view_rate {
    type:  number
    group_label: "Ratios"
    value_format_name: percent_2
    sql: ${acquisition_marketing_performance_product_daily.platform_video_views} / nulllif(${acquisition_marketing_performance_product_daily.impressions},0) ;;
  }

  measure: 75_video_view_rate {
    label: "75% Video View Rate"
    type: number
    group_label: "Ratios"
    sql: ${acquisition_marketing_performance_product_daily.platform_video_views_75} / nullif(${acquisition_marketing_performance_product_daily.impressions},0) ;;
    value_format_name: percent_2
  }

  measure: email_click_rate {
    group_label: "Ratios"
    label: "% Email Click Rate"
    sql: nullif(${acquisition_marketing_performance_product_daily.emails_clicked}, 0) / nullif(${acquisition_marketing_performance_product_daily.emails_sent}, 0) ;;
    value_format_name: percent_1
    description: "% of marketing emails sent that are clicked on by recipients."
  }

  measure: email_unsubscribe_rate {
    group_label: "Ratios"
    label: "% Email Unsubscribe Rate"
    sql: nullif(${acquisition_marketing_performance_product_daily.emails_unsubscribed}, 0) / nullif(${acquisition_marketing_performance_product_daily.emails_sent}, 0) ;;
    value_format_name: percent_1
    description: "% of marketing emails sent that result in recipients unsubscribing."
  }

  measure: organic_keywords_impression_to_click_rate {
    group_label: "Ratios"
    label: "% Organic Keywords CTR"
    sql: nullif(${acquisition_marketing_performance_product_daily.organic_keyword_clicks}, 0) / nullif(${acquisition_marketing_performance_product_daily.organic_keyword_impressions}, 0) ;;
    value_format_name: percent_1
    description: "% organic keyword impressions to click conversion rate."
  }

}
