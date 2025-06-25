view: paid_marketing_performance_daily {
  sql_table_name:
   -- if dev -- dev_analytics.marketing.paid_marketing_performance_daily
   -- if prod -- analytics.marketing.paid_marketing_performance_daily
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PETTER_PREMBERG' ;;
## Created date:01/27/25;;
## Updated date:01/27/25;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    hidden: yes
    sql: ${TABLE}.unique_key ;;
    description: "Surrogate key of touched_date, funnel_stage, marketing_program, traffic_source, country, campaign_join_key, ad_name"
  }

  dimension_group: reporting {
    type: time
    timeframes: [date, week, month, quarter, day_of_week, day_of_month]
    sql: ${TABLE}.reporting_date ;;
    description: "The time the user was influenced by the campaign in question"
  }

  parameter: period_component {
    group_label: "Parameter"
    description: "Selection of granularity of date from day to quarter"
    type: string
    allowed_value: {label: "Date" value: "Date"}
    allowed_value: {label: "Week" value: "Week"}
    allowed_value: {label: "Month" value: "Month"}
    allowed_value: {label: "Quarter" value: "Quarter"}
    default_value: "Date"
  }

  parameter: utm_component {
    group_label: "Parameter"
    description: "Selection of granularity of utm parameters"
    type: string
    allowed_value: {label: "Marketing Program" value: "marketing_program"}
    allowed_value: {label: "Traffic Source" value: "traffic_source"}
    default_value: "Marketing Program"
  }

  parameter: geo_component {
    group_label: "Parameter"
    description: "Selection of geo breakdown"
    type: string
    allowed_value: {label: "Deel Region" value: "deel_region"}
    allowed_value: {label: "Sub Region" value: "sub_region"}
    allowed_value: {label: "Region Tier" value: "region_tier"}
    allowed_value: {label: "Country" value: "country"}
    default_value: "Deel Region"
  }


  dimension: d_reporting_date {
    group_label: "Dynamic Dimension"
    type: date
    description: "Dynamic Reporting Date. It will be updated with Period Component parameter."
    sql:
      case
        when {% parameter period_component %} = 'Date' then date_trunc(day, ${TABLE}.reporting_date)
        when {% parameter period_component %} = 'Week' then date_trunc(week, ${TABLE}.reporting_date)
        when {% parameter period_component %} = 'Month' then date_trunc(month, ${TABLE}.reporting_date)
        when {% parameter period_component %} = 'Quarter' then date_trunc(quarter, ${TABLE}.reporting_date)
      end ;;
  }

  dimension: dynamic_utm_component {
    group_label: "Dynamic Dimension"
    description: "Dynamic UTM grouping. It will be updated with UTM Component parameter (Marketing Program / Traffic Source)."
    sql:
      case
        when {% parameter utm_component %} = 'marketing_program' then ${marketing_program}
        when {% parameter utm_component %} = 'traffic_source' then ${traffic_source}
      end ;;
  }

  dimension: dynamic_geo_component {
    group_label: "Dynamic Dimension"
    description: "Dynamic Geo grouping. It will be updated with Geo Component parameter (Deel Region / Sub Region / Region Tier / Country)."
    sql:
      case
        when {% parameter geo_component %} = 'deel_region' then ${deel_region}
        when {% parameter geo_component %} = 'sub_region' then ${subregion}
        when {% parameter geo_component %} = 'region_tier' then ${region_tier_combo}
        when {% parameter geo_component %} = 'country' then ${country}
      end ;;
  }

  dimension: mtd_flag  {
    group_label: "Flags"
    label: "Flag: Is Month To Date"
    type: yesno
    sql: date_part('day', current_timestamp) >= date_part('day', ${TABLE}.reporting_date)  ;;
  }

  dimension: weekday_flag  {
    group_label: "Flags"
    label: "Flag: Is Weekday"
    type: yesno
    sql: ${reporting_day_of_week} not in ('Saturday','Sunday');;
  }

  dimension: funnel_stage {
    group_label: "Program | Source | Stage"
    type: string
    sql: ${TABLE}.funnel_stage ;;
    description: "Lifecycle stage the campaign is targeting, e.g. 'awareness', 'conversion'"
  }

  dimension: marketing_program {
    group_label: "Program | Source | Stage"
    type: string
    sql: ${TABLE}.marketing_program ;;
    description: "The program the marketing campaign belongs to, see https://docs.google.com/spreadsheets/d/1h0k6xhrMPNZnaJ1224e5o0F6zC1OnvtUlVo7Efidl3w/edit?gid=1488863523#gid=1488863523"
  }

  dimension: country {
    type: string
    hidden: yes
    sql: ${dim_country.country} ;;
  }

  dimension: region_tier {
    type: string
    hidden: yes
    sql: ${dim_country.region_tier} ;;
  }

  dimension: campaign_region_tier {
    type: string
    hidden: yes
    sql: ${tmp_marketing_campaigns.campaign_region_tier};;
  }

  dimension: region_tier_combo {
    type: string
    hidden: no
    sql: coalesce(${region_tier}, ${campaign_region_tier}) ;;
  }

  dimension: subregion {
    type: string
    hidden: yes
    sql: ${dim_country.subregion} ;;
  }

  dimension: deel_region {
    type: string
    hidden: yes
    sql: ${dim_country.deel_region} ;;
  }

  dimension: traffic_source {
    group_label: "Program | Source | Stage"
    type: string
    sql: ${TABLE}.traffic_source ;;
    description: "UTM source for the traffic based on ad URL"
  }

  dimension: country_code {
    type: string
    sql: ${TABLE}.country_code ;;
    description: "The ISO alpha-2 country code of the account"
  }

  dimension: campaign_join_key {
    hidden: yes
    type: string
    sql: ${TABLE}.campaign_join_key ;;
    description: "The field used to join different traffic sources to marketing_campaigns. This will match the entity sent as utm_campaign
    for each networks, either the name or ID of the campaign"
  }

  dimension: primary_product_code_combo {
      label: "Primary Product Code (Combo)"
      type: string
      description: "Primary Product Code taken from Ad Name (if possible), else from the campaign"
      sql: case when (${marketing_ads.ad_primary_product_code} != 'no_primary_product_attributed' and ${marketing_ads.ad_primary_product_code} is not null) then ${marketing_ads.ad_primary_product_code} else ${tmp_marketing_campaigns.primary_product_code} end;;
  }

  dimension: ad_name {
    hidden: yes
    type: string
    sql: ${TABLE}.ad_name ;;
    description: "The name of the ads used to identify and join. This corresponds to the entity sent as `utm_content` across networks.     "
  }

  measure: impressions {
    type: sum
    group_label: "Platform Metrics"
    label: "# Impressions"
    sql: ${TABLE}.impressions ;;
    description: "Number of impressions based on the ad network traffic is from"
    value_format_name: decimal_0
  }

  measure: clicks {
    type: sum
    group_label: "Platform Metrics"
    label: "# Clicks"
    sql: ${TABLE}.clicks ;;
    description: "Number of clicks based on the ad network traffic is from"
    value_format_name: decimal_0
  }

  measure: cost {
    type: sum
    group_label: "Cost Metrics [$]"
    label: "$ Cost"
    sql: ${TABLE}.cost ;;
    description: "The cost of paid advertising, based on the platform's API"
    value_format_name: usd_0
  }

  measure: acq_cost {
    type: sum
    group_label: "Cost Metrics [$]"
    label: "$ Cost: Acq"
    sql: ${TABLE}.cost ;;
    description: "The cost of paid advertising, based on the platform's API"
    value_format_name: usd_0
    filters: [funnel_stage: "conversion"]
  }

  measure: platform_engagements {
    type: sum
    group_label: "Platform Metrics"
    label: "# Engagements"
    sql: ${TABLE}.platform_engagements ;;
    description: "Number of engagements based on the ad network traffic is from"
    value_format_name: decimal_0
  }

  measure: platform_form_submissions {
    type: sum
    group_label: "Platform Metrics"
    label: "# Form Submissions"
    sql: ${TABLE}.platform_form_submissions ;;
    description: "Number of form submissions based on the ad network traffic is from"
    value_format_name: decimal_0
  }

  measure: platform_calculate_conversions {
    type: sum
    group_label: "Platform Metrics"
    label: "# Calculate Conversions"
    sql: ${TABLE}.platform_calculate_conversions ;;
    description: "Number of conversions based on the ad network traffic is from (note - separate from conversions tracked internally based on Salesforce / Hubspot data)"
    value_format_name: decimal_0
  }

  measure: platform_video_views {
    type: sum
    group_label: "Platform Metrics"
    label: "# Video Views"
    sql: ${TABLE}.platform_video_views ;;
    description: "Number of video views based on the ad network traffic is from"
    value_format_name: decimal_0
  }

  measure: platform_video_views_75 {
    type: sum
    group_label: "Platform Metrics"
    label: "# Video Views (75%)"
    sql: ${TABLE}.platform_video_views_75 ;;
    description: "Number of video views where the user watched at least 75% of the ad, based on the ad network traffic is from"
    value_format_name: decimal_0
  }

  measure: attendees {
    type: sum
    group_label: "Platform Metrics"
    label: "# Attendees"
    sql: ${TABLE}.attendees ;;
    description: "The number of event attendees."
    value_format_name: decimal_0
  }

  measure: touchpoints {
    type: sum
    group_label: "Conversion Metrics"
    label: "# Touchpoints"
    sql: ${TABLE}.touchpoints ;;
    description: "The number of touchpoints."
    value_format_name: decimal_0
  }

  measure: downloads {
    type: sum
    group_label: "Platform Metrics"
    label: "# Downloads"
    sql: ${TABLE}.downloads ;;
    description: "Number of downloads"
    value_format_name: decimal_1
  }

  measure: prospects {
    type: sum
    group_label: "Conversion Metrics"
    label: "# Prospects"
    sql: ${TABLE}.prospects ;;
    description: "Number of prospects created"
    value_format_name: decimal_1
  }

  measure: prospects_sales_ready {
    type: sum
    group_label: "Conversion Metrics"
    label: "# SRL"
    sql: ${TABLE}.prospects_sales_ready ;;
    description: "Number of prospects reaching a Sales Ready stage"
    value_format_name: decimal_1
  }

  measure: prospects_sales_working {
    type: sum
    group_label: "Conversion Metrics"
    label: "# SWL"
    sql: ${TABLE}.prospects_sales_working ;;
    description: "Number of prospects our Sales team starts working on"
    value_format_name: decimal_1
  }

  measure: prospects_demo_occurred {
    type: sum
    group_label: "Conversion Metrics"
    label: "# Demos"
    sql: ${TABLE}.prospects_demo_occurred ;;
    description: "Number of prospects having a demo with our sales team"
    value_format_name: decimal_1
  }

  measure: opportunities_new_logo_sales_qualified {
    type: sum
    group_label: "Conversion Metrics"
    label: "# SQO - New Logo"
    sql: ${TABLE}.opportunities_new_logo_sales_qualified ;;
    description: "# Sales Qualified Opportunities"
    value_format_name: decimal_1
  }

  measure: opportunities_new_logo_won {
    type: sum
    group_label: "Conversion Metrics"
    label: "# CW - New Logo"
    sql: ${TABLE}.opportunities_new_logo_won ;;
    description: "# Won Opportunities"
    value_format_name: decimal_1
  }

  measure: pipeline_mrr_new_logo {
    type: sum
    group_label: "Revenue Metrics [$]"
    label: "$ Pipeline MRR - New Logo"
    sql: ${TABLE}.pipeline_mrr_new_logo ;;
    description: "Total $ pipeline generated"
    value_format_name: usd_0
  }

  measure: estimated_arr_forecast_new_logo {
    type: sum
    group_label: "Revenue Metrics [$]"
    label: "$ Est. ARR - New Logo"
    sql: ${TABLE}.estimated_arr_forecast_new_logo ;;
    description: "Estimated Won ARR based on pipeline and probability to close"
    value_format_name: usd_0
  }

  measure: opportunities_cross_sell_sales_qualified {
    type: sum
    group_label: "Conversion Metrics"
    label: "# SQO - Cross-Sell"
    sql: ${TABLE}.opportunities_cross_sell_sales_qualified ;;
    description: "# Sales Qualified Opportunities"
    value_format_name: decimal_1
  }

  measure: opportunities_cross_sell_won {
    type: sum
    group_label: "Conversion Metrics"
    label: "# CW - Cross-Sell"
    sql: ${TABLE}.opportunities_cross_sell_won ;;
    description: "# Won Opportunities"
    value_format_name: decimal_1
  }

  measure: pipeline_mrr_cross_sell {
    type: sum
    group_label: "Revenue Metrics [$]"
    label: "$ Pipeline MRR - Cross-Sell"
    sql: ${TABLE}.pipeline_mrr_cross_sell ;;
    description: "Total $ pipeline generated"
    value_format_name: usd_0
  }

  measure: estimated_arr_forecast_cross_sell {
    type: sum
    group_label: "Revenue Metrics [$]"
    label: "$ Est. ARR - Cross-Sell"
    sql: ${TABLE}.estimated_arr_forecast_cross_sell ;;
    description: "Estimated Won ARR based on pipeline and probability to close"
    value_format_name: usd_0
  }

  measure: opportunities_expansion_sales_qualified {
    type: sum
    group_label: "Conversion Metrics"
    label: "# SQO - Expansion"
    sql: ${TABLE}.opportunities_expansion_sales_qualified ;;
    description: "# Sales Qualified Opportunities"
    value_format_name: decimal_1
  }

  measure: opportunities_expansion_won {
    type: sum
    group_label: "Conversion Metrics"
    label: "# CW - Expansion"
    sql: ${TABLE}.opportunities_expansion_won ;;
    description: "# Won Opportunities"
    value_format_name: decimal_1
  }

  measure: pipeline_mrr_expansion {
    type: sum
    group_label: "Revenue Metrics [$]"
    label: "$ Pipeline MRR - Expansion"
    sql: ${TABLE}.pipeline_mrr_expansion ;;
    description: "Total $ pipeline generated"
    value_format_name: usd_0
  }

  measure: estimated_arr_forecast_expansion {
    type: sum
    group_label: "Revenue Metrics [$]"
    label: "$ Est. ARR - Expansion"
    sql: ${TABLE}.estimated_arr_forecast_expansion ;;
    description: "Estimated Won ARR based on pipeline and probability to close"
    value_format_name: usd_0
  }

  measure: opportunities_returning_logo_sales_qualified {
    type: sum
    group_label: "Conversion Metrics"
    label: "# SQO - Returning Logo"
    sql: ${TABLE}.opportunities_returning_logo_sales_qualified ;;
    description: "# Sales Qualified Opportunities"
    value_format_name: decimal_1
  }

  measure: opportunities_returning_logo_won {
    type: sum
    group_label: "Conversion Metrics"
    label: "# CW - Returning Logo"
    sql: ${TABLE}.opportunities_returning_logo_won ;;
    description: "# Won Opportunities"
    value_format_name: decimal_1
  }

  measure: pipeline_mrr_returning_logo {
    type: sum
    group_label: "Revenue Metrics [$]"
    label: "$ Pipeline MRR - Returning Logo"
    sql: ${TABLE}.pipeline_mrr_returning_logo ;;
    description: "Total $ pipeline generated"
    value_format_name: usd_0
  }

  measure: estimated_arr_forecast_returning_logo {
    type: sum
    group_label: "Revenue Metrics [$]"
    label: "$ Est. ARR - Returning Logo"
    sql: ${TABLE}.estimated_arr_forecast_returning_logo ;;
    description: "Estimated Won ARR based on pipeline and probability to close"
    value_format_name: usd_0
  }

  measure: opportunities_no_products_sales_qualified {
    type: sum
    group_label: "Conversion Metrics"
    label: "# SQO - No Products"
    sql: ${TABLE}.opportunities_no_products_sales_qualified ;;
    description: "# Sales Qualified Opportunities"
    value_format_name: decimal_1
  }

  measure: opportunities_no_products_won {
    type: sum
    group_label: "Conversion Metrics"
    label: "# CW - No Products"
    sql: ${TABLE}.opportunities_no_products_won ;;
    description: "# Won Opportunities"
    value_format_name: decimal_1
  }

  measure: pipeline_mrr_no_products {
    type: sum
    group_label: "Revenue Metrics [$]"
    label: "$ Pipeline MRR - No Products"
    sql: ${TABLE}.pipeline_mrr_no_products ;;
    description: "Total $ pipeline generated"
    value_format_name: usd_0
  }

  measure: estimated_arr_forecast_no_products {
    type: sum
    group_label: "Revenue Metrics [$]"
    label: "$ Est. ARR - No Products"
    sql: ${TABLE}.estimated_arr_forecast_no_products ;;
    description: "Estimated Won ARR based on pipeline and probability to close"
    value_format_name: usd_0
  }

  measure: opportunities_sales_qualified {
    type: number
    group_label: "Conversion Metrics"
    label: "# SQO"
    sql: coalesce(${opportunities_new_logo_sales_qualified}, 0) + coalesce(${opportunities_cross_sell_sales_qualified}, 0) + coalesce(${opportunities_expansion_sales_qualified}, 0) + coalesce(${opportunities_returning_logo_sales_qualified}, 0)  + coalesce(${opportunities_no_products_sales_qualified}, 0);;
    description: "# Sales Qualified Opportunities"
    value_format_name: decimal_1
  }

  measure: opportunities_won {
    type: number
    group_label: "Conversion Metrics"
    label: "# CW"
    sql: coalesce(${opportunities_new_logo_won}, 0) + coalesce(${opportunities_cross_sell_won}, 0) + coalesce(${opportunities_expansion_won}, 0) + coalesce(${opportunities_returning_logo_won}, 0) + coalesce(${opportunities_no_products_won}, 0) ;;
    description: "# Won Opportunities"
    value_format_name: decimal_1
  }

  measure: pipeline_mrr {
    type: number
    group_label: "Revenue Metrics [$]"
    label: "$ Pipeline MRR"
    sql: coalesce(${pipeline_mrr_new_logo}, 0) + coalesce(${pipeline_mrr_cross_sell}, 0) + coalesce(${pipeline_mrr_expansion}, 0)+ coalesce(${pipeline_mrr_returning_logo}, 0)+ coalesce(${pipeline_mrr_no_products}, 0) ;;
    description: "Total $ pipeline generated"
    value_format_name: usd_0
  }

  measure: estimated_arr_forecast {
    type: number
    group_label: "Revenue Metrics [$]"
    label: "$ Est. ARR"
    sql: coalesce(${estimated_arr_forecast_new_logo}, 0) + coalesce(${estimated_arr_forecast_cross_sell}, 0) + coalesce(${estimated_arr_forecast_expansion}, 0) + coalesce(${estimated_arr_forecast_returning_logo}, 0) + coalesce(${estimated_arr_forecast_no_products}, 0) ;;
    description: "Estimated Won ARR based on pipeline and probability to close"
    value_format_name: usd_0
  }

  measure: cpc {
    type:  number
    group_label: "Cost per Metrics [$]"
    label: "$ CPC"
    sql: ${cost} / nullif(${clicks},0) ;;
    value_format_name: usd
  }

  measure: cpm {
    type:  number
    group_label: "Cost per Metrics [$]"
    label: "$ CPM"
    sql: ${cost} / nullif((${impressions}/1000),0) ;;
    value_format_name: usd
  }

  measure: cost_per_engagement {
    type:  number
    group_label: "Cost per Metrics [$]"
    label: "$ Cost p. Engagement"
    sql: ${cost} / nullif(${platform_engagements},0) ;;
    value_format_name: usd
  }

  measure: estimated_roi {
    type: number
    group_label: "Efficiency Metrics [%]"
    label: "% Est. ROI"
    sql: ${estimated_arr_forecast} / nullif(${cost}, 0) ;;
    description: "'$ Est. ARR Forecast / '$ Cost'"
    value_format_name: percent_0
  }

  measure: estimated_roi_acq {
    type: number
    group_label: "Efficiency Metrics [%]"
    label: "% Est. ROI: Acq"
    sql: ${estimated_arr_forecast} / nullif(${acq_cost}, 0) ;;
    description: "'$ Est. ARR Forecast / '$ Cost: Acq'"
    value_format_name: percent_0
  }

  measure: est_arr_per_sqo {
    type: number
    group_label: "Cost per Metrics [$]"
    label: "$ Est. ARR p. SQO"
    sql: ${estimated_arr_forecast} / nullif(${opportunities_sales_qualified}, 0) ;;
    description: "$ Cost per SQO ('$ Est. ARR' / '$ Cost')"
    value_format_name: usd_0
  }

  measure: cost_per_won {
    type: number
    group_label: "Cost per Metrics [$]"
    label: "$ Cost p. CW"
    sql: ${cost} / nullif(${opportunities_won}, 0) ;;
    description: "$ Cost per CW ('$ Cost' / '# CW')"
    value_format_name: usd_0
  }

  measure: cost_per_won_acq {
    type: number
    group_label: "Cost per Metrics [$]"
    label: "$ Cost p. CW: Acq"
    sql: ${acq_cost} / nullif(${opportunities_won}, 0) ;;
    value_format_name: usd_0
    description: "$ Cost per CW: Acq ('$ Cost: Acq' / '# CW')"
  }

  measure: cost_per_sqo {
    type: number
    group_label: "Cost per Metrics [$]"
    label: "$ Cost p. SQO"
    sql: ${cost} / nullif(${opportunities_sales_qualified}, 0) ;;
    description: "$ Cost per SQO ('$ Cost' / '# SQO')"
    value_format_name: usd_0
  }

  measure: cost_per_sqo_acq {
    type: number
    group_label: "Cost per Metrics [$]"
    label: "$ Cost p. SQO: Acq"
    sql: ${acq_cost} / nullif(${opportunities_sales_qualified}, 0) ;;
    description: "$ Cost per SQO ('$ Cost: Acq' / '# SQO')"
    value_format_name: usd_0
  }

  measure: cost_per_srl {
    type: number
    group_label: "Cost per Metrics [$]"
    label: "$ Cost p. SRL"
    sql: ${cost} / nullif(${prospects_sales_ready}, 0) ;;
    description: "$ Cost per SRL ('$ Cost' / '# SRL')"
    value_format_name: usd_0
  }

  measure: cost_per_srl_acq {
    type: number
    group_label: "Cost per Metrics [$]"
    label: "$ Cost p. SRL: Acq"
    sql: ${acq_cost} / nullif(${prospects_sales_ready}, 0) ;;
    description: "$ Cost per SRL: Acq ('$ Cost: Acq' / '# SRL')"
    value_format_name: usd_0
  }

  measure: cost_per_demo {
    type: number
    group_label: "Cost per Metrics [$]"
    label: "$ Cost p. Demo"
    sql: ${cost} / nullif(${prospects_demo_occurred}, 0) ;;
    description: "$ Cost per Demo ('$ Cost' / '# Demos')"
    value_format_name: usd_0
  }

  measure: cost_per_demo_acq {
    type: number
    group_label: "Cost per Metrics [$]"
    label: "$ Cost p. Demo: Acq"
    sql: ${acq_cost} / nullif(${prospects_demo_occurred}, 0) ;;
    description: "$ Cost per Demo: Acq ('$ Cost: Acq' / '# Demos')"
    value_format_name: usd_0
  }

  measure: cost_per_attendee {
    type: number
    group_label: "Cost per Metrics [$]"
    label: "$ Cost p. Attendee"
    sql: ${cost} / nullif(${attendees}, 0) ;;
    description: "$ Cost per Attendee ('$ Cost' / '# Attendee')"
    value_format_name: usd_0
  }

  measure: cost_per_download {
    type: number
    group_label: "Cost per Metrics [$]"
    label: "$ Cost p. Download"
    sql: ${cost} / nullif(${downloads}, 0) ;;
    description: "$ Cost per Download ('$ Cost' / '# Downloads')"
    value_format_name: usd
  }

  measure: CTR {
    type:  number
    group_label: "Platform Metrics"
    label: "% CTR"
    description: "'# Clicks' / '# Impressions'"
    sql: ${clicks} / nullif(${impressions},0) ;;
    value_format_name: percent_2
  }

  measure: engagement_rate {
    type:  number
    group_label: "Platform Metrics"
    description: "'# Platform Engagements' / '# Impressions'"
    sql: ${platform_engagements} / nullif(${impressions},0) ;;
    value_format_name: percent_2
  }

  measure: video_view_rate {
    type:  number
    group_label: "Platform Metrics"
    label: "% Video View Rate"
    description: "'# Platform Video Views' / '# Impressions'"
    sql: ${platform_video_views} / nullif(${impressions},0) ;;
    value_format_name: percent_2
  }

  measure: 75_video_view_rate {
    type:  number
    group_label: "Platform Metrics"
    label: "% Video View Rate (75%)"
    description: "'# Platform Video Views (75%)' / '# Impressions'"
    sql: ${platform_video_views_75} / nullif(${impressions},0) ;;
    value_format_name: percent_2
  }

  measure: cost_per_video_view_75 {
    type:  number
    group_label: "Cost per Metrics [$]"
    label: "$ Cost p. Video View (75%)"
    description: "'$ Cost' / '# Platform Video Views (75%)'"
    sql: ${cost} / nullif(${platform_video_views_75},0) ;;
    value_format_name: usd
  }

  measure: cost_per_calculate_conversion {
    type:  number
    group_label: "Cost per Metrics [$]"
    label: "$ Cost p. Calculate Conversion"
    description: "'$ Cost' / '# Platform Calculate COnversions' "
    sql: ${cost} / nullif(${platform_calculate_conversions},0) ;;
    value_format_name: usd
  }

  measure: sqo_to_won {
    group_label: "Ratios [%]"
    label: "% SQO to CW"
    description: "'# Won' / '# SQO'"
    type: number
    sql: 1.0 * ${opportunities_won} / nullif(${opportunities_sales_qualified}, 0) ;;
    value_format_name: percent_2
  }

  measure: demo_to_sqo {
    group_label: "Ratios [%]"
    label: "% Demo to SQO"
    description: "'# Demo' / '# SQO'"
    type: number
    sql: 1.0 * ${opportunities_sales_qualified} / nullif(${prospects_demo_occurred}, 0) ;;
    value_format_name: percent_2
  }

  measure: srl_to_sqo {
    group_label: "Ratios [%]"
    label: "% SRL to SQO"
    description: "'# SQO' / '# SRL'"
    type: number
    sql: 1.0 * ${opportunities_sales_qualified} / nullif(${prospects_sales_ready}, 0) ;;
    value_format_name: percent_2
  }

  measure: click_to_srl {
    group_label: "Ratios [%]"
    label: "% Click to SRL"
    type: number
    sql: 1.0 * ${prospects_sales_ready} / nullif(${clicks}, 0) ;;
    value_format_name: percent_2
  }

  measure: click_to_demo {
    group_label: "Ratios [%]"
    label: "% Click to Demo"
    type: number
    sql: 1.0 * ${prospects_demo_occurred} / nullif(${clicks}, 0) ;;
    value_format_name: percent_2
  }

  measure: download_to_srl {
    group_label: "Ratios [%]"
    label: "% Download to SRL"
    type: number
    sql: 1.0 * ${prospects_sales_ready} / nullif(${downloads}, 0) ;;
    value_format_name: percent_2
  }

  measure: download_to_sqo {
    group_label: "Ratios [%]"
    label: "% Download to SQO"
    type: number
    sql: 1.0 * ${opportunities_sales_qualified} / nullif(${downloads}, 0) ;;
    value_format_name: percent_2
  }

  measure: attendee_to_srl {
    group_label: "Ratios [%]"
    label: "% Attendee to SRL"
    type: number
    sql: 1.0 * ${prospects_sales_ready} / nullif(${attendees}, 0) ;;
    value_format_name: percent_2
  }

  measure: attendee_to_sqo {
    group_label: "Ratios [%]"
    label: "% Attendee to SQO"
    type: number
    sql: 1.0 * ${opportunities_sales_qualified} / nullif(${attendees}, 0) ;;
    value_format_name: percent_2
  }

#}

}
