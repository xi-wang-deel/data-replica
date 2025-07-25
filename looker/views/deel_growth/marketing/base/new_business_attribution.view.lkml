view: new_business_attribution {
  sql_table_name:
   -- if dev -- dev_analytics.marketing.new_business_attribution
   -- if prod -- analytics.marketing.new_business_attribution
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PETTER_PREMBERG' ;;
## Created date:08/07/24;;
## Updated date:08/07/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

  dimension: product_multiplier {
    hidden: yes
    type: number
    sql: {% if primary_product_code._is_selected or primary_product_code._is_filtered
            or business_unit._is_selected or business_unit._is_filtered %}
          1
        {% else %}
          ${TABLE}.product_opportunity_multiplier
        {% endif %} ;;
  }

  dimension: touchpoint_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.touchpoint_id ;;
    description: "Unique identifier for a touchpoint (the event of a prospect interacting with a marketing campaign)"
  }

  dimension: account_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.account_id ;;
    description: "Account ID from Salesforce"
    link: {
      label: "View Account in Salesforce"
      url: "https://deel.lightning.force.com/lightning/r/Account/{{ value }}/view"
    }
  }

  dimension: opportunity_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.opportunity_id ;;
    description: "Opportunity ID from Salesforce"
    link: {
      label: "View Opportunity in Salesforce"
      url: "https://deel.lightning.force.com/lightning/r/Opportunity/{{ value }}/view"
    }
  }

  dimension: salesforce_campaign_id {
    hidden: yes
    type: string
    group_label: "IDs"
    sql: ${TABLE}.salesforce_campaign_id ;;
    description: "Campaign ID from Salesforce"
  }

  dimension: is_marketing_direct {
    hidden: yes
    type: yesno
    group_label: "IDs"
    sql: ${TABLE}.is_marketing_direct ;;
  }

  dimension: is_marketing_influenced {
    hidden: yes
    type: yesno
    group_label: "IDs"
    sql: ${TABLE}.is_marketing_influenced ;;
  }

  dimension: marketing_influence_type {
    type: string
    sql: case when ${is_marketing_direct} and ${touchpoint_id} is not null then '1. Marketing Direct - Touched'
        when ${is_marketing_influenced} and ${touchpoint_id} is not null then '2. Marketing Influenced - Touched'
        when ${touchpoint_id} is not null then '3. Marketing Touched - Not Influenced'
        when ${is_marketing_direct} and ${touchpoint_id} is null then '4. Marketing Direct - Not Touched'
        when ${is_marketing_influenced} and ${touchpoint_id} is null then '5. Marketing Influenced - Not Touched'
        else '6. Not Touched' end ;;
    description: "Classification of marketing influence based on qualifying source, touchpoints. Just for demo purposes while building"
  }

  dimension: marketing_influence_type_2 {
    type: string
    sql: case when ${is_marketing_direct} then '1. Marketing Direct'
        when ${touchpoint_id} is not null then '2. Marketing Influenced'
        else '3. Not Touched' end ;;
    description: "Classification of marketing influence based on qualifying source, touchpoints. Just for demo purposes while building"
  }

  dimension: opportunity_type_gtm {
    type: string
    description: "Type of opportunity according to the 2025 sales plan:

      - new_logo: The account associated with the opportunity had never generated revenue at the time the opportunity was created.
      - returning_logo: The account has had revenue in the past, but not in the last 180 days prior to the opportunity being created.
      - cross_sell: The account has had revenue in the last 180 days, but not on the same primary product as on the line item in question.
      - expansion: The account had revenue on the same product in the last 180 days prior to the opportunity being created.
      "
    sql: ${TABLE}.opportunity_type_gtm ;;
  }

  dimension: utm_medium {
    type: string
    group_label: "Traffic Source"
    sql: ${TABLE}.utm_medium ;;
  }

  dimension: utm_source {
    type: string
    group_label: "Traffic Source"
    sql: ${TABLE}.utm_source ;;
  }

  dimension: utm_campaign {
    type: string
    group_label: "Traffic Source"
    sql: ${TABLE}.utm_campaign ;;
  }

  dimension: utm_content {
    type: string
    group_label: "Traffic Source"
    sql: ${TABLE}.utm_content ;;
  }

  dimension: utm_term {
    type: string
    group_label: "Traffic Source"
    sql: ${TABLE}.utm_term ;;
  }

  dimension: utm_place {
    type: string
    group_label: "Traffic Source"
    sql: ${TABLE}.utm_place ;;
  }

  dimension: salesforce_campaign_name {
    hidden: yes
    type: string
    group_label: "Traffic Source"
    sql: ${TABLE}.salesforce_campaign_name ;;
  }

  dimension: touchpoint_source {
    type: string
    sql: ${TABLE}.touchpoint_source ;;
  }

  dimension: marketing_program {
    type: string
    sql: ${TABLE}.marketing_program ;;
    description: "The program the marketing campaign belongs to e.g., 'paid_social', 'event' etc."
  }

  dimension: marketing_team {
    type: string
    sql: ${TABLE}.marketing_team ;;
    description: "The team owning the budget for the campaign, e.g., 'Paid'"
  }

  dimension: funnel_stage {
    type: string
    sql: ${TABLE}.funnel_stage ;;
    description: "Lifecycle stage the campaign is targeting, e.g., 'awareness', 'conversion'"
  }

  dimension: business_unit {
    type: string
    sql: ${TABLE}.business_unit ;;
    description: "Business Unit based on the opportunity's line items"
  }

  dimension: primary_product_code {
    type: string
    sql: ${TABLE}.primary_product_code ;;
    description: "Primary Product code based on the opportunity's line items"
  }

  dimension: country_code {
    hidden: yes
    type: string
    sql: ${TABLE}.country_code ;;
  }

  dimension: opportunity_owner_country_name {
    hidden: yes
    type: string
    sql: ${dim_country.country} ;;
  }

  dimension: opportunity_owner_region_tier {
    type: string
    hidden: yes
    sql: ${dim_country.region_tier} ;;
  }

  dimension: qualifying_source_category {
    type: string
    sql: ${TABLE}.qualifying_source_category ;;
    description: "Qualifying Source Category of the opportunity on Salesforce"
  }

  dimension: lost_reason {
    type: string
    group_label: "Opportunity Details"
    sql: ${TABLE}.lost_reason ;;
    description: "Lost reason of the opportunity on Salesforce"
  }

  dimension: lost_sub_reason {
    type: string
    group_label: "Opportunity Details"
    sql: ${TABLE}.lost_sub_reason ;;
    description: "Lost subreason of the opportunity on Salesforce"
  }

  dimension: loss_detail {
    type: string
    group_label: "Opportunity Details"
    sql: ${TABLE}.loss_detail ;;
    description: "Detail of loss of the opportunity on Salesforce"
  }

  dimension: estimated_arr_category {
    type: string
    sql: ${TABLE}.estimated_arr_category ;;
  }

  dimension: opportunity_owner_region {
    type: string
    sql: ${TABLE}.opportunity_owner_region ;;
    description: "Region of the Opportunity Owner on Salesforce"
  }

  dimension: opportunity_owner_sub_region {
    type: string
    sql: ${TABLE}.opportunity_owner_sub_region ;;
    description: "Sub Region of the Opportunity Owner on Salesforce"
  }

  dimension: opportunity_owner_segment {
    type: string
    sql: ${TABLE}.opportunity_owner_segment ;;
    description: "Segment of the Opportunity Owner on Salesforce"
  }

  dimension: opportunity_multiplier {
    hidden: yes
    type: number
    sql: ${TABLE}.opportunity_multiplier ;;
    description: "% of opportunities attributed to the touchpoint in question, according to an even touch attribution model (i.e. all an opps'
    touchpoints will get the same share, so 1 / # touchpoints)"
  }

  dimension: product_opportunity_multiplier {
    hidden: yes
    type: number
    sql: ${TABLE}.product_opportunity_multiplier ;;
    description: "1 / number of product line items for new business opportunities under the account in question, used to be able to sum
    non-additive Conversions in our account level attribution models"
  }

  dimension_group: touched {
    type: time
    timeframes: [raw, time, day_of_week, date, week, month, quarter, year]
    sql: ${TABLE}.touched_at ;;
    description: "The time the user was influenced by the campaign in question"
  }

  dimension_group: opportunity_created {
    type: time
    timeframes: [raw, time, day_of_week, date, week, month, quarter, year]
    sql: ${TABLE}.opportunity_created_at ;;
    description: "Timestamp when the opportunity was created"
  }

  dimension_group: sales_qualified {
    type: time
    timeframes: [raw, date, day_of_week, week, month, quarter, year]
    sql: ${TABLE}.sales_qualified_date ;;
    description: "Timestamp when the opportunity becomes sales qualified"
  }

  dimension_group: opportunity_won {
    type: time
    timeframes: [date, week, month, quarter, year]
    sql: ${TABLE}.opportunity_won_date ;;
    description: "Timestamp when the opportunity is won"
  }

#parameters{
  parameter: period_component {
    group_label: "Parameters"
    description: "Selection of granularity of date from day to quarter"
    type: string
    allowed_value: {label: "Date" value: "Date"}
    allowed_value: {label: "Week" value: "Week"}
    allowed_value: {label: "Month" value: "Month"}
    allowed_value: {label: "Quarter" value: "Quarter"}
    default_value: "Month"
  }

  parameter: geo_component {
    group_label: "Parameters"
    description: "Selection of geo breakdown"
    type: string
    allowed_value: {label: "Deel Region" value: "deel_region"}
    allowed_value: {label: "Sub Region" value: "sub_region"}
    allowed_value: {label: "Region Tier" value: "region_tier"}
    allowed_value: {label: "Country" value: "country"}
    default_value: "Deel Region"
  }

  parameter: utm_component {
    group_label: "Parameters"
    description: "Selection of granularity of utm parameters"
    type: string
    allowed_value: {label: "Marketing Program" value: "marketing_program"}
    allowed_value: {label: "Traffic Source" value: "traffic_source"}
    default_value: "Marketing Program"
  }


#date dimensions {
  dimension: mtd_flag_touched_date  {
    group_label: "Date Flags"
    label: "Flag: Is MTD (Touched Date)"
    type: yesno
    sql: date_part('day', current_timestamp) >= date_part('day', ${TABLE}.touched_at)  ;;
  }

  dimension: mtd_flag_sqo_date  {
    group_label: "Date Flags"
    label: "Flag: Is MTD (SQO Date)"
    type: yesno
    sql: date_part('day', current_timestamp) >= date_part('day', ${TABLE}.sales_qualified_date)  ;;
  }

  dimension: weekday_flag_touched_date  {
    group_label: "Date Flags"
    label: "Flag: Is Weekday (Touched Date)"
    type: yesno
    sql: ${touched_day_of_week} not in ('Saturday','Sunday');;
  }

#dynamic dimensions {
dimension: d_touched_date {
    type: date
    group_label: "Dynamic Dimension"
    description: "Dynamic touched date. It will be updated with Period Component parameter."
    sql:
      case
        when {% parameter period_component %} = 'Date' then  date_trunc(day, ${TABLE}.touched_at)
        when {% parameter period_component %} = 'Week' then  date_trunc(week, ${TABLE}.touched_at)
        when {% parameter period_component %} = 'Month' then date_trunc(month, ${TABLE}.touched_at)
        when {% parameter period_component %} = 'Quarter' then date_trunc(quarter, ${TABLE}.touched_at)
      end ;;
  }

  dimension: d_sales_qualified_date {
    type: date
    group_label: "Dynamic Dimension"
    description: "Dynamic touched date. It will be updated with Period Component parameter."
    sql:
      case
        when {% parameter period_component %} = 'Date' then  date_trunc(day, ${TABLE}.sales_qualified_date)
        when {% parameter period_component %} = 'Week' then  date_trunc(week, ${TABLE}.sales_qualified_date)
        when {% parameter period_component %} = 'Month' then date_trunc(month, ${TABLE}.sales_qualified_date)
        when {% parameter period_component %} = 'Quarter' then date_trunc(quarter, ${TABLE}.sales_qualified_date)
      end ;;
  }

  dimension: d_opportunity_won_date {
    type: date
    group_label: "Dynamic Dimension"
    description: "Dynamic touched date. It will be updated with Period Component parameter."
    sql:
      case
        when {% parameter period_component %} = 'Date' then  date_trunc(day, ${TABLE}.opportunity_won_date)
        when {% parameter period_component %} = 'Week' then  date_trunc(week, ${TABLE}.opportunity_won_date)
        when {% parameter period_component %} = 'Month' then date_trunc(month, ${TABLE}.opportunity_won_date)
        when {% parameter period_component %} = 'Quarter' then date_trunc(quarter, ${TABLE}.opportunity_won_date)
      end ;;
  }

  dimension: dynamic_geo_component {
    group_label: "Dynamic Dimension"
    description: "Dynamic Geo grouping. It will be updated with Geo Component parameter (Deel Region / Sub Region / Region Tier / Country)."
    sql:
      case
        when {% parameter geo_component %} = 'deel_region' then ${opportunity_owner_region}
        when {% parameter geo_component %} = 'sub_region' then ${opportunity_owner_sub_region}
        when {% parameter geo_component %} = 'region_tier' then ${opportunity_owner_region_tier}
        when {% parameter geo_component %} = 'country' then ${opportunity_owner_country_name}
      end ;;
  }

  dimension: dynamic_utm_component {
    group_label: "Dynamic Dimension"
    description: "Dynamic UTM grouping. It will be updated with UTM Component parameter (Marketing Program / Traffic Source)."
    sql:
      case
        when {% parameter utm_component %} = 'marketing_program' then ${marketing_program}
        when {% parameter utm_component %} = 'traffic_source' then ${utm_source}
      end ;;
  }

  measure: month_multiplier_sales_qualified_date {
    type: min
    sql: case when date_trunc('month', current_date) = date_trunc('month', ${sales_qualified_raw}) then 1 else (extract(day from current_date) - 1) / 30.5 end ;;
    description: "Helper to compare the performance of current month with others based on how many days in the current month has passed"
  }

  ##########
  #--SETS--#
  ##########

  set: drill_set {
    fields: [opportunity_id, opportunity_type_gtm, marketing_team, marketing_program, utm_medium, utm_source, tmp_marketing_campaigns.campaign_name, funnel_stage, business_unit, primary_product_code, qualifying_source_category, opportunity_owner_region, opportunity_owner_sub_region, opportunity_owner_segment, touched_date, sales_qualified_date, opportunities_sales_qualified, opportunities_sales_qualified_marketing_direct, opportunities_sales_qualified_marketing_influenced]
  }

##################
#----MEASURES----#
##################

  measure: opportunities_sales_qualified {
    type: sum
    group_label: "Conversions"
    label: "# SQO"
    sql: ${TABLE}.sales_qualified * ${opportunity_multiplier} * ${product_multiplier} ;;
    description: "The number of opportunities stamped with sales qualified date."
    value_format_name: decimal_1
    drill_fields: [drill_set*]
  }

  measure: opportunities_sales_qualified_marketing_direct {
    type: sum
    group_label: "Conversions"
    label: "# SQO - Marketing Direct"
    sql: ${TABLE}.sales_qualified * ${TABLE}.marketing_direct * ${opportunity_multiplier} * ${product_multiplier} ;;
    description: "The number of opportunities qualified through direct marketing and stamped with sales qualified date."
    value_format_name: decimal_1
    drill_fields: [drill_set*]
  }

  measure: opportunities_sales_qualified_marketing_influenced {
    type: sum
    group_label: "Conversions"
    label: "# SQO - Marketing Influenced"
    sql: ${TABLE}.sales_qualified * ${TABLE}.marketing_influenced * ${opportunity_multiplier} * ${product_multiplier} ;;
    description: "The number of opportunities qualified through marketing influence and stamped with sales qualified date."
    value_format_name: decimal_1
    drill_fields: [drill_set*]
  }

  measure: opportunities_sales_qualified_nonmarketing_horsemen {
    type: number
    group_label: "Conversions"
    label: "# SQO - Nonmarketing Horsemen"
    sql: ${opportunities_sales_qualified} - ${opportunities_sales_qualified_marketing_direct} - ${opportunities_sales_qualified_marketing_influenced} ;;
    description: "The number of opportunities qualified through nonmarketing horsemen and stamped with sales qualified date."
    value_format_name: decimal_1
    drill_fields: [drill_set*]
  }

  measure: opportunities_won {
    type: sum
    group_label: "Conversions"
    label: "# Opportunities Won"
    sql: ${TABLE}.won * ${opportunity_multiplier} * ${product_multiplier} ;;
    description: "The number of opportunities that have been won."
    value_format_name: decimal_1
    drill_fields: [drill_set*]
  }

  measure: opportunities_won_marketing_direct {
    type: sum
    group_label: "Conversions"
    label: "# Opportunities Won - Marketing Direct"
    sql: ${TABLE}.won * ${TABLE}.marketing_direct * ${opportunity_multiplier} * ${product_multiplier} ;;
    description: "The number of opportunities qualified through direct marketing and stamped with sales qualified date."
    value_format_name: decimal_1
    drill_fields: [drill_set*]
  }

  measure:  opportunities_won_marketing_influenced {
    type: sum
    group_label: "Conversions"
    label: "# Opportunities Won - Marketing Influenced"
    sql: ${TABLE}.won * ${TABLE}.marketing_influenced * ${opportunity_multiplier} * ${product_multiplier} ;;
    description: "The number of opportunities qualified through marketing influence and stamped with sales qualified date."
    value_format_name: decimal_1
    drill_fields: [drill_set*]
  }

  measure: pipeline_mrr_generated {
    type: sum
    group_label: "MRR / ARR"
    label: "$ MRR"
    sql: ${TABLE}.pipeline_mrr_generated * ${TABLE}.sales_qualified * ${opportunity_multiplier} ;;
    description: "Total attributed [$] pipeline (MRR forecast for all open + closed opportunities)"
    value_format_name: usd_0
  }

  measure: pipeline_mrr_marketing_direct {
    type: sum
    group_label: "MRR / ARR"
    label: "$ MRR - Marketing Direct"
    sql: ${TABLE}.pipeline_mrr_generated * ${TABLE}.sales_qualified * ${TABLE}.marketing_direct * ${opportunity_multiplier} ;;
    description: "MRR [$] of SQOs qualified through direct marketing."
    value_format_name: usd_0
  }

  measure: pipeline_mrr_marketing_influenced {
    type: sum
    group_label: "MRR / ARR"
    label: "$ MRR - Marketing Inluenced "
    sql: ${TABLE}.pipeline_mrr_generated * ${TABLE}.sales_qualified * ${TABLE}.marketing_influenced * ${opportunity_multiplier} ;;
    description: "MRR [$] of SQOs qualified through marketing influence."
    value_format_name: usd_0
  }

  measure: pipeline_mrr_nonmarketing_horsemen {
    type: number
    group_label: "MRR / ARR"
    label: "$ MRR - Nonmarketing Horsemen "
    sql: ${pipeline_mrr_generated} - ${pipeline_mrr_marketing_direct} - ${pipeline_mrr_marketing_influenced} ;;
    description: "MRR [$] of SQOs qualified through nonmarketing horsemen. eg Partner, SDR."
    value_format_name: usd_0
  }

  measure: pipeline_arr_generated {
    type: sum
    group_label: "MRR / ARR"
    label: "$ ARR"
    sql: ${TABLE}.pipeline_arr_generated * ${TABLE}.sales_qualified * ${opportunity_multiplier} ;;
    description: "Total attributed [$] pipeline (ARR forecast for all open + closed opportunities)"
    value_format_name: usd_0
  }

  measure: pipeline_arr_marketing_direct {
    type: sum
    group_label: "MRR / ARR"
    label: "$ ARR - Marketing Direct"
    sql: ${TABLE}.pipeline_arr_generated * ${TABLE}.sales_qualified * ${TABLE}.marketing_direct * ${opportunity_multiplier} ;;
    description: "ARR [$] of SQOs qualified through direct marketing."
    value_format_name: usd_0
  }

  measure: pipeline_arr_marketing_influenced {
    type: sum
    group_label: "MRR / ARR"
    label: "$ ARR - Marketing Inluenced"
    sql: ${TABLE}.pipeline_arr_generated * ${TABLE}.sales_qualified * ${TABLE}.marketing_influenced * ${opportunity_multiplier} ;;
    description: "ARR [$] of SQOs qualified through marketing influence."
    value_format_name: usd_0
  }

  measure: estimated_arr_forecast {
    type: sum
    group_label: "MRR / ARR"
    label: "$ Estimated ARR Forecast"
    sql: ${TABLE}.estimated_arr_forecast * ${TABLE}.sales_qualified * ${opportunity_multiplier} ;;
    description: "Estimation of Attributed [$] Won ARR forecast based on # SQO, last 30 day win rate + deal size"
    value_format_name: usd_0
  }

  measure: estimated_arr_forecast_marketing_direct {
    type: sum
    group_label: "MRR / ARR"
    label: "$ Estimated ARR Forecast - Marketing Direct"
    sql: ${TABLE}.estimated_arr_forecast * ${TABLE}.sales_qualified * ${TABLE}.marketing_direct * ${opportunity_multiplier} ;;
    description: "Estimated ARR [$] forecast of SQOs qualified through direct marketing, based on the win rate from the last 30 days."
    value_format_name: usd_0
  }

  measure: estimated_arr_forecast_marketing_influenced {
    type: sum
    group_label: "MRR / ARR"
    label: "$ Estimated ARR Forecast - Marketing Inluenced"
    sql: ${TABLE}.estimated_arr_forecast * ${TABLE}.sales_qualified * ${TABLE}.marketing_influenced * ${opportunity_multiplier} ;;
    description: "Estimated ARR [$] forecast of SQOs qualified through marketing influence, based on the win rate from the last 30 days."
    value_format_name: usd_0
  }

  measure: won_arr {
    type: sum
    group_label: "MRR / ARR"
    label: "$ Won ARR"
    sql: ${TABLE}.won_arr * ${opportunity_multiplier} ;;
    description: "Attributed [$] Won ARR"
    value_format_name: usd_0
  }

  measure: won_arr_marketing_direct {
    type: sum
    group_label: "MRR / ARR"
    label: "$ Won ARR - Marketing Direct"
    sql: ${TABLE}.won_arr * ${TABLE}.marketing_direct * ${opportunity_multiplier} ;;
    description: "Attributed [$] Won ARR of SQOs qualified through direct marketing."
    value_format_name: usd_0
  }

  measure: won_arr_marketing_influenced {
    type: sum
    group_label: "MRR / ARR"
    label: "$ Won ARR - Marketing Inluenced"
    sql: ${TABLE}.won_arr * ${TABLE}.marketing_influenced * ${opportunity_multiplier} ;;
    description: "Attributed [$] Won ARR of SQOs qualified through marketing influence."
    value_format_name: usd_0
  }

  measure: closed_won_arr_last_month {
    type: sum
    group_label: "Estimated ARR Inputs"
    label: "eARR Input - $ Won Last Month"
    sql: ${TABLE}.closed_won_arr_last_month ;;
    description: "Won ARR last 30 days - for estimated ARR calculation"
    value_format_name: usd_0
  }

  measure: closed_arr_last_month {
    type: sum
    group_label: "Estimated ARR Inputs"
    label: "eARR Input - $ Decided Last Month"
    sql: ${TABLE}.closed_arr_last_month ;;
    description: "Decided ARR last 30 days - for estimated ARR calculation"
    value_format_name: usd_0
  }


  measure: closed_won_arr_ratio_last_month {
    type: number
    group_label: "Estimated ARR Inputs"
    label: "eARR Input - $ Win Rate Last Month"
    sql: ${closed_won_arr_last_month} / nullif(${closed_arr_last_month}, 0) ;;
    description: "% Won ARR last 30 days - for estimated ARR calculation"
    value_format_name: percent_1
  }


#}

}
