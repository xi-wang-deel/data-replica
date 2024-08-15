include: "/looker/views/dbt_sales/base/rpt_order_form_line_items.view.lkml"

view: +rpt_order_form_line_items {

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
#---PARAMETERS---#
##################

#{ -- this enables to expand/collapse the code inside
#}

############
#---SETS---#
############

#{
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{
#}

##################
#--- MEASURES ---#
##################

#{
  measure: year_1_expected_quantity {
    type: sum
    sql: ${expected_quantity} ;;
    value_format_name: decimal_0
    group_label: "Year 1 Metrics"
    description: "Listed quantity in the opportunity line item. For recurring line items, this is the monthly quantity. Not available for admin-only order forms."
    filters: [product_year: "1"]
  }

  measure: year_1_expected_monthly_recurring_revenue {
    type: sum
    sql: ${expected_monthly_recurring_revenue} ;;
    value_format_name: usd_0
    group_label: "Year 1 Metrics"
    description: "Expected recurring revenue for each month in Year 1."
    filters: [product_year: "1"]
  }

  measure: year_1_expected_recurring_revenue {
    type: sum
    sql: ${expected_recurring_revenue} ;;
    value_format_name: usd_0
    group_label: "Year 1 Metrics"
    description: "Total expected recurring revenue in Year 1."
    filters: [product_year: "1"]
  }

  measure: year_1_expected_one_time_revenue {
    type: sum
    sql: ${expected_one_time_revenue} ;;
    value_format_name: usd_0
    group_label: "Year 1 Metrics"
    filters: [product_year: "1"]
  }

  measure: year_1_expected_revenue {
    type: sum
    sql: ${expected_revenue} ;;
    value_format_name: usd_0
    group_label: "Year 1 Metrics"
    description: "Total expected revenue (recurring and one-time) in Year 1."
    filters: [product_year: "1"]
  }

  measure: year_1_expected_primary_recurring_quantity {
    type: sum
    sql: ${expected_primary_recurring_quantity} ;;
    value_format_name: decimal_0
    group_label: "Year 1 Metrics"
    description: "Expected quantity, only for the main products that drive seat pricing. See 'Quantity Type' field. Not available for admin-only order forms."
    filters: [product_year: "1"]
  }



  measure: year_1_expected_quantity {
    type: sum
    sql: case when ${product_year} = ${order_form_duration_years}
          then ${expected_quantity} end ;;
    value_format_name: decimal_0
    group_label: "Year Final Metrics"
    description: "Listed quantity in the opportunity line item. For recurring line items, this is the monthly quantity. Not available for admin-only order forms."
  }

  measure: year_final_expected_monthly_recurring_revenue {
    type: sum
    sql: case when ${product_year} = ${order_form_duration_years}
          then ${expected_monthly_recurring_revenue} end ;;
    value_format_name: usd_0
    group_label: "Year Final Metrics"
    description: "Expected recurring revenue for each month in the final Year."
  }

  measure: year_final_expected_recurring_revenue {
    type: sum
    sql: case when ${product_year} = ${order_form_duration_years}
          then ${expected_recurring_revenue} end ;;
    value_format_name: usd_0
    group_label: "Year Final Metrics"
    description: "Total expected recurring revenue in the final Year."
  }

  measure: year_final_expected_one_time_revenue {
    type: sum
    sql: case when ${product_year} = ${order_form_duration_years}
          then ${expected_one_time_revenue} end ;;
    value_format_name: usd_0
    group_label: "Year Final Metrics"
  }

  measure: year_final_expected_revenue {
    type: sum
    sql: case when ${product_year} = ${order_form_duration_years}
          then ${expected_revenue} end ;;
    value_format_name: usd_0
    group_label: "Year Final Metrics"
    description: "Total expected revenue (recurring and one-time) in the final Year."
  }

  measure: year_final_expected_primary_recurring_quantity {
    type: sum
    sql: case when ${product_year} = ${order_form_duration_years}
          then ${expected_primary_recurring_quantity} end ;;
    value_format_name: decimal_0
    group_label: "Year Final Metrics"
    description: "Expected quantity, only for the main products that drive seat pricing. See 'Quantity Type' field. Not available for admin-only order forms."
  }

#}

############################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
############################################

#{
#}

}
