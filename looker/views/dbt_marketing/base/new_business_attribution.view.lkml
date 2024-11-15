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
  }

  dimension: opportunity_id {
    type: string
    group_label: "IDs"
    sql: ${TABLE}.opportunity_id ;;
    description: "Opportunity ID from Salesforce"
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

  dimension: qualifying_source_category {
    type: string
    sql: ${TABLE}.qualifying_source_category ;;
    description: "Qualifying Source Category of the opportunity on Salesforce"
  }

  dimension: opportunity_owner_region {
    type: string
    sql: ${TABLE}.opportunity_owner_region ;;
    description: "Region of the Opportunity Owner on Salesforce"
  }

  dimension: opportunity_owner_sub_region {
    type: string
    sql: ${TABLE}.opportunity_owner_region ;;
    description: "Sub Region of the Opportunity Owner on Salesforce"
  }

  dimension: opportunity_owner_segment {
    type: string
    sql: ${TABLE}.opportunity_owner_segment ;;
    description: "Segment of the Opportunity Owner on Salesforce"
  }

  dimension: account_multiplier {
    type: number
    hidden: yes
    sql: ${TABLE}.account_multiplier ;;
    description: "% of accounts attributed to the touchpoint in question, according to an even touch attribution model (i.e. all an account's
    touchpoints will get the same share, so 1 / # touchpoints)"
  }

  dimension: opportunity_multiplier {
    type: number
    sql: ${TABLE}.opportunity_multiplier ;;
    description: "% of opportunities attributed to the touchpoint in question, according to an even touch attribution model (i.e. all an opps'
    touchpoints will get the same share, so 1 / # touchpoints)"
  }

  dimension: product_account_multiplier {
    hidden: yes
    type: number
    sql: ${TABLE}.product_account_multiplier ;;
    description: "1 / number of product line items for new business opportunities under the account in question, used to be able to sum
    non-additive Conversions in our account level attribution models"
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
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.touched_at ;;
    description: "The time the user was influenced by the campaign in question"
  }

  dimension_group: sales_qualified {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.sales_qualified_date ;;
    description: "Timestamp when the account's first New Business opportunity becomes sales qualified"
  }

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

##################
#----MEASURES----#
##################

  measure: accounts_marketing_qualified {
    hidden: yes
    type: sum
    group_label: "Conversions"
    sql: ${TABLE}.accounts_marketing_qualified * ${account_multiplier} * ${product_multiplier} ;;
    description: "The number of accounts with at least one marketing qualified contact"
    value_format_name: decimal_0
  }

  measure: opportunities_sales_qualified {
    type: sum
    group_label: "Conversions"
    label: "# SQO"
    sql: ${TABLE}.sales_qualified * ${opportunity_multiplier} * ${product_multiplier} ;;
    description: "The number of new logo opportunities stamped with sales qualified date."
    value_format_name: decimal_0
  }

  measure: opportunities_sales_qualified_marketing_direct {
    type: sum
    group_label: "Conversions"
    label: "# SQO - Marketing Direct"
    sql: ${TABLE}.sales_qualified * ${TABLE}.marketing_direct * ${opportunity_multiplier} * ${product_multiplier} ;;
    description: "The number of new logo opportunities qualified through direct marketing and stamped with sales qualified date."
    value_format_name: decimal_0
  }

  measure: opportunities_sales_qualified_marketing_influenced {
    type: sum
    group_label: "Conversions"
    label: "# SQO - Marketing Influenced"
    sql: ${TABLE}.sales_qualified * ${TABLE}.marketing_influenced * ${opportunity_multiplier} * ${product_multiplier} ;;
    description: "The number of new logo opportunities qualified through marketing influence and stamped with sales qualified date."
    value_format_name: decimal_0
  }

  measure: opportunities_closed_won {
    type: sum
    group_label: "Conversions"
    label: "# Opportunities Closed Won"
    sql: ${TABLE}.closed_won * ${opportunity_multiplier} * ${product_multiplier} ;;
    description: "The number of new logo opportunities that have closed as won."
    value_format_name: decimal_0
  }

  measure: opportunities_closed_won_marketing_direct {
    type: sum
    group_label: "Conversions"
    label: "# Opportunities Closed Won - Marketing Direct"
    sql: ${TABLE}.closed_won * ${TABLE}.marketing_direct * ${opportunity_multiplier} * ${product_multiplier} ;;
    description: "The number of new logo opportunities qualified through direct marketing and stamped with sales qualified date."
    value_format_name: decimal_0
  }

  measure:  opportunities_closed_won_marketing_influenced {
    type: sum
    group_label: "Conversions"
    label: "# Opportunities Closed Won - Marketing Influenced"
    sql: ${TABLE}.closed_won * ${TABLE}.marketing_influenced * ${opportunity_multiplier} * ${product_multiplier} ;;
    description: "The number of new logo opportunities qualified through marketing influence and stamped with sales qualified date."
    value_format_name: decimal_0
  }

  measure: accounts_demo_occurred {
    hidden: yes
    type: sum
    group_label: "Conversions"
    sql: ${TABLE}.accounts_demo_occurred * ${account_multiplier} * ${product_multiplier} ;;
    description: "The number of accounts with at least one demo occurred contact    "
    value_format_name: decimal_0
  }

  measure: accounts_sales_ready {
    hidden: yes
    type: sum
    group_label: "Conversions"
    sql: ${TABLE}.accounts_sales_ready * ${account_multiplier} * ${product_multiplier} ;;
    description: "The number of accounts with at least one sales ready contact    "
    value_format_name: decimal_0
  }

  measure: accounts_sales_working {
    hidden: yes
    type: sum
    group_label: "Conversions"
    sql: ${TABLE}.accounts_sales_working * ${account_multiplier} * ${product_multiplier} ;;
    description: "The number of accounts with at least one sales working contact  "
    value_format_name: decimal_0
  }

  measure: accounts_sales_qualified {
    hidden: yes
    type: sum
    group_label: "Conversions"
    sql: ${TABLE}.accounts_sales_qualified * ${account_multiplier} * ${product_multiplier} ;;
    description: "1 if the opportunity has become sales qualified, 0 if not"
    value_format_name: decimal_0
  }

  measure: accounts_closed_won {
    hidden: yes
    type: sum
    group_label: "Conversions"
    sql: ${TABLE}.accounts_closed_won * ${account_multiplier} * ${product_multiplier} ;;
    description: "1 if the opportunity was closed won, 0 if lost or still open"
    value_format_name: decimal_0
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
    description: "MRR [$] of new logo SQOs qualified through direct marketing."
    value_format_name: usd_0
  }

  measure: pipeline_mrr_marketing_influenced {
    type: sum
    group_label: "MRR / ARR"
    label: "$ MRR - Marketing Inluenced "
    sql: ${TABLE}.pipeline_mrr_generated * ${TABLE}.sales_qualified * ${TABLE}.marketing_influenced * ${opportunity_multiplier} ;;
    description: "MRR [$] of new logo SQOs qualified through marketing influence."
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
    description: "ARR [$] of new logo SQOs qualified through direct marketing."
    value_format_name: usd_0
  }

  measure: pipeline_arr_marketing_influenced {
    type: sum
    group_label: "MRR / ARR"
    label: "$ ARR - Marketing Inluenced"
    sql: ${TABLE}.pipeline_arr_generated * ${TABLE}.sales_qualified * ${TABLE}.marketing_influenced * ${opportunity_multiplier} ;;
    description: "ARR [$] of new logo SQOs qualified through marketing influence."
    value_format_name: usd_0
  }

  measure: estimated_arr_forecast {
    type: sum
    group_label: "MRR / ARR"
    label: "$ Estimated ARR Forecast"
    sql: ${TABLE}.estimated_arr_forecast * ${TABLE}.sales_qualified * ${opportunity_multiplier} ;;
    description: "Estimation of Attributed [$] Closed Won ARR forecast based on # SQO, last 30 day win rate + deal size"
    value_format_name: usd_0
  }

  measure: estimated_arr_forecast_marketing_direct {
    type: sum
    group_label: "MRR / ARR"
    label: "$ Estimated ARR Forecast - Marketing Direct"
    sql: ${TABLE}.estimated_arr_forecast * ${TABLE}.sales_qualified * ${TABLE}.marketing_direct * ${opportunity_multiplier} ;;
    description: "Estimated ARR [$] forecast of new logo SQOs qualified through direct marketing, based on the win rate from the last 30 days."
    value_format_name: usd_0
  }

  measure: estimated_arr_forecast_marketing_influenced {
    type: sum
    group_label: "MRR / ARR"
    label: "$ Estimated ARR Forecast - Marketing Inluenced"
    sql: ${TABLE}.estimated_arr_forecast * ${TABLE}.sales_qualified * ${TABLE}.marketing_influenced * ${opportunity_multiplier} ;;
    description: "Estimated ARR [$] forecast of new logo SQOs qualified through marketing influence, based on the win rate from the last 30 days."
    value_format_name: usd_0
  }

  measure: closed_won_arr {
    type: sum
    group_label: "MRR / ARR"
    label: "$ Closed Won ARR"
    sql: ${TABLE}.closed_won_arr * ${opportunity_multiplier} ;;
    description: "Attributed [$] Closed Won ARR"
    value_format_name: usd_0
  }

  measure: closed_won_arr_marketing_direct {
    type: sum
    group_label: "MRR / ARR"
    label: "$ Closed Won ARR - Marketing Direct"
    sql: ${TABLE}.closed_won_arr * ${TABLE}.marketing_direct * ${opportunity_multiplier} ;;
    description: "Attributed [$] Closed Won ARR of new logo SQOs qualified through direct marketing."
    value_format_name: usd_0
  }

  measure: closed_won_arr_marketing_influenced {
    type: sum
    group_label: "MRR / ARR"
    label: "$ Closed Won ARR - Marketing Inluenced"
    sql: ${TABLE}.closed_won_arr * ${TABLE}.marketing_influenced * ${opportunity_multiplier} ;;
    description: "Attributed [$] Closed Won ARR of new logo SQOs qualified through marketing influence."
    value_format_name: usd_0
  }
#}

}
