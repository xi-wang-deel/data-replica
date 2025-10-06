view: rpt_product_pipeline_sales_forecast {
  sql_table_name:
   -- if dev -- dev_analytics.rpt_machine_learning.rpt_product_pipeline_sales_forecast
   -- if prod -- analytics.rpt_machine_learning.rpt_product_pipeline_sales_forecast
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ALESSANDRO_FOA' ;;
## Created date:11/11/24;;
## Updated date:09/09/25;;
## Description:'';;

#}

##################
#---PARAMETERS---#
##################

#{

  parameter: forecast_type_switch {
    label: "Switch1: hard coded vs dynamic"
    type: string
    allowed_value: { value: "Hardcoded" }
    allowed_value: { value: "Dynamic" }
  }

  parameter: gld_estimation_switch {
    label: "Switch2: naive gld vs conservative approach"
    type: string
    allowed_value: { value: "Naive" }
    allowed_value: { value: "Conservative" }
  }


  parameter: buffer_switch {
    label: "Switch3: buffer vs no buffer"
    type: string
    allowed_value: { value: "Buffer" }
    allowed_value: { value: "No Buffer" }
  }

  parameter: winrate_switch {
    label: "Sales Winrate Business Logic"
    type: string
    allowed_value: { value: "Hardcoded" }
    allowed_value: { value: "Dynamic" }
  }

  parameter: stale_opportunity_switch {
    label: "Stale opportunity Business Logic"
    type: string
    allowed_value: { value: "Hardcoded" }
    allowed_value: { value: "Dynamic" }
  }


#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: account_id {
    group_label: "Organizations"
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

  dimension: country_name {
    group_label: "Salesforce Opportunity Dimensions"
    type: string
    sql: ${TABLE}.country_name ;;
    description: "Name of the country, to be used for reporting"
  }

  dimension: country_code {
    group_label: "Salesforce Opportunity Dimensions"
    type: string
    sql: ${TABLE}.country_code ;;
    description: "2 letter country code"
  }

  dimension: payroll_region {
    group_label: "Salesforce Opportunity Dimensions"
    type: string
    sql: ${TABLE}.payroll_region ;;
    description: "Region the country is in, as defined by the Payroll Ops team"
  }

  dimension: payroll_subregion {
    group_label: "Salesforce Opportunity Dimensions"
    type: string
    sql: ${TABLE}.payroll_subregion ;;
    description: "Subregion the country is in, as defined by the Payroll Ops team"
  }

  dimension: payroll_region_tier {
    group_label: "Salesforce Opportunity Dimensions"
    type: string
    sql: ${TABLE}.payroll_region_tier ;;
    description: "Tier of the region, defined by Payroll Ops team"
  }

  dimension: segment {
    group_label: "Organizations"
    type: string
    sql: ${TABLE}.segment ;;
    description: "Segment of the company, mapped to to SMB / MM / ENT"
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

  dimension: line_item_id {
    group_label: "Salesforce Opportunity Dimensions"
    type: string
    sql: ${TABLE}.line_item_id ;;
    description: "Identifier for a line item (i.e. a product) under an opportunity in Salesforce"
  }

  dimension: product_code_list {
    group_label: "Salesforce Opportunity Dimensions"
    type: string
    sql: ${TABLE}.product_code_list ;;
    description: ""
  }

  dimension: product_name {
    group_label: "Salesforce Opportunity Dimensions"
    type: string
    sql: ${TABLE}.product_name ;;
    description: "Product name in salesforce"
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

  dimension: line_item_region {
    group_label: "Salesforce Opportunity Dimensions"
    type: string
    sql: ${TABLE}.line_item_region ;;
    description: "Region the country is in, as defined by the RevOps team"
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

  dimension_group: opportunity_close {
    group_label: "Salesforce Opportunity Dimensions"
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    sql: ${TABLE}.opportunity_close_date ;;
    description: "The date of when the opportunity was closed (with any outcome)"
  }

  dimension_group: first_invoice {
    group_label: "Salesforce Opportunity Dimensions"
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    sql: ${TABLE}.first_invoice_date ;;
    description: "The date of the first invoice for each line item"
  }

  dimension_group: order_form_start {
    group_label: "Salesforce Opportunity Dimensions"
    type: time
    timeframes: [raw, date, week, month, quarter, year]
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

  dimension: num_days_estimated_to_onboarding_hard_coded {
    group_label: "Forecast Timings"
    type: number
    value_format_name: decimal_0
    sql: ${TABLE}.num_days_estimated_to_onboarding_hard_coded ;;
    description: "Typical number of days to onboarding from stage hard coded"
  }

  dimension: num_days_estimated_implementation_hard_coded {
    group_label: "Forecast Timings"
    type: number
    value_format_name: decimal_0
    sql: ${TABLE}.num_days_estimated_implementation_hard_coded ;;
    description: "Typical number of days in implmenetation hard coded"
  }

  dimension: num_days_estimated_to_onboarding_dynamic {
    group_label: "Forecast Timings"
    type: number
    value_format_name: decimal_0
    sql: ${TABLE}.num_days_estimated_to_onboarding_dynamic ;;
    description: "Typical number of days to onboarding from stage dynamic"
  }

  dimension: num_days_estimated_implementation_dynamic {
    group_label: "Forecast Timings"
    type: number
    value_format_name: decimal_0
    sql: ${TABLE}.num_days_estimated_implementation_dynamic ;;
    description: "Typical number of days in implmenetation dynamic"
  }

  dimension: hardcoded_days_estimated_in_stage {
    group_label: "Forecast Timings"
    type: number
    sql: ${TABLE}.hardcoded_days_estimated_in_stage ;;
    description: "Typical number of days in stage hard coded"
  }

  dimension: hardcoded_is_stale_opportunity {
    group_label: "Forecast Timings"
    type: yesno
    sql: ${TABLE}.hardcoded_is_stale_opportunity ;;
    description: "True if opportunity has not progressed for twice the average stage duration hard coded"
  }

  dimension: dynamic_is_stale_opportunity {
    group_label: "Forecast Timings"
    type: yesno
    sql: ${TABLE}.dynamic_is_stale_opportunity ;;
    description: "True if opportunity has not progressed for twice the average stage duration dynamic"
  }

  dimension_group: naive_gld {
    group_label: "Forecast Timings"
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    sql: ${TABLE}.naive_gld ;;
    description: "Coalesce of order_form_start_date and opportunity_close_date in salesforce_opportunity_line_items"
  }

  dimension_group: estimated_gld_hard_coded {
    group_label: "Forecast Timings"
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    sql: ${TABLE}.estimated_gld_hard_coded ;;
    description: "Hard coded estimate of gld start date"
  }

  dimension_group: estimated_gld_dynamic {
    group_label: "Forecast Timings"
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    sql: ${TABLE}.estimated_gld_dynamic ;;
    description: "Dynamic estimate of gld start date"
  }

  dimension_group: later_naive_or_estimated_gld_hard_coded {
    group_label: "Forecast Timings"
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    sql: ${TABLE}.later_naive_or_estimated_gld_hard_coded ;;
    description: "Maximum between naive and estimated_gld_hard_coded"
  }

  dimension_group: later_naive_or_estimated_gld_dynamic {
    group_label: "Forecast Timings"
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    sql: ${TABLE}.later_naive_or_estimated_gld_dynamic ;;
    description: "Maximum between naive and estimated_gld_dynamic"
  }

  dimension_group: later_naive_or_estimated_gld_hard_coded_buffer {
    group_label: "Forecast Timings"
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    sql: ${TABLE}.later_naive_or_estimated_gld_hard_coded_buffer ;;
    description: "Maximum between naive and estimated_gld_hard_coded with buffer"
  }

  dimension_group: later_naive_or_estimated_gld_hard_coded_no_buffer {
    group_label: "Forecast Timings"
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    sql: ${TABLE}.later_naive_or_estimated_gld_hard_coded_no_buffer ;;
    description: "Maximum between naive and estimated_gld_hard_coded"
  }

  dimension_group: later_naive_or_estimated_gld_dynamic_buffer {
    group_label: "Forecast Timings"
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    sql: ${TABLE}.later_naive_or_estimated_gld_dynamic_buffer ;;
    description: "Maximum between naive and estimated_gld_dynamic with buffer"
  }

  dimension_group: later_naive_or_estimated_gld_dynamic_no_buffer {
    group_label: "Forecast Timings"
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    sql: ${TABLE}.later_naive_or_estimated_gld_dynamic_no_buffer ;;
    description: "Maximum between naive and estimated_gld_dynamic"
  }

  dimension_group: naive_gld_buffer {
    group_label: "Forecast Timings"
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    sql: ${TABLE}.naive_gld_buffer ;;
    description: "Naive gld with buffer"
  }

  dimension_group: naive_gld_no_buffer {
    group_label: "Forecast Timings"
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    sql: ${TABLE}.naive_gld_no_buffer ;;
    description: "Naive gld no buffer"
  }


  dimension: winrate {
    group_label: "Forecast Quantities"
    type: number
    sql: ${TABLE}.winrate ;;
    description: "Hardcoded winrates based on historical analysis. Only populated for gp and eor products"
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
    description: "1 * typical win rates for sales stage"
  }

  dimension: mrr {
    group_label: "Forecast Quantities"
    type: number
    value_format_name: usd
    sql: ${TABLE}.mrr ;;
    description: "adjusted_quantity * median_net_price"
  }

  dimension: dynamic_avg_days_to_next_stage {
    group_label: "Dynamic Forecast Timings"
    type: number
    sql: ${TABLE}.dynamic_avg_days_to_next_stage ;;
    description: "Average number of days spent in current Salesforce stage. Calculated at opportunity_type/opportunity_owner_region/product_code/stage_name grain"
  }

  dimension: dynamic_avg_days_to_onboarding {
    group_label: "Dynamic Forecast Timings"
    type: number
    sql: ${TABLE}.dynamic_avg_days_to_onboarding ;;
    description: "Average number of days taken from current Salesforce stage to onboarding. Calculated at opportunity_type/opportunity_owner_region/product_code/stage_name grain"
  }

  dimension: dynamic_avg_winrate_6_month {
    group_label: "Dynamic Forecast Timings"
    type: number
    sql: ${TABLE}.dynamic_avg_winrate_6_month ;;
    description: "Average winrate at current Salesforce stage. Calculated at opportunity_type/opportunity_owner_region/product_code/stage_name grain"
  }

  dimension: dynamic_adjusted_quantity {
    group_label: "Dynamic Forecast Quantities"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.dynamic_adjusted_quantity ;;
    description: ""
  }

  dimension: dynamic_adjusted_entity_quantity {
    group_label: "Dynamic Forecast Quantities"
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.dynamic_adjusted_entity_quantity ;;
    description: ""
  }

  dimension: dynamic_mrr {
    group_label: "Dynamic Forecast Quantities"
    type: number
    value_format_name: usd
    sql: ${TABLE}.dynamic_mrr ;;
    description: ""
  }

  dimension: expected_mrr {
    group_label: "Dynamic Forecast Quantities"
    type: number
    value_format_name: usd
    sql: ${TABLE}.expected_mrr ;;
    description: ""
  }

  dimension_group: parameterised_adjusted_estimated_start {
    group_label: "Parameterised Forecast"
    type: time
    timeframes: [raw, date, week, month, quarter, year]
    sql: case
        -- 1. Hardcoded - Conservative - Buffer
        when {% parameter forecast_type_switch %} = 'Hardcoded'
        and {% parameter gld_estimation_switch %} = 'Conservative'
        and {% parameter buffer_switch %} = 'Buffer'
        then ${later_naive_or_estimated_gld_hard_coded_buffer_raw}

        -- 2. Dynamic - Conservative - No Buffer
        when {% parameter forecast_type_switch %} = 'Hardcoded'
        and {% parameter gld_estimation_switch %} = 'Conservative'
        and {% parameter buffer_switch %} = 'No Buffer'
        then ${later_naive_or_estimated_gld_hard_coded_no_buffer_raw}

        -- 3. Dynamic - Conservative - Buffer
        when {% parameter forecast_type_switch %} = 'Dynamic'
        and {% parameter gld_estimation_switch %} = 'Conservative'
        and {% parameter buffer_switch %} = 'Buffer'
        then ${later_naive_or_estimated_gld_dynamic_buffer_raw}

        -- 4. Dynamic - Conservative - No Buffer
        when {% parameter forecast_type_switch %} = 'Dynamic'
        and {% parameter gld_estimation_switch %} = 'Conservative'
        and {% parameter buffer_switch %} = 'No Buffer'
        then ${later_naive_or_estimated_gld_dynamic_no_buffer_raw}

        -- 5. Naive - Buffer
        when {% parameter forecast_type_switch %} = 'Hardcoded'
        and {% parameter gld_estimation_switch %} = 'Naive'
        and {% parameter buffer_switch %} = 'Buffer'
        then ${naive_gld_buffer_raw}

        -- 6. Naive - No Buffer
        when {% parameter forecast_type_switch %} = 'Hardcoded'
        and {% parameter gld_estimation_switch %} = 'Naive'
        and {% parameter buffer_switch %} = 'No Buffer'
        then ${naive_gld_no_buffer_raw}

        -- 7. Naive - Buffer
        when {% parameter forecast_type_switch %} = 'Dynamic'
        and {% parameter gld_estimation_switch %} = 'Naive'
        and {% parameter buffer_switch %} = 'Buffer'
        then ${naive_gld_buffer_raw}

        -- 8. Naive - No Buffer
        when {% parameter forecast_type_switch %} = 'Dynamic'
        and {% parameter gld_estimation_switch %} = 'Naive'
        and {% parameter buffer_switch %} = 'No Buffer'
        then ${naive_gld_no_buffer_raw}
      end;;
    description: ""
  }

  dimension: is_stale_opportunity {
    group_label: "Parameterised Forecast"
    type: yesno
    sql: case
        when {% parameter stale_opportunity_switch %} = 'Hardcoded' then ${hardcoded_is_stale_opportunity}
        when {% parameter stale_opportunity_switch %} = 'Dynamic' then ${dynamic_is_stale_opportunity}
      end ;;
    description: ""
  }

  dimension: parameterised_adjusted_quantity {
    group_label: "Parameterised Forecast"
    type: number
    value_format_name: decimal_2
    sql: case
        when {% parameter winrate_switch %} = 'Hardcoded' then ${adjusted_quantity}
        when {% parameter winrate_switch %} = 'Dynamic' then ${dynamic_adjusted_quantity}
      end ;;
    description: ""
  }

  dimension: parameterised_mrr {
    group_label: "Parameterised Forecast"
    type: number
    value_format_name: usd
    sql: case
        when {% parameter winrate_switch %} = 'Hardcoded' then ${mrr}
        when {% parameter winrate_switch %} = 'Dynamic' then ${dynamic_mrr}
      end ;;
    description: ""
  }

  dimension: parameterised_adjusted_entity_quantity {
    group_label: "Parameterised Forecast"
    type: number
    value_format_name: decimal_2
    sql: case
          when {% parameter winrate_switch %} = 'Hardcoded' then ${adjusted_entity_quantity}
          when {% parameter winrate_switch %} = 'Dynamic' then ${dynamic_adjusted_entity_quantity}
        end ;;
    description: ""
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

  measure: sum_dynamic_adjusted_quantity {
    group_label: "Forecast Quantities"
    type: sum
    sql: ${dynamic_adjusted_quantity} ;;
  }

  measure: sum_dynamic_mrr {
    group_label: "Forecast Quantities"
    type: sum
    sql: ${dynamic_mrr} ;;
  }

  measure: sum_dynamic_adjusted_entity_quantity {
    group_label: "Forecast Quantities"
    type: sum
    sql: ${dynamic_adjusted_entity_quantity} ;;
  }

  measure: sum_parameterised_adjusted_quantity {
    group_label: "Forecast Quantities"
    type: sum
    sql: ${parameterised_adjusted_quantity} ;;
  }

  measure: sum_parameterised_mrr {
    group_label: "Forecast Quantities"
    type: sum
    sql: ${parameterised_mrr} ;;
  }

  measure: sum_parameterised_adjusted_entity_quantity {
    group_label: "Forecast Quantities"
    type: sum
    sql: ${parameterised_adjusted_entity_quantity} ;;
  }

  measure: sum_expected_mrr {
    group_label: "Forecast Quantities"
    type: sum
    sql: ${expected_mrr} ;;
  }

#}

}
