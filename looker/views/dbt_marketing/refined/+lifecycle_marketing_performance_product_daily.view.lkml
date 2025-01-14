include: "/looker/views/dbt_marketing/base/lifecycle_marketing_performance_product_daily.view.lkml"

view: +lifecycle_marketing_performance_product_daily {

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
    sql: case when ${has_product} then ${lifecycle_marketing_performance_product_daily.opportunities_sales_qualified_marketing_direct_non_additive}
      else ${lifecycle_marketing_performance_daily.opportunities_sales_qualified_marketing_direct} end ;;
    description: "The number of non-new logo opportunities qualified through direct marketing and stamped with sales qualified date."
    value_format_name: decimal_1
  }

  measure: opportunities_sales_qualified_marketing_influenced {
    type: number
    group_label: "Conversions"
    label: "# SQO - Marketing Influenced"
    sql: case when ${has_product} then ${lifecycle_marketing_performance_product_daily.opportunities_sales_qualified_marketing_influenced_non_additive}
      else ${lifecycle_marketing_performance_daily.opportunities_sales_qualified_marketing_influenced} end ;;
    description: "The number of non-new logo opportunities qualified through marketing influence and stamped with sales qualified date."
    value_format_name: decimal_1
  }

  measure: opportunities_sales_qualified_marketing_total {
    type: number
    group_label: "Conversions"
    label: "# SQOs - Marketing Total"
    sql: coalesce(${opportunities_sales_qualified_marketing_direct}, 0) + coalesce(${opportunities_sales_qualified_marketing_influenced}, 0) ;;
    description: "The number of non-new logo opportunities qualified through both marketing direct and influenced that stamped with sales qualified date."
    value_format_name: decimal_1
  }

  measure: opportunities_closed_won_marketing_direct {
    type: number
    group_label: "Conversions"
    label: "# Opportunities Closed Won - Marketing Direct"
    sql: case when ${has_product} then ${lifecycle_marketing_performance_product_daily.opportunities_closed_won_marketing_direct_non_additive}
      else ${lifecycle_marketing_performance_daily.opportunities_closed_won_marketing_direct} end ;;
    description: "The number of non-new logo opportunities qualified through direct marketing, that have closed as won."
    value_format_name: decimal_1
  }

  measure: opportunities_closed_won_marketing_influenced {
    type: number
    group_label: "Conversions"
    label: "# Opportunities Closed Won - Marketing Influenced"
    sql: case when ${has_product} then ${lifecycle_marketing_performance_product_daily.opportunities_closed_won_marketing_influenced_non_additive}
      else ${lifecycle_marketing_performance_daily.opportunities_closed_won_marketing_influenced} end ;;
    description: "The number of non-new logo opportunities qualified through marketing influence, that have closed as won."
    value_format_name: decimal_1
  }

  measure: opportunities_closed_won_marketing_total {
    type: number
    group_label: "Conversions"
    label: "# Opportunities Closed Won - Marketing Total"
    sql: coalesce(${opportunities_closed_won_marketing_direct}, 0) + coalesce(${opportunities_closed_won_marketing_influenced}, 0) ;;
    description: "The number of non-new logo opportunities qualified through both marketing direct and influenced and that have closed as won."
    value_format_name: decimal_1
  }

  measure: pipeline_mrr_marketing_total {
    type: number
    group_label: "MRR / ARR"
    label: "$ MRR - Marketing Total"
    sql: coalesce(${lifecycle_marketing_performance_product_daily.pipeline_mrr_marketing_influenced}, 0) + coalesce(${lifecycle_marketing_performance_product_daily.pipeline_mrr_marketing_direct}, 0) ;;
    description: "MRR [$] of both marketing direct and marketing influenced non-new logo SQOs."
    value_format_name: usd_0
  }

  measure: estimated_arr_forecast_marketing_total {
    type: number
    group_label: "MRR / ARR"
    label: "$ Est. ARR - Marketing Total"
    sql: coalesce(${lifecycle_marketing_performance_product_daily.estimated_arr_forecast_marketing_influenced}, 0) + coalesce(${lifecycle_marketing_performance_product_daily.estimated_arr_forecast_marketing_direct}, 0) ;;
    description: "Estimated ARR [$] forecast of both marketing direct and marketing influenced non-new logo SQOs, based on the win rate from the last 30 days."
    value_format_name: usd_0
  }

  #--- Ratios ---#

  measure: email_click_rate {
    group_label: "Ratios"
    label: "% Email Click Rate"
    sql: nullif(${lifecycle_marketing_performance_product_daily.emails_clicked}, 0) / nullif(${lifecycle_marketing_performance_product_daily.emails_sent}, 0) ;;
    value_format_name: percent_1
    description: "% of marketing emails sent that are clicked on by recipients."
  }

  measure: email_unsubscribe_rate {
    group_label: "Ratios"
    label: "% Email Unsubscribe Rate"
    sql: nullif(${lifecycle_marketing_performance_product_daily.emails_unsubscribed}, 0) / nullif(${lifecycle_marketing_performance_product_daily.emails_sent}, 0) ;;
    value_format_name: percent_1
    description: "% of marketing emails sent that result in recipients unsubscribing."
  }

  measure: banner_click_rate {
    group_label: "Ratios"
    label: "% Banner Click Rate"
    sql: nullif(${lifecycle_marketing_performance_product_daily.banners_clicked}, 0) / nullif(${lifecycle_marketing_performance_product_daily.banners_sent}, 0) ;;
    value_format_name: percent_1
    description: "% of marketing banners sent that are clicked on by recipients."
  }

  measure: banner_unsubscribe_rate {
    group_label: "Ratios"
    label: "% Banner Unsubscribe Rate"
    sql: nullif(${lifecycle_marketing_performance_product_daily.banners_unsubscribed}, 0) / nullif(${lifecycle_marketing_performance_product_daily.banners_sent}, 0) ;;
    value_format_name: percent_1
    description: "% of marketing banners sent that result in recipients unsubscribing."
  }

}
