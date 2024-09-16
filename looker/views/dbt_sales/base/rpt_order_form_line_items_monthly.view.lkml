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

  dimension: committed_monthly_recurring_revenue {
    hidden: yes
    type: number
    sql: ${TABLE}.committed_monthly_recurring_revenue ;;
    description: "Committed recurring revenue this month."
  }

  dimension: committed_one_time_revenue {
    hidden: yes
    type: number
    sql: ${TABLE}.committed_one_time_revenue ;;
    description: "Committed one-time revenue this month."
  }

  dimension: committed_revenue {
    hidden: yes
    type: number
    sql: ${TABLE}.committed_revenue ;;
    description: "Total committed revenue (recurring and one-time) this month."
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

  dimension: committed_quantity {
    hidden: yes
    type: number
    sql: ${TABLE}.committed_quantity ;;
    description: "Listed quantity in the opportunity line item. For recurring line items, this is the monthly quantity. Not available for admin-only order forms."
  }

#}

##################
#--- MEASURES ---#
##################

#{

  measure: sum_committed_monthly_recurring_revenue {
    type: sum
    sql: ${committed_monthly_recurring_revenue} ;;
    value_format_name: usd_0
    description: "Committed recurring revenue this month."
  }

  measure: sum_committed_one_time_revenue {
    type: sum
    sql: ${committed_one_time_revenue} ;;
    value_format_name: usd_0
    description: "Committed one-time revenue this month."
  }

  measure: sum_committed_revenue {
    type: sum
    sql: ${committed_revenue} ;;
    value_format_name: usd_0
    description: "Total committed revenue (recurring and one-time) this month."
  }

  measure: sum_committed_primary_recurring_quantity {
    type: sum
    sql: ${committed_primary_recurring_quantity} ;;
    value_format_name: decimal_0
    description: "Committed quantity, only for the main products that drive seat pricing. See 'Quantity Type' field. Not available for admin-only order forms."
  }

  measure: sum_committed_quantity {
    type: sum
    sql: ${committed_quantity} ;;
    value_format_name: decimal_0
    description: "Listed quantity in the opportunity line item. For recurring line items, this is the monthly quantity. Not available for admin-only order forms."
  }

#}

}
