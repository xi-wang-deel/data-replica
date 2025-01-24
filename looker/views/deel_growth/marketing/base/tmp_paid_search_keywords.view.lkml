view: tmp_paid_search_keywords {
  sql_table_name:
    -- if dev -- dev_analytics.marketing.tmp_paid_search_keywords
    -- if prod -- analytics.marketing.tmp_paid_search_keywords
    ;;

  dimension_group: traffic {
    type: time
    group_label: "Date: Traffic"
    timeframes: [raw, date, day_of_week, week, month, quarter, year]
    convert_tz: no
    datatype: date
    sql: ${TABLE}."TRAFFIC_DATE" ;;
  }

  parameter: period_component {
    group_label: "Parameter"
    description: "Selection of granularity of date from day to quarter"
    type: string
    allowed_value: {label: "Date" value: "Date"}
    allowed_value: {label: "Week" value: "Week"}
    allowed_value: {label: "Month" value: "Month"}
    allowed_value: {label: "Quarter" value: "Quarter"}
    default_value: "Day"
  }

  dimension: d_traffic_date {
    group_label: "Dynamic Dimension"
    type: date
    description: "Dynamic traffic date. It will be updated with Period Component parameter."
    sql:
      case
        when {% parameter period_component %} = 'Date' then date_trunc(day, ${TABLE}."TRAFFIC_DATE")
        when {% parameter period_component %} = 'Week' then date_trunc(week, ${TABLE}."TRAFFIC_DATE")
        when {% parameter period_component %} = 'Month' then date_trunc(month, ${TABLE}."TRAFFIC_DATE")
        when {% parameter period_component %} = 'Quarter' then date_trunc(quarter, ${TABLE}."TRAFFIC_DATE")
      end ;;
  }

  dimension: marketing_program {
    group_label: "Keyword | UTM Params"
    type: string
    sql: ${TABLE}."MARKETING_PROGRAM" ;;
  }

  dimension: traffic_source {
    group_label: "Keyword | UTM Params"
    type: string
    sql: ${TABLE}."TRAFFIC_SOURCE" ;;
  }

  dimension: utm_campaign {
    group_label: "Keyword | UTM Params"
    type: string
    sql: ${TABLE}."UTM_CAMPAIGN" ;;
  }

  dimension: keyword {
    group_label: "Keyword | UTM Params"
    type: string
    sql: ${TABLE}."KEYWORD" ;;
  }

  dimension: funnel_stage {
    hidden: yes
    type: string
    sql: ${tmp_marketing_campaigns.funnel_stage} ;;
  }

  dimension: business_unit {
    group_label: "Keyword: Product Details"
    description: "The business unit associated with each primary product code / product category. This mapping occurs in the dwh."
    type: string
    sql: ${TABLE}."BUSINESS_UNIT" ;;
  }

  dimension: primary_product_code {
    group_label: "Keyword: Product Details"
    description: "The primary product code (product category), attached to each keyword through our mapping table in the dwh. New Keywords are 'unmapped'."
    type: string
    sql: ${TABLE}."PRIMARY_PRODUCT_CODE" ;;
  }

  dimension: product_category {
    group_label: "Keyword: Product Details"
    description: "Grouping of primary product codes, using paid marketing definitions."
    type: string
    sql: case when ${primary_product_code} = 'gp' then 'GP'
          when ${primary_product_code} in ('ic','shd') then 'IC / SHD'
            when ${primary_product_code} = 'eor' then 'EOR'
              when ${primary_product_code} = 'mob' then 'MOB'
                when ${primary_product_code} in ('peo','usp') then 'PEO / USP'
                  when ${primary_product_code} = 'dhr' then 'DHR'
                when ${primary_product_code} = 'eng' then 'ENG'
              when ${primary_product_code} = 'it' then 'IT'
            else 'General / Other'
          end;;
  }

  dimension: is_keyword_product_category_unmapped {
    type: yesno
    group_label: "Keyword: Product Details"
    label: "Flag: Keyword Product Category Unmapped"
    description: "This flag (Yes / No) allows us to identify all new keywords, which haven't been mapped to a product category yet."
    sql: coalesce(${primary_product_code} is null, False) ;;
  }

  ################
  #---MEASURES---#
  ################

  measure: impressions {
    group_label: "Platform Metrics"
    description: "Impressions per keyword"
    label: "# Impressions"
    type: sum
    sql: ${TABLE}."NUM_IMPRESSIONS" ;;
    drill_fields: []
  }

  measure: clicks {
    group_label: "Platform Metrics"
    description: "Clicks per keyword"
    label: "# Clicks"
    type: sum
    sql: ${TABLE}."NUM_CLICKS" ;;
    drill_fields: []
  }

  measure: cost {
    group_label: "Platform Metrics"
    description: "Total cost [$]"
    label: "$ Cost"
    type: sum
    sql: ${TABLE}."COST" ;;
    value_format_name: usd_0
  }

  measure: conversion_cost {
    group_label: "Platform Metrics"
    description: "Total cost [$]"
    label: "$ Cost: Conversion"
    type: sum
    sql: ${TABLE}."COST" ;;
    value_format_name: usd_0
    filters: [funnel_stage: "conversion"]
  }

  measure: ctr {
    group_label: "Ratios"
    description: "Clicks / Impressions"
    label: "% CTR"
    type: number
    sql: ${clicks} / nullif(${impressions},0);;
    value_format_name: percent_1
  }

  measure: cpc {
    group_label: "Cost per Metric"
    description: "$ Cost / Clicks"
    label: "$ CPC"
    type: number
    sql: ${cost} / nullif(${clicks},0);;
    value_format: "$#,##0.0"
  }

  measure: cpm {
    group_label: "Cost per Metric"
    description: "Cost [$] per thousand impressions"
    label: "$ CPM"
    type: number
    sql: (${cost} / nullif(${impressions},0)*1000);;
    value_format_name: usd_0
  }

  #measure: num_downloads {
  #  group_label: "Conversions"
  #  label: "# Downloads"
  #  description: "Sum of Downloads"
  #  type: sum
  #  sql: ${TABLE}."NUM_DOWNLOADS" ;;
  #  value_format_name: decimal_1
  #}

  measure: num_prospects {
    group_label: "Conversions"
    label: "# Prospects"
    description: "Count of Prospect created"
    type: sum
    sql: ${TABLE}."PROSPECTS" ;;
    value_format_name: decimal_1
  }

  measure: num_demos {
    group_label: "Conversions"
    label: "# Demo"
    description: "Count of Demos Occurred"
    type: sum
    sql: ${TABLE}."PROSPECTS_DEMO_OCCURRED" ;;
    value_format_name: decimal_1
  }

  #measure: num_marketing_qualified {
  #  group_label: "Conversions"
  #  label: "# MQL"
  #  description: "Count of Marketing Qualified Leads"
  #  type: sum
  #  sql: ${TABLE}."NUM_MARKETING_QUALIFIED" ;;
  #  value_format_name: decimal_1
  #}

  measure: num_sales_ready {
    group_label: "Conversions"
    label: "# SRL"
    description: "Count of Sales Ready Leads"
    type: sum
    sql: ${TABLE}."PROSPECTS_SALES_READY" ;;
    value_format_name: decimal_1
  }

  measure: num_sales_working {
    group_label: "Conversions"
    label: "# SWL"
    description: "Count of Sales Working Leads"
    type: sum
    sql: ${TABLE}."PROSPECTS_SALES_WORKING" ;;
    value_format_name: decimal_1
  }

  measure: num_sales_qualified_marketing_direct {
    group_label: "Conversions"
    label: "# SQO: Marketing Direct"
    description: "Count of Sales Qualified Opportunities (Marketing Direct)"
    hidden: no
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_SALES_QUALIFIED_MARKETING_DIRECT" ;;
    value_format_name: decimal_1
  }

  measure: num_sales_qualified_marketing_influenced {
    group_label: "Conversions"
    label: "# SQO: Marketing Influenced"
    description: "Count of Sales Qualified Opportunities (Marketing Influenced)"
    hidden: no
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_SALES_QUALIFIED_MARKETING_INFLUENCED" ;;
    value_format_name: decimal_1
  }

  measure: num_sales_qualified_marketing_total {
    group_label: "Conversions"
    label: "# SQO: Marketing Total"
    description: "Total Marketing Sales Qualified Opportunities (Marketing Influenced + Marketing Direct)"
    hidden: no
    type: number
    sql: ${num_sales_qualified_marketing_direct} + ${num_sales_qualified_marketing_influenced};;
    value_format_name: decimal_1
  }

  measure: num_opportunities_closed_won_marketing_direct {
    group_label: "Conversions"
    label: "# Closed Won: Marketing Direct"
    description: "Count of Closed Won Opportunities (Marketing Direct)"
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_CLOSED_WON_MARKETING_DIRECT" ;;
    value_format_name: decimal_1
  }

  measure: num_opportunities_closed_won_marketing_influenced {
    group_label: "Conversions"
    label: "# Closed Won: Marketing Influenced"
    description: "Count of Closed Won Opportunities (Marketing Influenced)"
    type: sum
    sql: ${TABLE}."OPPORTUNITIES_CLOSED_WON_MARKETING_INFLUENCED" ;;
    value_format_name: decimal_1
  }

  measure: num_opportunities_closed_won_marketing_total {
    group_label: "Conversions"
    label: "# Closed Won: Marketing Total"
    description: "Total Marketing Closed Won Opportunities (Marketing Influenced + Marketing Direct)"
    hidden: no
    type: number
    sql: ${num_opportunities_closed_won_marketing_direct} + ${num_opportunities_closed_won_marketing_influenced};;
    value_format_name: decimal_1
  }

  measure: estimated_arr_forecast_marketing_direct {
    group_label: "Conversions"
    label: "$ Est. ARR: Marketing Direct"
    description: "Total Estimated SQO ARR Forecast for SQOs (Marketing Direct)"
    type: sum
    sql: ${TABLE}."ESTIMATED_ARR_FORECAST_MARKETING_DIRECT" ;;
    value_format_name: usd_0
  }

  measure: estimated_arr_forecast_marketing_influenced {
    group_label: "Conversions"
    label: "$ Est. ARR: Marketing Influenced"
    description: "Total Estimated SQO ARR Forecast for SQOs (Marketing Influenced)"
    type: sum
    sql: ${TABLE}."ESTIMATED_ARR_FORECAST_MARKETING_INFLUENCED" ;;
    value_format_name: usd_0
  }

  measure: estimated_arr_forecast_total {
    group_label: "Conversions"
    label: "$ Est. ARR: Marketing Total"
    description: "Total Estimated SQO ARR Forecast for SQOs (Marketing Influenced + Marketing Direct)"
    hidden: no
    type: number
    sql: ${estimated_arr_forecast_marketing_direct} + ${estimated_arr_forecast_marketing_influenced};;
    value_format_name: usd_0
  }

  measure: cost_per_prospect {
    group_label: "Cost per Metric"
    label: "$ Cost per Prospect"
    type:  number
    sql: ${cost} / nullif(${num_prospects},0) ;;
    value_format_name: usd_0
  }

  measure: cost_per_srl {
    group_label: "Cost per Metric"
    label: "$ Cost per SRL"
    type:  number
    sql: ${cost} / nullif(${num_sales_ready},0) ;;
    value_format_name: usd_0
  }

  measure: cost_per_demo {
    group_label: "Cost per Metric"
    label: "$ Cost per Demo"
    type:  number
    sql: ${cost} / nullif(${num_demos},0) ;;
    value_format_name: usd_0
  }

  measure: cost_per_swl {
    group_label: "Cost per Metric"
    label: "$ Cost per SWL"
    type:  number
    sql: ${cost} / nullif(${num_sales_working},0) ;;
    value_format_name: usd_0
  }

  measure: cost_per_sqo {
    group_label: "Cost per Metric"
    label: "$ Cost per SQO"
    type:  number
    sql: ${cost} / nullif(${num_sales_qualified_marketing_total},0) ;;
    value_format_name: usd_0
  }

  measure: conversion_cost_per_sqo {
    group_label: "Cost per Metric"
    label: "$ Cost per SQO: Conversion"
    type:  number
    sql: ${conversion_cost} / nullif(${num_sales_qualified_marketing_total},0) ;;
    value_format_name: usd_0
  }

  measure: cost_per_closed_won {
    group_label: "Cost per Metric"
    label: "$ Cost per Closed Won"
    type:  number
    sql: ${cost} / nullif(${num_opportunities_closed_won_marketing_total},0) ;;
    value_format_name: usd_0
  }


## Efficiency Metrics
  measure: roi {
    group_label: "Efficiency"
    label: "% ROI"
    description: "Est. ARR Forecast [$] / Total Cost [$]"
    type:  number
    sql:  ${estimated_arr_forecast_total} / nullif(${cost},0);;
    value_format_name: percent_0
  }

  measure: roi_conversion {
    group_label: "Efficiency"
    label: "% ROI: Conversion"
    description: "Est. ARR Forecast [$] / Conversion Cost [$]"
    type:  number
    sql:  ${estimated_arr_forecast_total} / nullif(${conversion_cost},0);;
    value_format_name: percent_0
  }

## Revenue per Metric
  measure: est_arr_per_sqo {
    group_label: "Revenue Metrics"
    label: "$ Est. ARR per SQO"
    type:  number
    sql: ${estimated_arr_forecast_total} / NULLIF(${num_sales_qualified_marketing_total},0) ;;
    value_format_name: usd_0
  }


## Ratios

  measure: click_to_demo_occurred {
    label: "% Click to Demo"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_demos} / nullif(${clicks}, 0) ;;
    value_format_name: percent_2
  }

  measure: demo_occurred_to_sqo {
    label: "% Demo to SQO"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_sales_qualified_marketing_total} / nullif(${num_demos}, 0) ;;
    value_format_name: percent_1
  }

  measure: srl_to_sqo {
    label: "% SRL to SQO"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_sales_qualified_marketing_total} / nullif(${num_sales_ready}, 0) ;;
    value_format_name: percent_1
  }

  measure: demo_occurred_to_closed_won {
    label: "% Demo to Closed Won"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_opportunities_closed_won_marketing_total} / nullif(${num_demos}, 0) ;;
    value_format_name: percent_1
  }

  measure: sqo_to_closed_won {
    label: "% SQO to Closed Won"
    group_label: "Ratios"
    type: number
    sql: 1.0 * ${num_opportunities_closed_won_marketing_total} / nullif(${num_sales_qualified_marketing_total}, 0) ;;
    value_format_name: percent_1
  }

}
