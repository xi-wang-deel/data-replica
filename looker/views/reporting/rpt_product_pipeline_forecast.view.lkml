view: rpt_product_pipeline_forecast {
  sql_table_name:
   -- if dev -- dev_analytics.rpt_machine_learning.rpt_product_pipeline_forecast
   -- if prod -- analytics.rpt_machine_learning.rpt_product_pipeline_forecast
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
    type: string
    sql: ${TABLE}.account_id ;;
    description: "Identifier for an account in Salesforce"
  }

  dimension: organization_id {
    group_label: "Organizations"
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: entity_id {
    group_label: "Organizations"
    type: number
    sql: ${TABLE}.entity_id ;;
    description: "Entity number - this is sourced from the gainsight field: vitaly_entity_id_gc"
  }

  dimension: country_name {
    group_label: "Organizations"
    type: string
    sql: ${TABLE}.country_name ;;
    description: "Name of the country, to be used for reporting"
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
    type: string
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
    type: string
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
    type: string
    sql: ${TABLE}.coalesced_line_item_quantity ;;
    description: "Coalesce of line_item_quantity_first_pay_cycle and line_item_quantity in salesforce_opportunity_line_items"
  }

  dimension: median_net_price {
    group_label: "Salesforce Opportunity Dimensions"
    type: number
    sql: ${TABLE}.median_net_price ;;
    description: "Median net price at product name/country grain"
  }

  dimension: success_plan_name {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.success_plan_name ;;
    description: "Name of the success plan in Gainsight"
    link: {
      label: "View Success Plan in Gainsight"
      url: "{{ success_plan_url }}"
    }
  }

  dimension: success_plan_url {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.success_plan_url ;;
    description: "Link to Success Plan"
  }

  dimension: success_plan_type {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.success_plan_type ;;
    description: "Name of the picklist object"
  }

  dimension: success_plan_owner_id {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.success_plan_owner_id ;;
    description: "Salesforce user ID associated with the GS User"
  }

  dimension: success_plan_owner_name {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.success_plan_owner_name ;;
    description: "Gainsight user name of the success plan owner."
  }

  dimension: success_plan_status {
    group_label: "Success Plan Dimensions"
    type: string
    sql: ${TABLE}.success_plan_status ;;
    description: "Name of the picklist object"
  }

  dimension_group: planned_go_live {
    group_label: "Success Plan Dimensions"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.planned_go_live_date ;;
    description: "Planned go live date of success plan"
  }

  dimension_group: actual_go_live {
    group_label: "Success Plan Dimensions"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.actual_go_live_date ;;
    description: "Actual go live date of success plan"
  }

  dimension: employees_onboarded {
    group_label: "Success Plan Dimensions"
    type: number
    sql: ${TABLE}.employees_onboarded ;;
    description: "Sum of employees onboarded in Gainsight projects for an entity"
  }

  dimension: has_embedded_payroll_enabled {
    group_label: "Deel Admin Dimensions"
    type: yesno
    sql: ${TABLE}.has_embedded_payroll_enabled ;;
    description: ""
  }

  dimension: is_soft_gp_enabled {
    group_label: "Deel Admin Dimensions"
    type: yesno
    sql: ${TABLE}.is_soft_gp_enabled ;;
    description: ""
  }

  dimension: is_pay_group {
    group_label: "Deel Admin Dimensions"
    type: yesno
    sql: ${TABLE}.is_pay_group ;;
    description: ""
  }

  dimension: experience_type {
    group_label: "Deel Admin Dimensions"
    type: string
    sql: ${TABLE}.experience_type ;;
    description: "Identifies the type of experience (GP or EOR) these settings refer to"
  }

  dimension: num_active_contracts {
    group_label: "Deel Admin Dimensions"
    type: number
    sql: ${TABLE}.num_active_contracts ;;
    description: "Count of contracts that ara active in the last month for an entity"
  }

  dimension: num_active_contracts_parallel {
    group_label: "Deel Admin Dimensions"
    type: number
    sql: ${TABLE}.num_active_contracts_parallel ;;
    description: "Count of parallel contracts that are active in the last month for an entity"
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
    sql: ${TABLE}.num_days_estimated_to_onboarding ;;
    description: "Typical number of days to onboarding from stage"
  }

  dimension: num_days_estimated_in_stage {
    group_label: "Forecast Timings"
    type: number
    sql: ${TABLE}.num_days_estimated_in_stage ;;
    description: "Typical number of days on current stage"
  }

  dimension_group: coalesced_go_live {
    group_label: "Forecast Timings"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.coalesced_go_live_date ;;
    description: "Coalesce of actual_go_live_date and planned_go_live_date in cs_onboarding"
  }

  dimension: quantity_sales {
    group_label: "Forecast Quantities"
    type: string
    sql: ${TABLE}.quantity_sales ;;
    description: "Equal to coalesced_line_item_quantity if onboarding has yet to begin, 0 otherwise"
  }

  dimension: quantity_onboarding {
    group_label: "Forecast Quantities"
    type: number
    sql: ${TABLE}.quantity_onboarding ;;
    description: "Equal to employees_onboarded if none of the contracts are on Deel HR yet, 0 otherwise"
  }

  dimension: adjusted_quantity_sales {
    group_label: "Forecast Quantities"
    type: string
    sql: ${TABLE}.adjusted_quantity_sales ;;
    description: "quantity_sales * typical win rates for sales stage"
  }

  dimension: mrr_sales {
    group_label: "Forecast Quantities"
    type: string
    sql: ${TABLE}.mrr_sales ;;
    description: "quantity_sales * median_net_price"
  }

  dimension: mrr_onboarding {
    group_label: "Forecast Quantities"
    type: number
    sql: ${TABLE}.mrr_onboarding ;;
    description: "quantity_onboarding * median_net_price"
  }

  dimension: mrr_total {
    group_label: "Forecast Quantities"
    type: string
    sql: ${TABLE}.mrr_total ;;
    description: "mrr_sales + mrr_onboarding"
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

  measure: sum_employees_onboarded {
    group_label: "Success Plan Dimensions"
    type: sum
    sql: ${employees_onboarded} ;;
  }

  measure: sum_active_contracts {
    group_label: "Deel Admin Dimensions"
    type: sum
    sql: ${num_active_contracts} ;;
  }

  measure: sum_active_contracts_parallel {
    group_label: "Deel Admin Dimensions"
    type: sum
    sql: ${num_active_contracts_parallel} ;;
  }

  measure: sum_quantity_sales {
    group_label: "Forecast Quantities"
    type: sum
    sql: ${quantity_sales} ;;
  }

  measure: sum_adjusted_quantity_sales {
    group_label: "Forecast Quantities"
    type: sum
    sql: ${adjusted_quantity_sales} ;;
  }

  measure: sum_quantity_onboarding {
    group_label: "Forecast Quantities"
    type: sum
    sql: ${quantity_onboarding} ;;
  }

  measure: sum_mrr_sales {
    group_label: "Forecast Quantities"
    type: sum
    sql: ${mrr_sales} ;;
  }

  measure: sum_mrr_onboarding {
    group_label: "Forecast Quantities"
    type: sum
    sql: ${mrr_onboarding} ;;
  }

  measure: sum_mrr_total {
    group_label: "Forecast Quantities"
    type: sum
    sql: ${mrr_total} ;;
  }

#}

}
