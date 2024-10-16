view: rpt_order_form_revenue_comparison_monthly {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_order_forms.rpt_order_form_revenue_comparison_monthly
   -- if prod -- analytics.dbt_order_forms.rpt_order_form_revenue_comparison_monthly
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Thomas Chan ;;
## Created date: 2024-08-13;;
## Updated date: 2024-08-14;;
## Description: For each committed revenue by primary product, compares revenue actuals each month.;;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    primary_key: yes
    hidden: yes
    type: string
    sql: ${TABLE}.unique_key ;;
  }

  dimension_group: reporting {
    type: time
    timeframes: [month, quarter, year]
    sql: ${TABLE}.reporting_month ;;
    description: ""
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

  dimension: primary_product_code {
    type: string
    sql: ${TABLE}.primary_product_code ;;
    description: ""
  }

  dimension: committed_monthly_recurring_revenue {
    hidden: yes
    type: string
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
    type: string
    sql: ${TABLE}.committed_revenue ;;
    description: "Total committed revenue (recurring and one-time) this month."
  }

  dimension: committed_primary_recurring_quantity {
    hidden: yes
    type: string
    sql: ${TABLE}.committed_primary_recurring_quantity ;;
    description: ""
  }

  dimension: count_primary_products_this_month {
    hidden: yes
    type: number
    sql: ${TABLE}.count_primary_products_this_month ;;
    description: ""
  }

  dimension: net_realized_commitment {
    hidden: yes
    type: string
    sql: ${TABLE}.net_realized_commitment ;;
    description: "Reported Revenues for Primary Products only."
  }

  dimension: gross_realized_commitment {
    hidden: yes
    type: string
    sql: ${TABLE}.gross_realized_commitment ;;
    description: "Net Realized Commitment capped at Committed Revenue."
  }

  dimension: under_realized_commitment {
    hidden: yes
    type: string
    sql: ${TABLE}.under_realized_commitment ;;
    description: "Committed Revenue minus Gross Realized Commitment."
  }

  dimension: over_realized_commitment {
    hidden: yes
    type: string
    sql: ${TABLE}.over_realized_commitment ;;
    description: "If Net Realized Commitment is greater than Committed Revenue, then it is Net Realized Commitment minus Committed Revenue."
  }

  dimension: committed_no_comparison {
    hidden: yes
    type: string
    sql: ${TABLE}.committed_no_comparison ;;
    description: "Committed Revenue that does not have a Net Realized Revenue comparison."
  }

  dimension: number_opportunities {
    type: number
    sql: ${TABLE}.number_opportunities ;;
    group_label: "Salesforce Opportunity Realization"
    description: "Number of Order Form opportunity_id's this month for this organization and primary_product_code."
  }

  dimension: has_multiple_opportunities {
    type: yesno
    sql: ${TABLE}.has_multiple_opportunities ;;
    group_label: "Salesforce Opportunity Realization"
    description: "Whether an organization has multiple Order Forms this month with the same primary product.
    If true, then not all the revenue can be associated with the ID chosen in the opportunity_id field."
  }

  dimension: opportunity_id {
    type: string
    sql: ${TABLE}.opportunity_id ;;
    group_label: "Salesforce Opportunity Realization"
    description: "Single Order Form Opportunity ID that was active for the given month, organization, and primary product. If there are multiple opportunities, then the one with the maximal sign date is chosen."
  }

  dimension: list_opportunity_ids {
    type: string
    sql: ${TABLE}.list_opportunity_ids ;;
    group_label: "Salesforce Opportunity Realization"
    label: "List Opportunity IDs"
    description: "Comma separated list of all Order Form opportunity_id's that had committed revenue this month for this organization_id and primary_product_code."
  }

  dimension_group: opportunity_product_committed_start {
    type: time
    timeframes: [month, quarter, year]
    sql: ${TABLE}.opportunity_product_committed_start_month ;;
    group_label: "Salesforce Opportunity Realization"
    description: "For the chosen opportunity_id and primary_product_code, provides the first committed revenue month."
  }

  dimension: is_opportunity_product_committed_start_month {
    type: yesno
    sql: ${TABLE}.is_opportunity_product_committed_start_month ;;
    group_label: "Salesforce Opportunity Realization"
    description: "Whether the reporting_month is equal to opportunity_product_committed_start_month.
    I.e. this month is the first month that the opportunity's product has Committed Revenue."
  }

  dimension_group: first_realized {
    type: time
    timeframes: [month, quarter, year]
    sql: ${TABLE}.first_realized_month ;;
    group_label: "Salesforce Opportunity Realization"
    description: "The first month when Revenue was Realized for this opportunity and product. This month is always on or after the Committed Start Month."
  }

  dimension: had_first_realized_month {
    type: yesno
    sql: ${TABLE}.had_first_realized_month ;;
    group_label: "Salesforce Opportunity Realization"
    description: "Whether this opportunity and product had realized revenue (all-time)."
  }

  dimension: months_to_realized {
    hidden: yes
    type: number
    sql: ${TABLE}.months_to_realized ;;
    group_label: "Salesforce Opportunity Realization"
    description: "Number of months between the Committed Start Month and First Realized Month. The minimum value is 0 (when both are in the same month)."
  }

  dimension: is_realized_in_committed_start_month {
    type: yesno
    sql: ${TABLE}.is_realized_in_committed_start_month ;;
    group_label: "Salesforce Opportunity Realization"
    description: "When Months to Realized is 0."
  }

  dimension: is_realized_in_committed_start_month_or_next_month {
    type: yesno
    sql: ${TABLE}.is_realized_in_committed_start_month_or_next_month ;;
    group_label: "Salesforce Opportunity Realization"
    description: "When Months to Realized is 0 or 1."
  }

  dimension: months_since_committed_start_month {
    type: number
    sql: ${TABLE}.months_since_committed_start_month ;;
    group_label: "Salesforce Opportunity Realization"
    description: "Number of months between the Committed Start Month and the current month."
  }


#}

##################
#--- MEASURES ---#
##################

#{

  measure: count {
    type: count
    description: "Counts the number of organization + primary product code combinations this month."
  }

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

  measure: sum_net_realized_commitment {
    type: sum
    sql: ${net_realized_commitment} ;;
    value_format_name: usd_0
    description: "Reported Revenues for Primary Products only."
  }

  measure: sum_gross_realized_commitment {
    type: sum
    sql: ${gross_realized_commitment} ;;
    value_format_name: usd_0
    description: "Net Realized Commitment capped at Committed Revenue."
  }

  measure: sum_under_realized_commitment {
    type: sum
    sql: ${under_realized_commitment} ;;
    value_format_name: usd_0
    description: "Committed Revenue minus Gross Realized Commitment."
  }

  measure: sum_over_realized_commitment {
    type: sum
    sql: ${over_realized_commitment} ;;
    value_format_name: usd_0
    description: "If Net Realized Commitment is greater than Committed Revenue, then it is Net Realized Commitment minus Committed Revenue."
  }

  measure: sum_committed_no_comparison {
    type: sum
    sql: ${committed_no_comparison} ;;
    value_format_name: usd_0
    label: "Sum Committed Revenue With No Comparison"
    description: "Committed Revenue that does not have a Net Realized Commitment comparison."
  }

#}

}
