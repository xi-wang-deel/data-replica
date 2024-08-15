view: rpt_order_form_line_items {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_order_forms.rpt_order_form_line_items
   -- if prod -- analytics.dbt_order_forms.rpt_order_form_line_items
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Thomas Chan ;;
## Created date: 2024-08-13;;
## Updated date: 2024-08-14;;
## Description: Order form line items, which includes Salesforce line items and synthetic Admin-only order form line items.;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: source {
    type: string
    sql: ${TABLE}.source ;;
    description: "Data is from Salesforce or Admin. Synced order forms uses Salesforce line item data."
  }

  dimension: sync_status {
    type: string
    sql: ${TABLE}.sync_status ;;
    description: "Data can be from a Synced order form, or might only exist from either source."
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: ""
  }

  dimension: organization_name {
    type: string
    sql: ${TABLE}.organization_name ;;
    description: ""
  }

  dimension: account_owner_id {
    type: string
    sql: ${TABLE}.account_owner_id ;;
    description: ""
  }

  dimension: account_owner_name {
    type: string
    sql: ${TABLE}.account_owner_name ;;
    description: ""
  }

  dimension: account_owner_region {
    type: string
    sql: ${TABLE}.account_owner_region ;;
    description: ""
  }

  dimension: account_owner_sub_region {
    type: string
    sql: ${TABLE}.account_owner_sub_region ;;
    description: ""
  }

  dimension: account_owner_segment {
    type: string
    sql: ${TABLE}.account_owner_segment ;;
    description: ""
  }

  dimension: prepaid_contract_id {
    type: string
    sql: ${TABLE}.prepaid_contract_id ;;
    description: ""
  }

  dimension: list_prepaid_contract_ids {
    type: string
    sql: ${TABLE}.list_prepaid_contract_ids ;;
    description: ""
  }

  dimension: client_billing_entity_id {
    type: number
    sql: ${TABLE}.client_billing_entity_id ;;
    description: "Legal Entity ID listed on the Prepaid Contract."
  }

  dimension: opportunity_id {
    type: string
    sql: ${TABLE}.opportunity_id ;;
    description: ""
  }

  dimension: line_item_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.line_item_id ;;
    description: "Salesforce line item id, or a concatenated key for admin-only order forms."
  }

  dimension: product_code {
    type: string
    sql: ${TABLE}.product_code ;;
    description: "Salesforce product code."
  }

  dimension: product_name {
    type: string
    sql: ${TABLE}.product_name ;;
    description: "Salesforce product name."
  }

  dimension: product_start_date {
    type: date
    sql: ${TABLE}.product_start_date ;;
    description: ""
  }

  dimension: product_end_date {
    type: date
    sql: ${TABLE}.product_end_date ;;
    description: ""
  }

  dimension: product_year {
    type: number
    sql: ${TABLE}.product_year ;;
    description: ""
  }

  dimension: order_form_duration_years {
    hidden: yes
    type: number
    sql: ${TABLE}.order_form_duration_years ;;
    description: ""
  }

  dimension: product_duration_months {
    type: string
    sql: ${TABLE}.product_duration_months ;;
    description: ""
  }

  dimension: calculated_product_duration_months {
    type: number
    sql: ${TABLE}.calculated_product_duration_months ;;
    description: ""
  }

  dimension: first_invoice_date {
    type: date
    sql: ${TABLE}.first_invoice_date ;;
    description: ""
  }

  dimension: list_price {
    hidden: yes
    type: number
    sql: ${TABLE}.list_price ;;
    description: ""
  }

  dimension: net_price {
    type: number
    sql: ${TABLE}.net_price ;;
    description: "Net price per unit."
  }

  dimension: primary_product_code {
    type: string
    sql: ${TABLE}.primary_product_code ;;
    description: "Internal use primary product code."
  }

  dimension: has_multiple_prepaid_contract_ids {
    type: yesno
    sql: ${TABLE}.has_multiple_prepaid_contract_ids ;;
    description: ""
  }

  dimension: expected_quantity {
    hidden: yes
    type: string
    sql: ${TABLE}.expected_quantity ;;
    description: "Listed quantity in the opportunity line item. For recurring line items, this is the monthly quantity. Not available for admin-only order forms."
  }

  dimension: expected_revenue_start_month {
    type: date
    sql: ${TABLE}.expected_revenue_start_month ;;
    description: ""
  }

  dimension: expected_revenue_end_month {
    type: date
    sql: ${TABLE}.expected_revenue_end_month ;;
    description: ""
  }

  dimension: is_expected_revenue_now {
    type: yesno
    sql: ${TABLE}.is_expected_revenue_now ;;
    description: "Yes/no for whether we expect revenue from this line item this month."
  }

  dimension: is_recurring {
    type: yesno
    sql: ${TABLE}.is_recurring ;;
    description: "Yes/No for whether this product is a recurring."
  }

  dimension: expected_monthly_recurring_revenue {
    hidden: yes
    type: string
    sql: ${TABLE}.expected_monthly_recurring_revenue ;;
    description: ""
  }

  dimension: expected_recurring_revenue {
    hidden: yes
    type: number
    sql: ${TABLE}.expected_recurring_revenue ;;
    description: "Total expected recurring revenue between the expected revenue start month and end month."
  }

  dimension: expected_one_time_revenue {
    hidden: yes
    type: number
    sql: ${TABLE}.expected_one_time_revenue ;;
    description: ""
  }

  dimension: expected_revenue {
    hidden: yes
    type: number
    sql: ${TABLE}.expected_revenue ;;
    description: "Total expected revenue (recurring and one-time) from the full duration of this line item."
  }

  dimension: quantity_type {
    type: string
    sql: ${TABLE}.quantity_type ;;
    description: "'primary_recurring' for the main products that drive the seat-based pricing. 'secondary_recurring' for add-on products. 'one-time' for one-time products."
  }

  dimension: expected_primary_recurring_quantity {
    hidden: yes
    type: string
    sql: ${TABLE}.expected_primary_recurring_quantity ;;
    description: "Expected quantity, only for the main products that drive seat pricing. See 'Quantity Type' field. Not available for admin-only order forms."
  }

  # dimension: year_1_expected_monthly_recurring_revenue {
  #   type: string
  #   sql: ${TABLE}.year_1_expected_monthly_recurring_revenue ;;
  #   description: ""
  # }

  # dimension: year_1_expected_recurring_revenue {
  #   type: number
  #   sql: ${TABLE}.year_1_expected_recurring_revenue ;;
  #   description: ""
  # }

  # dimension: year_1_expected_one_time_revenue {
  #   type: number
  #   sql: ${TABLE}.year_1_expected_one_time_revenue ;;
  #   description: ""
  # }

  # dimension: year_1_expected_revenue {
  #   type: number
  #   sql: ${TABLE}.year_1_expected_revenue ;;
  #   description: ""
  # }

  # dimension: year_1_expected_primary_recurring_quantity {
  #   type: string
  #   sql: ${TABLE}.year_1_expected_primary_recurring_quantity ;;
  #   description: ""
  # }

  # dimension: year_final_expected_monthly_recurring_revenue {
  #   type: string
  #   sql: ${TABLE}.year_final_expected_monthly_recurring_revenue ;;
  #   description: ""
  # }

  # dimension: year_final_expected_recurring_revenue {
  #   type: number
  #   sql: ${TABLE}.year_final_expected_recurring_revenue ;;
  #   description: ""
  # }

  # dimension: year_final_expected_one_time_revenue {
  #   type: number
  #   sql: ${TABLE}.year_final_expected_one_time_revenue ;;
  #   description: ""
  # }

  # dimension: year_final_expected_revenue {
  #   type: number
  #   sql: ${TABLE}.year_final_expected_revenue ;;
  #   description: ""
  # }

  # dimension: year_final_expected_primary_recurring_quantity {
  #   type: string
  #   sql: ${TABLE}.year_final_expected_primary_recurring_quantity ;;
  #   description: ""
  # }

#}

##################
#--- MEASURES ---#
##################

#{
  measure: sum_expected_quantity {
    type: sum
    sql: ${expected_quantity} ;;
    value_format_name: decimal_0
    group_label: "Line Item Metrics"
    description: "Listed quantity in the opportunity line item. For recurring line items, this is the monthly quantity. Not available for admin-only order forms."
  }

  measure: sum_expected_monthly_recurring_revenue {
    type: sum
    sql: ${expected_monthly_recurring_revenue} ;;
    value_format_name: usd_0
    group_label: "Line Item Metrics"
    description: "Expected recurring revenue for each month."
  }

  measure: sum_expected_recurring_revenue {
    type: sum
    sql: ${expected_recurring_revenue} ;;
    value_format_name: usd_0
    group_label: "Line Item Metrics"
    description: "Total expected recurring revenue between the expected revenue start month and end month."
  }

  measure: sum_expected_one_time_revenue {
    type: sum
    sql: ${expected_one_time_revenue} ;;
    value_format_name: usd_0
    group_label: "Line Item Metrics"
  }

  measure: sum_expected_revenue {
    type: sum
    sql: ${expected_revenue} ;;
    value_format_name: usd_0
    group_label: "Line Item Metrics"
    description: "Total expected revenue (recurring and one-time) from the full duration of this line item."
  }

  measure: sum_expected_primary_recurring_quantity {
    type: sum
    sql: ${expected_primary_recurring_quantity} ;;
    value_format_name: decimal_0
    group_label: "Line Item Metrics"
    description: "Expected quantity, only for the main products that drive seat pricing. See 'Quantity Type' field. Not available for admin-only order forms."
  }
#}

}
