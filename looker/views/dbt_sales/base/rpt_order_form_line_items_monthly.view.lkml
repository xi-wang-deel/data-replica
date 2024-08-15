view: rpt_order_form_line_items_monthly {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_order_forms.rpt_order_form_line_items_monthly
   -- if prod -- analytics.dbt_order_forms.rpt_order_form_line_items_monthly
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Thomas Chan ;;
## Created date: 2024-08-13;;
## Updated date: 2024-08-14;;
## Description: Order form line items queryable by month.;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: pk {
    primary_key: yes
    hidden: yes
    type: string
    sql: concat(coalesce(${reporting_month}::string,''), '-', ${line_item_id}) ;;
  }

  dimension_group: reporting {
    type: time
    timeframes: [month, quarter, year]
    sql: ${TABLE}.reporting_month ;;
    description: ""
  }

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

  dimension: has_multiple_prepaid_contract_ids {
    type: yesno
    sql: ${TABLE}.has_multiple_prepaid_contract_ids ;;
    description: ""
  }

  dimension: client_billing_entity_id {
    type: number
    sql: ${TABLE}.client_billing_entity_id ;;
    description: ""
  }

  dimension: opportunity_id {
    type: string
    sql: ${TABLE}.opportunity_id ;;
    description: ""
  }

  dimension: line_item_id {
    type: string
    sql: ${TABLE}.line_item_id ;;
    description: "Salesforce line item id, or a concatenated key for admin-only order forms."
  }

  dimension: product_code {
    type: string
    sql: ${TABLE}.product_code ;;
    description: ""
  }

  dimension: product_name {
    type: string
    sql: ${TABLE}.product_name ;;
    description: ""
  }

  dimension: product_year {
    type: number
    sql: ${TABLE}.product_year ;;
    description: ""
  }

  dimension: primary_product_code {
    type: string
    sql: ${TABLE}.primary_product_code ;;
    description: ""
  }

  dimension: is_recurring {
    type: yesno
    sql: ${TABLE}.is_recurring ;;
    description: ""
  }

  dimension: expected_monthly_recurring_revenue {
    hidden: yes
    type: string
    sql: ${TABLE}.expected_monthly_recurring_revenue ;;
    description: "Expected recurring revenue this month."
  }

  dimension: expected_one_time_revenue {
    hidden: yes
    type: number
    sql: ${TABLE}.expected_one_time_revenue ;;
    description: "Expected one-time revenue this month."
  }

  dimension: expected_revenue {
    hidden: yes
    type: string
    sql: ${TABLE}.expected_revenue ;;
    description: "Total expected revenue (recurring and one-time) this month."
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

  dimension: expected_quantity {
    hidden: yes
    type: string
    sql: ${TABLE}.expected_quantity ;;
    description: "Listed quantity in the opportunity line item. For recurring line items, this is the monthly quantity. Not available for admin-only order forms."
  }

#}

##################
#--- MEASURES ---#
##################

#{

  measure: sum_expected_monthly_recurring_revenue {
    type: sum
    sql: ${expected_monthly_recurring_revenue} ;;
    value_format_name: usd_0
    description: "Expected recurring revenue this month."
  }

  measure: sum_expected_one_time_revenue {
    type: sum
    sql: ${expected_one_time_revenue) ;;
    value_format_name: usd_0
    description: "Expected one-time revenue this month."
  }

  measure: sum_expected_revenue {
    type: sum
    sql: ${expected_revenue} ;;
    value_format_name: usd_0
    description: "Total expected revenue (recurring and one-time) this month."
  }

  measure: sum_expected_primary_recurring_quantity {
    type: sum
    sql: ${expected_primary_recurring_quantity} ;;
    value_format_name: decimal_0
    description: "Expected quantity, only for the main products that drive seat pricing. See 'Quantity Type' field. Not available for admin-only order forms."
  }

  measure: sum_expected_quantity {
    type: sum
    sql: ${expected_quantity} ;;
    value_format_name: decimal_0
    description: "Listed quantity in the opportunity line item. For recurring line items, this is the monthly quantity. Not available for admin-only order forms."
  }

#}

}
