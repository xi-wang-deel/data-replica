include: "/looker/views/dbt_sales/base/rpt_order_form_revenue_comparison_monthly.view.lkml"

view: +rpt_order_form_revenue_comparison_monthly {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Thomas Chan ;;
## Created date: 2024-08-13;;
## Updated date: 2024-08-14;;
## Description: For each expected revenue by primary product, compares revenue actuals each month.;;

#}

##################
#---PARAMETERS---#
##################

#{ -- this enables to expand/collapse the code inside
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension: has_opportunity_id {
    type: yesno
    sql: ${opportunity_id} is not null ;;
    group_label: "Salesforce Opportunity Realization"
    label: "Has Opportunity ID"
    description: "Whether this organization and product has an Opportunity ID for the reporting month. Opportunity ID will not be available for admin-only Order Forms."
  }

#}

##################
#--- MEASURES ---#
##################

#{

  measure: pct_net_realized_commitment {
    type: number
    value_format_name: percent_0
    sql: ${sum_net_realized_commitment} / NULLIF(${sum_committed_revenue}, 0) ;;
    group_label: "Total Realization"
    description: "Sum Net Realized Commitment divided by Sum Committed Revenue."
  }

  measure: pct_gross_realized_commitment {
    type: number
    value_format_name: percent_0
    sql: ${sum_gross_realized_commitment} / NULLIF(${sum_committed_revenue}, 0) ;;
    group_label: "Total Realization"
    description: "Sum Gross Realized Commitment divided by Sum Committed Revenue."
  }

  measure: pct_net_realized_recurring_commitment {
    type: number
    value_format_name: percent_0
    sql: ${sum_net_realized_recurring_commitment} / NULLIF(${sum_committed_recurring_revenue}, 0) ;;
    group_label: "Recurring Realization"
    description: "Sum Net Realized Recurring Commitment divided by Sum Committed Recurring Revenue."
  }

  measure: pct_gross_realized_recurring_commitment {
    type: number
    value_format_name: percent_0
    sql: ${sum_gross_realized_recurring_commitment} / NULLIF(${sum_committed_recurring_revenue}, 0) ;;
    group_label: "Recurring Realization"
    description: "Sum Gross Realized Recurring Commitment divided by Sum Committed Recurring Revenue."
  }

  measure: count_had_first_realized_month {
    type: sum
    sql: case when ${had_first_realized_month} then 1 end ;;
    value_format_name: decimal_0
    group_label: "Salesforce Opportunity Realization"
    description: "Counts the number of organization + primary product code combinations that had their first realized month (in any month)."
  }

  measure: count_is_realized_in_committed_start_month {
    type: sum
    sql: case when ${is_realized_in_committed_start_month} then 1 end ;;
    value_format_name: decimal_0
    group_label: "Salesforce Opportunity Realization"
    description: "Counts the number of organization + primary product code combinations where Months to Realized is 0."
  }

  measure: count_is_realized_in_committed_start_month_or_next_month {
    type: sum
    sql: case when ${is_realized_in_committed_start_month_or_next_month} then 1 end ;;
    value_format_name: decimal_0
    group_label: "Salesforce Opportunity Realization"
    description: "Counts the number of organization + primary product code combinations where Months to Realized is 0 or 1."
  }

  measure: pct_had_first_realized_month {
    type: number
    sql: ${count_had_first_realized_month} / ${count} ;;
    value_format_name: percent_1
    group_label: "Salesforce Opportunity Realization"
    description: "Percentage of organization + primary product code combinations that had their first realized month (in any month). Should be used with 'is_opportunity_product_committed_start_month' filtered to Yes to avoid double counting."
  }

  measure: pct_is_realized_in_committed_start_month {
    type: number
    sql: ${count_is_realized_in_committed_start_month} / ${count} ;;
    value_format_name: percent_1
    group_label: "Salesforce Opportunity Realization"
    description: "Percentage of organization + primary product code combinations where Months to Realized is 0. Should be used with 'is_opportunity_product_committed_start_month' filtered to Yes to avoid double counting."
  }

  measure: pct_is_realized_in_committed_start_month_or_next_month {
    type: number
    sql: ${count_is_realized_in_committed_start_month_or_next_month} / ${count} ;;
    value_format_name: percent_1
    group_label: "Salesforce Opportunity Realization"
    description: "Percentage of organization + primary product code combinations where Months to Realized is 0 or 1. Should be used with 'is_opportunity_product_committed_start_month' filtered to Yes to avoid double counting."
  }

#}
}
