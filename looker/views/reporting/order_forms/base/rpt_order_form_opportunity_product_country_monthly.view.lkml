view: rpt_order_form_opportunity_product_country_monthly {
  sql_table_name:
   -- if dev -- dev_analytics.rpt_order_forms.rpt_order_form_opportunity_product_country_monthly
   -- if prod -- analytics.rpt_order_forms.rpt_order_form_opportunity_product_country_monthly
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner: Thomas Chan ;;
## Created date: 2024-11-19;;
## Updated date: 2024-11-19;;
## Description: Monthly spine of committed OFs with row presenting a Reporting Month + Organization ID + Opportunity ID + Primary Product Code + Product Code + Country. Also includes net_change_in_ fields which measured the difference in Committed Revenues month-over-month, which means there is an extra month after the product's Commitment End Month to measure the negative net_change in Committed Revenues (i.e. Committed Revenues goes to $0).;;

#}

############
#---SETS---#
############

#{

  set: detail {
    fields: [
      reporting_month,
      organization_id,
      organization_name,
      primary_product_code,
      product_name,
      product_code,
      country_name,
      unique_key,
      committed_revenue_start_month,
      committed_revenue_end_month,
      committed_revenue,
      committed_recurring_revenue,
      committed_one_time_revenue,
      committed_quantity
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension_group: reporting {
    type: time
    timeframes: [month, quarter, year]
    sql: ${TABLE}.reporting_month ;;
    description: "Grain includes the particular month to measure the commitment."
  }

  dimension: unique_key {
    hidden: yes
    primary_key: yes
    type: string
    sql: ${TABLE}.unique_key ;;
    description: "Unique key made up of Reporting Month, Organization ID, Opportunity ID, Primary Product Code, Product Code, Country Name.
    Organization ID is required in the key because Opportunities can be split between Organizations.
    Primary Product Code is required because admin-only OFs do not have product codes."
  }

  dimension: source {
    type: string
    sql: ${TABLE}.source ;;
    description: "Data is from Salesforce or Admin. Synced OFs uses Salesforce line item data."
  }

  dimension: sync_status {
    type: string
    sql: ${TABLE}.sync_status ;;
    description: "Data can be from a Synced order form, or might only exist from either source."
  }

  dimension: organization_id {
    type: number
    sql: ${TABLE}.organization_id ;;
    description: "Organization ID from dim_organization.
    Prioritizes the Organization ID from the synced OF.
    For Salesforce-only OFs, uses the Organization ID associated with the Salesforce Account."
  }

  dimension: organization_name {
    type: string
    sql: ${TABLE}.organization_name ;;
    description: "Name of Organization. Uses dim_organization where possible, but if the underlying OF is not linked to an Organization, then it uses SF Account name."
  }

  dimension: opportunity_id {
    type: string
    sql: ${TABLE}.opportunity_id ;;
    description: "Salesforce Opportunity ID. Synced OFs will have this ID as their sync reference."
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
    description: "When the Salesforce Opportunity moved to DealHub Status = WON.
    If missing, takes the minimum created date for all synced OFs.
    If Admin-only, takes the date the OF created date."
  }

  dimension: primary_product_code {
    type: string
    sql: ${TABLE}.primary_product_code ;;
    description: "Primary Product Code of the Salesforce Product Code.
    For Admin-only OFs, makes the simplifying assumption that the categories in the order cost allocation are equivalent to primary products.
    For Admin-only OFs without an order cost allocation, assigns the code 'missing_product'."
  }

  dimension: product_code {
    type: string
    sql: ${TABLE}.product_code ;;
    description: "The type of product the line item is for, eg 'EOR', 'IC'."
    }

    dimension: product_name {
    type: string
    sql: ${TABLE}.product_name ;;
    description: "Product name in salesforce"
  }

  dimension: country_name {
    type: string
    sql: ${TABLE}.country_name ;;
    description: "Country listed in Opportunity Line Item. Empty if no country is specified."
  }

  dimension: quantity_type {
    type: string
    sql: ${TABLE}.quantity_type ;;
    description: "'primary_recurring' for the main products that drive the seat-based pricing.
    'secondary_recurring' for add-on products.
    'one-time' for one-time products."
  }

  dimension: is_recurring {
    type: yesno
    sql: ${TABLE}.is_recurring ;;
    description: "Whether the product code is considered a recurring. For admin-only OFs, any primary product that has a duration longer than 1 month is considered recurring."
  }

  dimension: committed_one_time_revenue {
    hidden: yes
    type: number
    value_format_name: usd_0
    sql: ${TABLE}.committed_one_time_revenue ;;
    description: "Committed one-time revenue this month."
  }

  dimension: committed_primary_recurring_quantity {
    hidden: yes
    type: number
    value_format_name: decimal_0
    sql: ${TABLE}.committed_primary_recurring_quantity ;;
    description: "Committed quantity this month, but only for the main products that drive seat pricing. See the quantity_type field in rpt_order_form_line_items. Not available for admin-only order forms."
  }

  dimension: committed_quantity {
    hidden: yes
    type: number
    value_format_name: decimal_0
    sql: ${TABLE}.committed_quantity ;;
    description: "Committed quantity this month. Not available for admin-only order forms."
  }

  dimension: committed_recurring_revenue {
    hidden: yes
    type: number
    value_format_name: usd_0
    sql: ${TABLE}.committed_recurring_revenue ;;
    description: "Committed recurring revenue this month."
  }

  dimension: committed_revenue {
    hidden: yes
    type: number
    value_format_name: usd_0
    sql: ${TABLE}.committed_revenue ;;
    description: "Total committed revenue (recurring and one-time) this month."
  }

  dimension: committed_revenue_start_month {
    type: date
    sql: ${TABLE}.committed_revenue_start_month ;;
    description: "For recurring products, it would be the first month that this Organization ID, Opportunity ID, Primary Product Code, Product Code, and Country Name
    had Committed Revenue.
    For one-time products, committed revenues only occur in the reporting month."
  }

  dimension: committed_revenue_end_month {
    type: date
    sql: ${TABLE}.committed_revenue_end_month ;;
    description: "For recurring products, it would be the last month that this Organization ID, Opportunity ID, Primary Product Code, Product Code, and Country Name
    had Committed Revenue.
    For one-time products, committed revenues only occur in the reporting month."
  }

  dimension: net_change_in_committed_recurring_revenue {
    hidden: yes
    type: number
    value_format_name: usd_0
    sql: ${TABLE}.net_change_in_committed_recurring_revenue ;;
    description: "The net change between this month and the previous month in committed recurring revenue."
  }

  dimension: net_change_in_committed_one_time_revenue {
    hidden: yes
    type: number
    value_format_name: usd_0
    sql: ${TABLE}.net_change_in_committed_one_time_revenue ;;
    description: "The net change between this month and the previous month in committed one-time revenue."
  }

  dimension: net_change_in_committed_revenue {
    hidden: yes
    type: number
    value_format_name: usd_0
    sql: ${TABLE}.net_change_in_committed_revenue ;;
    description: "The net change between this month and the previous month in committed revenue."
  }

  dimension: net_change_in_committed_primary_recurring_quantity {
    hidden: yes
    type: number
    value_format_name: decimal_0
    sql: ${TABLE}.net_change_in_committed_primary_recurring_quantity ;;
    description: "The net change between this month and the previous month in committed primary recurring quantity."
  }

  dimension: net_change_in_committed_quantity {
    hidden: yes
    type: number
    value_format_name: decimal_0
    sql: ${TABLE}.net_change_in_committed_quantity ;;
    description: "The net change between this month and the previous month in committed quantity."
  }

#}

##################
#--- MEASURES ---#
##################

#{

  measure: sum_committed_one_time_revenue {
    type: sum
    value_format_name: usd_0
    sql: ${committed_one_time_revenue} ;;
    description: "Committed one-time revenue this month."
    group_label: "Committed Revenue"
    drill_fields: [detail*]
  }

  measure: sum_committed_primary_recurring_quantity {
    type: sum
    value_format_name: decimal_0
    sql: ${committed_primary_recurring_quantity} ;;
    description: "Committed quantity this month, but only for the main products that drive seat pricing. See the quantity_type field in rpt_order_form_line_items. Not available for admin-only order forms."
    group_label: "Committed Quantity"
    drill_fields: [detail*]
  }

  measure: sum_committed_quantity {
    type: sum
    value_format_name: decimal_0
    sql: ${committed_quantity} ;;
    description: "Committed quantity this month. Not available for admin-only order forms."
    group_label: "Committed Quantity"
    drill_fields: [detail*]
  }

  measure: sum_committed_recurring_revenue {
    type: sum
    value_format_name: usd_0
    sql: ${committed_recurring_revenue} ;;
    description: "Committed recurring revenue this month."
    group_label: "Committed Revenue"
    drill_fields: [detail*]
  }

  measure: sum_committed_revenue {
    type: sum
    value_format_name: usd_0
    sql: ${committed_revenue} ;;
    description: "Total committed revenue (recurring and one-time) this month."
    group_label: "Committed Revenue"
    drill_fields: [detail*]
  }

  measure: sum_net_change_in_committed_recurring_revenue {
    type: sum
    value_format_name: usd_0
    sql: ${net_change_in_committed_recurring_revenue} ;;
    description: "The net change between this month and the previous month in committed recurring revenue."
    group_label: "Net Change In Committed Revenue"
    drill_fields: [detail*]
  }

  measure: sum_net_change_in_committed_one_time_revenue {
    type: sum
    value_format_name: usd_0
    sql: ${net_change_in_committed_one_time_revenue} ;;
    description: "The net change between this month and the previous month in committed one-time revenue."
    group_label: "Net Change In Committed Revenue"
    drill_fields: [detail*]
  }

  measure: sum_net_change_in_committed_revenue {
    type: sum
    value_format_name: usd_0
    sql: ${net_change_in_committed_revenue} ;;
    description: "The net change between this month and the previous month in committed revenue."
    group_label: "Net Change In Committed Revenue"
    drill_fields: [detail*]
  }

  measure: sum_net_change_in_committed_primary_recurring_quantity {
    type: sum
    value_format_name: decimal_0
    sql: ${net_change_in_committed_primary_recurring_quantity} ;;
    description: "The net change between this month and the previous month in committed primary recurring quantity."
    group_label: "Net Change In Committed Quantity"
    drill_fields: [detail*]
  }

  measure: sum_net_change_in_committed_quantity {
    type: sum
    value_format_name: decimal_0
    sql: ${net_change_in_committed_quantity} ;;
    description: "The net change between this month and the previous month in committed quantity."
    group_label: "Net Change In Committed Quantity"
    drill_fields: [detail*]
  }

#}

}
