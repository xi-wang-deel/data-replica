include: "/looker/views/dbt_sales/base/rpt_order_form_revenue_comparison_monthly.view.lkml"

view: +rpt_order_form_revenue_comparison_monthly {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Thomas Chan ;;
## Created date: 2024-08-13;;
## Updated date: 2024-12-12;;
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

  measure: count_is_opportunity_product_committed_start_month {
    type: count
    value_format_name: decimal_0
    filters: [is_opportunity_product_committed_start_month: "yes"]
    group_label: "SF Opp Realization - Count"
    description: "Counts the number of organization + primary product code combinations where the reporting month is the first month that the opportunity's product has Committed Revenue."
  }

  measure: count_had_first_realized_month {
    hidden: yes
    type: count
    value_format_name: decimal_0
    filters: [is_opportunity_product_committed_start_month: "yes", had_first_realized_month: "yes"]
    group_label: "SF Opp Realization - Count"
    description: "Counts the number of organization + primary product code combinations that had their first realized month (in any month). Only reported in the Opportunity Product Committed Start Month."
  }

  measure: count_is_realized_in_committed_start_month {
    type: count
    value_format_name: decimal_0
    filters: [is_opportunity_product_committed_start_month: "yes", is_realized_in_committed_start_month: "yes"]
    group_label: "SF Opp Realization - Count"
    description: "Counts the number of organization + primary product code combinations where Months to Realized is 0. Only reported in the Opportunity Product Committed Start Month."
  }

  measure: count_is_realized_in_committed_start_month_or_next_month {
    type: count
    value_format_name: decimal_0
    filters: [is_opportunity_product_committed_start_month: "yes", is_realized_in_committed_start_month_or_next_month: "yes"]
    group_label: "SF Opp Realization - Count"
    description: "Counts the number of organization + primary product code combinations where Months to Realized is 0 or 1. Only reported in the Opportunity Product Committed Start Month."
  }

  measure: pct_had_first_realized_month {
    hidden: yes
    type: number
    value_format_name: percent_1
    sql: ${count_had_first_realized_month} / ${count_is_opportunity_product_committed_start_month} ;;
    group_label: "SF Opp Realization - Count"
    description: "Percentage of organization + primary product code combinations that had their first realized month (in any month). Only reported in the Opportunity Product Committed Start Month."
  }

  measure: pct_is_realized_in_committed_start_month {
    type: number
    value_format_name: percent_1
    sql: ${count_is_realized_in_committed_start_month} / ${count_is_opportunity_product_committed_start_month} ;;
    group_label: "SF Opp Realization - Count"
    description: "Percentage of organization + primary product code combinations where Months to Realized is 0. Only reported in the Opportunity Product Committed Start Month."
  }

  measure: pct_implementation_with_delayed_start_date {
    type: number
    sql: 1 - ${pct_is_realized_in_committed_start_month} ;;
    value_format_name: percent_1
    group_label: "SF Opp Realization - Count"
    description: "Opposite of Pct Is Realized In Committed Start Month. Percentage of organization + primary product code combinations where Months to Realized is greater than 0. Only reported in the Opportunity Product Committed Start Month."
  }

  measure: pct_is_realized_in_committed_start_month_or_next_month {
    type: number
    sql: ${count_is_realized_in_committed_start_month_or_next_month} / ${count_is_opportunity_product_committed_start_month} ;;
    value_format_name: percent_1
    group_label: "SF Opp Realization - Count"
    description: "Percentage of organization + primary product code combinations where Months to Realized is 0 or 1. Only reported in the Opportunity Product Committed Start Month."
  }

  measure: sum_committed_recurring_revenue_in_committed_start_month {
    type: sum
    sql: ${committed_recurring_revenue} ;;
    filters: [is_opportunity_product_committed_start_month: "yes"]
    group_label: "SF Opp Realization - $"
    value_format_name: usd_0
    description: "Sums the Committed Recurring Revenue of organization + primary product code combinations where the reporting month is the first month that the opportunity's product has Committed Revenue."
  }

  measure: sum_committed_is_realized_in_committed_start_month {
    type: sum
    sql: ${committed_recurring_revenue} ;;
    filters: [is_opportunity_product_committed_start_month: "yes", is_realized_in_committed_start_month: "yes"]
    group_label: "SF Opp Realization - $"
    value_format_name: usd_0
    description: "Sums the Committed Recurring Revenue of organization + primary product code combinations where Months to Realized is 0. Only reported in the Opportunity Product Committed Start Month."
  }

  measure: sum_committed_is_realized_in_committed_start_month_or_next_month {
    type: sum
    sql: ${committed_recurring_revenue} ;;
    filters: [is_opportunity_product_committed_start_month: "yes", is_realized_in_committed_start_month_or_next_month: "yes"]
    group_label: "SF Opp Realization - $"
    value_format_name: usd_0
    description: "Sums the Committed Recurring Revenue of organization + primary product code combinations where Months to Realized is 0 or 1. Only reported in the Opportunity Product Committed Start Month."
  }

  measure: pct_committed_is_realized_in_committed_start_month {
    type: number
    sql: ${sum_committed_is_realized_in_committed_start_month} / ${sum_committed_recurring_revenue_in_committed_start_month} ;;
    value_format_name: percent_1
    group_label: "SF Opp Realization - $"
    description: "Percentage the Committed Recurring Revenue of organization + primary product code combinations where Months to Realized is 0. Only reported in the Opportunity Product Committed Start Month."
  }

  measure: pct_committed_is_realized_in_committed_start_month_or_next_month {
    type: number
    sql: ${sum_committed_is_realized_in_committed_start_month_or_next_month} / ${sum_committed_recurring_revenue_in_committed_start_month} ;;
    value_format_name: percent_1
    group_label: "SF Opp Realization - $"
    description: "Percentage the Committed Recurring Revenue of organization + primary product code combinations where Months to Realized is 0 or 1. Only reported in the Opportunity Product Committed Start Month."
  }

  measure: pct_committed_implementation_with_delayed_start_date {
    type: number
    sql: 1 - ${pct_committed_is_realized_in_committed_start_month} ;;
    group_label: "SF Opp Realization - $"
    value_format_name: percent_1
    description: "Opposite of Pct Committed Is Realized In Committed Start Month. Percentage of Committed Recurring Revenue organization + primary product code combinations where Months to Realized is greater than 0. Only reported in the Opportunity Product Committed Start Month."
  }
#}

}
