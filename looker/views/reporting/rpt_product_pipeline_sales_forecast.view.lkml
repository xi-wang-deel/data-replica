view: rpt_product_pipeline_sales_forecast {
  sql_table_name:
   -- if dev -- dev_analytics.rpt_machine_learning.rpt_product_pipeline_sales_forecast
   -- if prod -- analytics.rpt_machine_learning.rpt_product_pipeline_sales_forecast
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'DANIEL_KO' ;;
## Created date:11/11/24;;
## Updated date:11/11/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: account_id {
    group_label: "Salesforce Accounts"
    type: number
    value_format_name: id
    sql: ${TABLE}.account_id ;;
    description: "Identifier for an account in Salesforce"
  }

  dimension: organization_id {
    group_label: "Organizations"
    type: number
    value_format_name: id
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: entity_id {
    group_label: "Organizations"
    type: number
    value_format_name: id
    sql: ${TABLE}.entity_id ;;
    description: "Entity number - this is sourced from the gainsight field: vitaly_entity_id_gc"
  }

  dimension: country_code {
    group_label: "Organizations"
    type: string
    sql: ${TABLE}.country_code ;;
    description: "2 letter country code"
  }

  dimension: segment {
    group_label: "Organizations"
    type: string
    sql: ${TABLE}.segment ;;
    description: "Segment the user is supporting, mapped to SMB / MM / ENT. In case of multiple segments specified 'no_business_unit_attributed' will be used"
  }

  dimension: opportunity_id {
    group_label: "Salesforce Opportunity Dimensions"
    type: number
    value_format_name: id
    sql: ${TABLE}.opportunity_id ;;
    description: "Identifier for an opportunity in Salesforce"
  }

  dimension: opportunity_name {
    group_label: "Salesforce Opportunity Dimensions"
    type: string
    sql: ${TABLE}.opportunity_name ;;
    description: "Name of the opportunity"
    link: {
      label: "View Opportunity in Salesforce"
      url: "https://deel.lightning.force.com/lightning/r/Opportunity/{{ opportunity_id }}/view"
    }
  }

  dimension: opportunity_owner_id {
    group_label: "Salesforce Opportunity Dimensions"
    type: number
    value_format_name: id
    sql: ${TABLE}.opportunity_owner_id ;;
    description: "The owner of the opportunity"
  }

  dimension: opportunity_owner_name {
    group_label: "Salesforce Opportunity Dimensions"
    type: string
    sql: ${TABLE}.opportunity_owner_name ;;
    description: "Name of the user"
  }

  dimension: product_name {
    group_label: "Salesforce Opportunity Dimensions"
    type: string
    sql: ${TABLE}.product_name ;;
    description: "Product name in salesforce"
  }

  dimension: product_code_list {
    group_label: "Salesforce Opportunity Dimensions"
    type: string
    sql: ${TABLE}.product_code_list ;;
    description: ""
  }

  dimension: line_item_region {
    group_label: "Salesforce Opportunity Dimensions"
    type: string
    sql: ${TABLE}.line_item_region ;;
    description: "Region the country is in, as defined by the RevOps team"
  }

  dimension: opportunity_type {
    group_label: "Salesforce Opportunity Dimensions"
    type: string
    sql: ${TABLE}.opportunity_type ;;
    description: "One of:
    - New Business
    - Existing Business
    - Expansion CSM
    - Partner Referral
    - Partnership Opportunity
    - Alliance Opportunity
    - Latam Partnership"
  }

  dimension: stage_name {
    group_label: "Salesforce Opportunity Dimensions"
    type: string
    sql: ${TABLE}.stage_name ;;
    description: "Status of opportunity on salesforce."
  }

  dimension: num_days_since_last_stage_change {
    group_label: "Salesforce Opportunity Dimensions"
    type: number
    value_format_name: decimal_0
    sql: ${TABLE}.num_days_since_last_stage_change ;;
    description: ""
  }

  dimension_group: line_item_created_at {
    group_label: "Salesforce Opportunity Dimensions"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.line_item_created_at ;;
    description: "The time when the line item was created"
  }

  dimension_group: opportunity_close_date {
    group_label: "Salesforce Opportunity Dimensions"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.opportunity_close_date ;;
    description: "The date of when the opportunity was closed (with any outcome)"
  }

  dimension_group: first_invoice_date {
    group_label: "Salesforce Opportunity Dimensions"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.first_invoice_date ;;
    description: "The date of the first invoice for each line item"
  }

  dimension_group: order_form_start_date {
    group_label: "Salesforce Opportunity Dimensions"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.order_form_start_date ;;
    description: "The first date for which the deal is active"
  }

  dimension: order_form_year {
    group_label: "Salesforce Opportunity Dimensions"
    type: string
    sql: ${TABLE}.order_form_year ;;
    description: "In Dealhub, different years of a deal are recorded as separate line items. This tells us the year that the line item is
    for (e.g. 'Year 1')"
  }

  dimension: coalesced_line_item_quantity {
    group_label: "Salesforce Opportunity Dimensions"
    type: number
    value_format_name: decimal_0
    sql: ${TABLE}.coalesced_line_item_quantity ;;
    description: "Coalesce of line_item_quantity_first_pay_cycle and line_item_quantity in salesforce_opportunity_line_items"
  }

  dimension: median_net_price {
    group_label: "Salesforce Opportunity Dimensions"
    type: number
    value_format_name: usd
    sql: ${TABLE}.median_net_price ;;
    description: "Median net price at product name/country grain"
  }

  dimension: pipeline_class {
    group_label: "Forecast Timings"
    type: string
    sql: ${TABLE}.pipeline_class ;;
    description: "Classification of how far along a contract is on the sales->onboarding pipeline"
  }

  dimension: is_stale_opportunity {
    group_label: "Forecast Timings"
    type: yesno
    sql: ${TABLE}.is_stale_opportunity ;;
    description: "True if opportunity has not progressed for twice the average stage duration"
  }

  dimension_group: naive_start {
    group_label: "Forecast Timings"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.naive_start_date ;;
    description: "Coalesce of order_form_start_date and opportunity_close_date in salesforce_opportunity_line_items"
  }

  dimension_group: estimated_start {
    group_label: "Forecast Timings"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.estimated_start_date ;;
    description: "Estimate of onboarding start date based on current opportunity stage"
  }

  dimension_group: later_naive_or_estimated_start {
    group_label: "Forecast Timings"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.later_naive_or_estimated_start_date ;;
    description: "Maximum of naive_start_date and estimated_start_date"
  }

  dimension: is_unrealistic_later_start_date {
    group_label: "Forecast Timings"
    type: yesno
    sql: ${TABLE}.is_unrealistic_later_start_date ;;
    description: "True if later_naive_or_estimated_start_date is unrealistic"
  }

  dimension_group: adjusted_estimated_start {
    group_label: "Forecast Timings"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.adjusted_estimated_start_date ;;
    description: "Final estimate of onboarding's start date"
  }

  dimension: num_days_estimated_to_onboarding {
    group_label: "Forecast Timings"
    type: number
    value_format_name: decimal_0
    sql: ${TABLE}.num_days_estimated_to_onboarding ;;
    description: "Typical number of days to onboarding from stage"
  }

  dimension: num_days_estimated_in_stage {
    group_label: "Forecast Timings"
    type: number
    value_format_name: decimal_0
    sql: ${TABLE}.num_days_estimated_in_stage ;;
    description: "Typical number of days on current stage"
  }

  dimension: adjusted_quantity {
    group_label: "Forecast Quantities"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.adjusted_quantity ;;
    description: "quantity_sales * typical win rates for sales stage"
  }

  dimension: adjusted_entity_quantity {
    group_label: "Forecast Quantities"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.adjusted_entity_quantity ;;
    description: "1 * typical win rates for sales stage if opportunity_type = 'New Business'"
  }

  dimension: mrr {
    group_label: "Forecast Quantities"
    type: number
    value_format_name: usd
    sql: ${TABLE}.mrr ;;
    description: "adjusted_quantity * median_net_price"
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: sum_coalesced_line_item_quantity {
    group_label: "Salesforce Opportunity Dimensions"
    type: sum
    sql: ${coalesced_line_item_quantity} ;;
  }

  measure: sum_adjusted_quantity {
    group_label: "Forecast Quantities"
    type: sum
    sql: ${adjusted_quantity} ;;
  }

  measure: sum_mrr {
    group_label: "Forecast Quantities"
    type: sum
    sql: ${mrr} ;;
  }

  measure: sum_adjusted_entity_quantity {
    group_label: "Forecast Quantities"
    type: sum
    sql: ${adjusted_entity_quantity} ;;
  }

#}

}
