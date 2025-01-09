view: rpt_order_form_line_items {
  sql_table_name:
   -- if dev -- dev_analytics.rpt_order_forms.rpt_order_form_line_items
   -- if prod -- analytics.rpt_order_forms.rpt_order_form_line_items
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
    link: {
      label: "See it in Admin"
      url: "https://admin.deel.network/organizations/{{ value }}/overview"
    }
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

  dimension_group: signed {
    type: time
    timeframes: [
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.signed_at ;;
    description: "Salesforce Order Form signed date. For admin-only order forms, this is the OF start date."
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

  dimension: committed_quantity {
    hidden: yes
    type: string
    sql: ${TABLE}.committed_quantity ;;
    description: "Listed quantity in the opportunity line item. For recurring line items, this is the monthly quantity. Not available for admin-only order forms."
  }

  dimension: committed_revenue_start_month {
    type: date
    sql: ${TABLE}.committed_revenue_start_month ;;
    description: ""
  }

  dimension: committed_revenue_end_month {
    type: date
    sql: ${TABLE}.committed_revenue_end_month ;;
    description: ""
  }

  dimension: is_committed_revenue_now {
    type: yesno
    sql: ${TABLE}.is_committed_revenue_now ;;
    description: "Yes/no for whether we expect revenue from this line item this month."
  }

  dimension: is_recurring {
    type: yesno
    sql: ${TABLE}.is_recurring ;;
    description: "Yes/No for whether this product is a recurring."
  }

  dimension: committed_monthly_recurring_revenue {
    hidden: yes
    type: number
    sql: ${TABLE}.committed_monthly_recurring_revenue ;;
    description: ""
  }

  dimension: committed_annual_recurring_revenue {
    hidden: yes
    type: number
    sql: ${TABLE}.committed_annual_recurring_revenue ;;
    description: ""
  }

  dimension: committed_recurring_revenue {
    hidden: yes
    type: number
    sql: ${TABLE}.committed_recurring_revenue ;;
    description: "Total committed recurring revenue between the committed revenue start month and end month."
  }

  dimension: committed_one_time_revenue {
    hidden: yes
    type: number
    sql: ${TABLE}.committed_one_time_revenue ;;
    description: ""
  }

  dimension: committed_revenue {
    hidden: yes
    type: number
    sql: ${TABLE}.committed_revenue ;;
    description: "Total committed revenue (recurring and one-time) from the full duration of this line item."
  }

  dimension: quantity_type {
    type: string
    sql: ${TABLE}.quantity_type ;;
    description: "'primary_recurring' for the main products that drive the seat-based pricing. 'secondary_recurring' for add-on products. 'one-time' for one-time products."
  }

  dimension: committed_primary_recurring_quantity {
    hidden: yes
    type: number
    sql: ${TABLE}.committed_primary_recurring_quantity ;;
    description: "Committed quantity, only for the main products that drive seat pricing. See 'Quantity Type' field. Not available for admin-only order forms."
  }

  dimension: year_1_committed_quantity {
    hidden: yes
    type: number
    sql: ${TABLE}.year_1_committed_quantity ;;
    description: ""
  }

  dimension: year_1_committed_monthly_recurring_revenue {
    hidden: yes
    type: number
    sql: ${TABLE}.year_1_committed_monthly_recurring_revenue ;;
    description: ""
  }

  dimension: year_1_committed_annual_recurring_revenue {
    hidden: yes
    type: number
    sql: ${TABLE}.year_1_committed_annual_recurring_revenue ;;
    description: ""
  }

  dimension: year_1_committed_recurring_revenue {
    hidden: yes
    type: number
    sql: ${TABLE}.year_1_committed_recurring_revenue ;;
    description: ""
  }

  dimension: year_1_committed_one_time_revenue {
    hidden: yes
    type: number
    sql: ${TABLE}.year_1_committed_one_time_revenue ;;
    description: ""
  }

  dimension: year_1_committed_revenue {
    hidden: yes
    type: number
    sql: ${TABLE}.year_1_committed_revenue ;;
    description: ""
  }

  dimension: year_1_committed_primary_recurring_quantity {
    hidden: yes
    type: number
    sql: ${TABLE}.year_1_committed_primary_recurring_quantity ;;
    description: ""
  }

#}

##################
#--- MEASURES ---#
##################

#{

  measure: sum_committed_quantity {
    type: sum
    sql: ${committed_quantity} ;;
    value_format_name: decimal_0
    group_label: "Line Item Metrics"
    description: "Listed quantity in the opportunity line item. For recurring line items, this is the monthly quantity. Not available for admin-only order forms."
  }

  measure: sum_committed_monthly_recurring_revenue {
    type: sum
    sql: ${committed_monthly_recurring_revenue} ;;
    value_format_name: usd_0
    group_label: "Line Item Metrics"
    description: "Committed recurring revenue for each month."
  }

  measure: sum_committed_annual_recurring_revenue {
    type: sum
    sql: ${committed_annual_recurring_revenue} ;;
    value_format_name: usd_0
    group_label: "Line Item Metrics"
    description: "Committed ARR. Equal to MRR * 12."
  }

  measure: sum_committed_recurring_revenue {
    type: sum
    sql: ${committed_recurring_revenue} ;;
    value_format_name: usd_0
    group_label: "Line Item Metrics"
    description: "Total committed recurring revenue between the committed revenue start month and end month."
  }

  measure: sum_committed_one_time_revenue {
    type: sum
    sql: ${committed_one_time_revenue} ;;
    value_format_name: usd_0
    group_label: "Line Item Metrics"
  }

  measure: sum_committed_revenue {
    type: sum
    sql: ${committed_revenue} ;;
    value_format_name: usd_0
    group_label: "Line Item Metrics"
    description: "Total committed revenue (recurring and one-time) from the full duration of this line item."
  }

  measure: sum_committed_primary_recurring_quantity {
    type: sum
    sql: ${committed_primary_recurring_quantity} ;;
    value_format_name: decimal_0
    group_label: "Line Item Metrics"
    description: "Committed quantity, only for the main products that drive seat pricing. See 'Quantity Type' field. Not available for admin-only order forms."
  }

  measure: sum_year_1_committed_quantity {
    type: sum
    sql: ${year_1_committed_quantity} ;;
    value_format_name: decimal_0
    group_label: "Year 1 Metrics"
    description: "Year 1 listed quantity in the opportunity line item. For recurring line items, this is the monthly quantity. Not available for admin-only order forms."
  }

  measure: sum_year_1_committed_monthly_recurring_revenue {
    type: sum
    sql: ${year_1_committed_monthly_recurring_revenue} ;;
    value_format_name: usd_0
    group_label: "Year 1 Metrics"
    description: "Committed recurring revenue for each month in Year 1."
  }

  measure: sum_year_1_committed_annual_recurring_revenue {
    type: sum
    sql: ${year_1_committed_annual_recurring_revenue} ;;
    value_format_name: usd_0
    group_label: "Year 1 Metrics"
    description: "Committed ARR in Year 1. Equal to MRR * 12."
  }

  measure: sum_year_1_committed_recurring_revenue {
    type: sum
    sql: ${year_1_committed_recurring_revenue} ;;
    value_format_name: usd_0
    group_label: "Year 1 Metrics"
    description: "Total committed recurring revenue in Year 1."
  }

  measure: sum_year_1_committed_one_time_revenue {
    type: sum
    sql: ${year_1_committed_one_time_revenue} ;;
    value_format_name: usd_0
    group_label: "Year 1 Metrics"
  }

  measure: sum_year_1_committed_revenue {
    type: sum
    sql: ${year_1_committed_revenue} ;;
    value_format_name: usd_0
    group_label: "Year 1 Metrics"
    description: "Total committed revenue (recurring and one-time) in Year 1."
  }

  measure: sum_year_1_committed_primary_recurring_quantity {
    type: sum
    sql: ${year_1_committed_primary_recurring_quantity} ;;
    value_format_name: decimal_0
    group_label: "Year 1 Metrics"
    description: "Committed quantity, only for the main products that drive seat pricing. See 'Quantity Type' field. Not available for admin-only order forms."
  }

#}

}
