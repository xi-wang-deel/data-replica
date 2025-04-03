include: "../base/lifecycle_marketing_performance_product_daily.view.lkml"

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

  dimension: default_value {
    hidden: yes
    type: string
    sql: {% if marketing_program._is_selected %}
      'no_marketing_program_attributed'
      {% elsif marketing_team._is_selected  %}
      'no_marketing_team_attributed'
      {% elsif funnel_stage._is_selected  %}
      'no_funnel_stage_attributed'
      {% elsif primary_product_code._is_selected  %}
      'no_primary_product_attributed'
      {% elsif region._is_selected  %}
      'no_region_attributed'
      {% elsif segment._is_selected  %}
      'no_segment_attributed'
      {% else %}
      'no_dimension_selected'
      {% endif %} ;;
    description: "This field stores the default values for each of our main dims, can be used for excluding default values as a dashboard filter"
  }

  dimension: exclude_unattributed {
    type: yesno
    sql: ${marketing_program} != ${default_value}
      and ${marketing_team} != ${default_value}
      and ${funnel_stage} != ${default_value}
      and ${primary_product_code} != ${default_value}
      and ${region} != ${default_value}
      and ${segment} != ${default_value};;
    description: "Set to Yes to exclude default values, e.g. 'no_region_attributed'"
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

  measure: opportunities_sales_qualified {
    type: number
    group_label: "Conversions"
    label: "# SQOs"
    sql: case when ${has_product} then ${lifecycle_marketing_performance_product_daily.opportunities_sales_qualified_non_additive}
      else ${lifecycle_marketing_performance_daily.opportunities_sales_qualified} end ;;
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

  measure: opportunities_closed_won {
    type: number
    group_label: "Conversions"
    label: "# Opportunities Closed Won"
    sql: case when ${has_product} then ${lifecycle_marketing_performance_product_daily.opportunities_closed_won_non_additive}
      else ${lifecycle_marketing_performance_daily.opportunities_closed_won} end ;;
    description: "The number of non-new logo opportunities qualified through both marketing direct and influenced and that have closed as won."
    value_format_name: decimal_1
  }

  measure: prospects_sales_ready_ {
    type: number
    group_label: "Conversions"
    label: "# SRL"
    sql: case when ${has_product} then ${lifecycle_marketing_performance_product_daily.prospects_sales_ready_non_additive}
      else ${lifecycle_marketing_performance_daily.prospects_sales_ready} end ;;
    description: "The number of existing business contacts that have been stamped as sales ready leads"
    value_format_name: decimal_1
  }

  measure: prospects_demo_occured {
    type: number
    group_label: "Conversions"
    label: "# Demos"
    sql: case when ${has_product} then ${lifecycle_marketing_performance_product_daily.prospects_demo_occured_non_additive}
      else ${lifecycle_marketing_performance_daily.prospects_demo_occured} end ;;
    description: "The number of existing business contacts for which a demo has occured."
    value_format_name: decimal_1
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

  measure: sqo_to_closed_won {
    group_label: "Pipeline Ratios"
    label: "% SQO to Closed Won"
    type: number
    sql: ${opportunities_closed_won} / nullif(${opportunities_sales_qualified}, 0)  ;;
    description: "% of non-new logo SQOs that where Won."
    value_format_name: percent_1
  }

  measure: sqo_to_closed_won_marketing_direct {
    group_label: "Pipeline Ratios"
    label: "% SQO to Closed Won - Marketing Direct"
    type: number
    sql: ${opportunities_closed_won_marketing_direct} / nullif(${opportunities_sales_qualified_marketing_direct}, 0)  ;;
    description: "% of non-new logo SQOs qualified through direct marketing that where Won."
    value_format_name: percent_1
  }

    #--- MRR / ARR ---#

  measure: est_arr_per_sqo_marketing_direct {
    group_label: "MRR / ARR"
    label: "$ Est. ARR per SQO [$]: Marketing Direct"
    type: number
    sql:  ${lifecycle_marketing_performance_product_daily.estimated_arr_forecast_marketing_direct} / nullif(${opportunities_sales_qualified_marketing_direct}, 0)  ;;
    description: "% Est. ARR per SQO: Marketing Direct"
    value_format_name: usd_0
  }

  measure: est_arr_per_sqo {
    group_label: "MRR / ARR"
    label: "$ Est. ARR per SQO [$]"
    type: number
    sql:  ${lifecycle_marketing_performance_product_daily.estimated_arr_forecast} / nullif(${opportunities_sales_qualified}, 0)  ;;
    description: "% Est. ARR per SQO"
    value_format_name: usd_0
  }

}
