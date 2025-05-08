view: rpt_order_form_revenue_comparison_monthly {
  sql_table_name:
   -- if dev -- dev_analytics.rpt_order_forms.rpt_order_form_revenue_comparison_monthly
   -- if prod -- analytics.rpt_order_forms.rpt_order_form_revenue_comparison_monthly
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Thomas Chan ;;
## Created date: 2024-08-13;;
## Updated date: 2024-11-13;;
## Description: For each committed revenue by primary product, compares revenue actuals each month.;;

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
      committed_revenue,
      net_realized_commitment,
      committed_recurring_revenue,
      net_realized_recurring_commitment,
      net_activated_recurring_revenue_estimate,
      gross_activated_recurring_revenue_estimate,
      activatable_recurring_revenue
    ]
  }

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
    description: "A unique id created from reporting_month, organization_id, and primary_product_code"
  }

  dimension_group: reporting {
    type: time
    timeframes: [month, quarter, year]
    sql: ${TABLE}.reporting_month ;;
    description: "The month to compare commitment and realized commitment."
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

  dimension: primary_product_code {
    type: string
    sql: ${TABLE}.primary_product_code ;;
    description: "Primary Product Code of the Salesforce Product Code.
    For Admin-only OFs, makes the simplifying assumption that the categories in the order cost allocation are equivalent to primary products.
    For Admin-only OFs without an order cost allocation, assigns the code 'missing_product'."
  }

  dimension: has_missing_product_only {
    type: yesno
    sql: ${TABLE}.has_missing_product_only ;;
    description: "For the Organization and Reporting Month, the only Commitment is an Admin-only OF without product allocations.
    In these scenarios, Realized Commitment compares all Primary Product Revenue."
  }

  dimension: committed_recurring_revenue {
    hidden: yes
    type: number
    sql: ${TABLE}.committed_recurring_revenue ;;
    value_format_name: usd_0
    description: "Committed recurring revenue this month."
  }

  dimension: net_change_in_committed_recurring_revenue {
    hidden: yes
    type: number
    sql: ${TABLE}.net_change_in_committed_recurring_revenue ;;
    value_format_name: usd_0
    description: "The net change between this month and the previous month in committed recurring revenue."
  }

  dimension: committed_one_time_revenue {
    hidden: yes
    type: number
    sql: ${TABLE}.committed_one_time_revenue ;;
    value_format_name: usd_0
    description: "Committed one-time revenue this month."
  }

  dimension: net_change_in_committed_one_time_revenue {
    hidden: yes
    type: number
    sql: ${TABLE}.net_change_in_committed_one_time_revenue ;;
    value_format_name: usd_0
    description: "The net change between this month and the previous month in committed one-time revenue."
  }

  dimension: committed_revenue {
    hidden: yes
    type: number
    sql: ${TABLE}.committed_revenue ;;
    value_format_name: usd_0
    description: "Total committed revenue (recurring and one-time) this month."
  }

  dimension: net_change_in_committed_revenue {
    hidden: yes
    type: number
    sql: ${TABLE}.net_change_in_committed_revenue ;;
    value_format_name: usd_0
    description: "The net change between this month and the previous month in committed revenue."
  }

  dimension: committed_primary_recurring_quantity {
    hidden: yes
    type: number
    sql: ${TABLE}.committed_primary_recurring_quantity ;;
    value_format_name: decimal_0
    description: "Committed quantity this month, but only for the main products that drive seat pricing. See the quantity_type field in rpt_order_form_line_items. Not available for admin-only order forms."
    }

  dimension: net_change_in_committed_primary_recurring_quantity {
    hidden: yes
    type: number
    sql: ${TABLE}.net_change_in_committed_primary_recurring_quantity ;;
    value_format_name: decimal_0
    description: "The net change between this month and the previous month in committed primary recurring quantity."
  }

  dimension: committed_quantity {
    hidden: yes
    type: number
    sql: ${TABLE}.committed_quantity ;;
    value_format_name: decimal_0
    description: "Listed quantity in the opportunity line item. For recurring line items, this is the monthly quantity. Not available for admin-only order forms."
  }

  dimension: net_change_in_committed_quantity {
    hidden: yes
    type: number
    sql: ${TABLE}.net_change_in_committed_quantity ;;
    value_format_name: decimal_0
    description: "The net change between this month and the previous month in committed quantity."
  }

  dimension: count_primary_products_this_month {
    hidden: yes
    type: number
    sql: ${TABLE}.count_primary_products_this_month ;;
    description: "Number of primary products for this organization this month."
  }

  dimension: actual_revenue {
    hidden: yes
    type: number
    sql: ${TABLE}.actual_revenue ;;
    value_format_name: usd_0
    description: "Reported Revenue for the Reporting Month, Organization ID, and Primary Product.
    Only includes revenue streams with a Primary Product Code, and includes Unrealized Commitment Fees.
    Includes Products that do have Committed Revenues that month.
    If the primary_product_code is 'missing_product' and the count of products is equal to 1 (i.e. there is no committed revenues for another product that month), then Actual Revenue is calculated without considering Primary Product."
  }

  dimension: actual_recurring_revenue {
    hidden: yes
    type: number
    sql: ${TABLE}.actual_recurring_revenue ;;
    value_format_name: usd_0
    description: "Same as Actual Revenue, but only includes revenue streams that are considered Recurring in dim_revenue_stream."
  }

  dimension: unrealized_commitment_fee {
    hidden: yes
    type: number
    sql: ${TABLE}.unrealized_commitment_fee ;;
    value_format_name: usd_0
    description: "Unrealized Commitment Fees that were recognized as Revenue that month.
    Included in Actual Revenues, Realized Commitment metrics, and also the Recurring versions of these metrics.
    Excluded from Net and Gross Activated Recurring Revenue Estimate."
  }

  dimension: has_revenue_comparison {
    hidden: yes
    type: yesno
    sql: ${TABLE}.has_revenue_comparison ;;
    description: "Logic for whether we can determine the Realized Commitment for the given organization and primary_product_code."
  }

  dimension: net_realized_commitment {
    hidden: yes
    type: number
    sql: ${TABLE}.net_realized_commitment ;;
    value_format_name: usd_0
    description: "Reported Revenues for Primary Products only."
  }

  dimension: gross_realized_commitment {
    hidden: yes
    type: number
    sql: ${TABLE}.gross_realized_commitment ;;
    value_format_name: usd_0
    description: "Net Realized Commitment capped at Committed Revenue."
  }

  dimension: under_realized_commitment {
    hidden: yes
    type: number
    sql: ${TABLE}.under_realized_commitment ;;
    value_format_name: usd_0
    description: "Committed Revenue minus Gross Realized Commitment."
  }

  dimension: over_realized_commitment {
    hidden: yes
    type: number
    sql: ${TABLE}.over_realized_commitment ;;
    value_format_name: usd_0
    description: "If Net Realized Commitment is greater than Committed Revenue, then it is Net Realized Commitment minus Committed Revenue."
  }

  dimension: committed_no_comparison {
    hidden: yes
    type: number
    sql: ${TABLE}.committed_no_comparison ;;
    value_format_name: usd_0
    description: "Committed Revenue that does not have a Net Realized Revenue comparison."
  }

  dimension: net_realized_recurring_commitment {
    hidden: yes
    type: number
    sql: ${TABLE}.net_realized_recurring_commitment ;;
    value_format_name: usd_0
    description: "Reported Recurring Revenues for Primary Products only."
  }

  dimension: gross_realized_recurring_commitment {
    hidden: yes
    type: number
    sql: ${TABLE}.gross_realized_recurring_commitment ;;
    value_format_name: usd_0
    description: "Net Realized Recurring Commitment capped at Committed Recurring Revenue."
  }

  dimension: under_realized_recurring_commitment {
    hidden: yes
    type: number
    sql: ${TABLE}.under_realized_recurring_commitment ;;
    value_format_name: usd_0
    description: "Committed Recurring Revenue minus Gross Realized Recurring Commitment."
  }

  dimension: over_realized_recurring_commitment {
    hidden: yes
    type: number
    sql: ${TABLE}.over_realized_recurring_commitment ;;
    value_format_name: usd_0
    description: "If Net Realized Recurring Commitment is greater than Committed Recurring Revenue, then it is Net Realized Recurring Commitment minus Committed Recurring Revenue."
  }

  dimension: recurring_committed_no_comparison {
    hidden: yes
    type: number
    sql: ${TABLE}.recurring_committed_no_comparison ;;
    value_format_name: usd_0
    description: "Committed Recurring Revenue that does not have a Net Realized Revenue comparison."
  }

  dimension: number_opportunities {
    type: number
    sql: ${TABLE}.number_opportunities ;;
    group_label: "SF Opp Realization"
    description: "Number of Order Form opportunity_id's this month for this organization and primary_product_code."
  }

  dimension: has_multiple_opportunities {
    type: yesno
    sql: ${TABLE}.has_multiple_opportunities ;;
    group_label: "SF Opp Realization"
    description: "Whether an organization has multiple Order Forms this month with the same primary product.
    If true, then not all the revenue can be associated with the ID chosen in the opportunity_id field."
  }

  dimension: opportunity_id {
    type: string
    sql: ${TABLE}.opportunity_id ;;
    group_label: "SF Opp Realization"
    description: "Single Order Form Opportunity ID that was active for the given month, organization, and primary product. If there are multiple opportunities, then the one with the maximal sign date is chosen."
  }

  dimension: list_opportunity_ids {
    type: string
    sql: ${TABLE}.list_opportunity_ids ;;
    group_label: "SF Opp Realization"
    label: "List Opportunity IDs"
    description: "Comma separated list of all Order Form opportunity_id's that had committed revenue this month for this organization_id and primary_product_code."
  }

  dimension_group: opportunity_product_committed_start {
    type: time
    timeframes: [month, quarter, year]
    sql: ${TABLE}.opportunity_product_committed_start_month ;;
    group_label: "SF Opp Realization"
    description: "For the chosen opportunity_id and primary_product_code, provides the first committed revenue month."
  }

  dimension: is_opportunity_product_committed_start_month {
    type: yesno
    sql: ${TABLE}.is_opportunity_product_committed_start_month ;;
    group_label: "SF Opp Realization"
    description: "Whether the reporting_month is equal to opportunity_product_committed_start_month.
    I.e. this month is the first month that the opportunity's product has Committed Revenue."
  }

  dimension_group: first_realized {
    type: time
    timeframes: [month, quarter, year]
    sql: ${TABLE}.first_realized_month ;;
    group_label: "SF Opp Realization"
    description: "The first month when Revenue was Realized for this opportunity and product. This month is always on or after the Committed Start Month."
  }

  dimension: had_first_realized_month {
    type: yesno
    sql: ${TABLE}.had_first_realized_month ;;
    group_label: "SF Opp Realization"
    description: "Whether this opportunity and product had realized revenue (all-time)."
  }

  dimension: months_to_realized {
    type: number
    sql: ${TABLE}.months_to_realized ;;
    group_label: "SF Opp Realization"
    description: "Number of months between the Committed Start Month and First Realized Month. The minimum value is 0 (when both are in the same month)."
  }

  dimension: is_realized_in_committed_start_month {
    type: yesno
    sql: ${TABLE}.is_realized_in_committed_start_month ;;
    group_label: "SF Opp Realization"
    description: "When Months to Realized is 0."
  }

  dimension: is_realized_in_committed_start_month_or_next_month {
    type: yesno
    sql: ${TABLE}.is_realized_in_committed_start_month_or_next_month ;;
    group_label: "SF Opp Realization"
    description: "When Months to Realized is 0 or 1."
  }

  dimension: months_since_committed_start_month {
    type: number
    sql: ${TABLE}.months_since_committed_start_month ;;
    group_label: "SF Opp Realization"
    description: "Number of months between the Committed Start Month and the current month."
  }

  dimension: activated_comparison_month {
    type: date
    sql: ${TABLE}.activated_comparison_month ;;
    group_label: "Activatable Recurring Revenue"
    description: "Determines the month of comparison used to calculate net_ and gross_activated_recurring_revenue_estimate.
    For past completed months, use the same month.
    For the current and future months, use the latest completed month."
  }

  dimension: net_activated_recurring_revenue_estimate {
    hidden: yes
    type: number
    sql: ${TABLE}.net_activated_recurring_revenue_estimate ;;
    value_format_name: usd_0
    description: "The actual or estimated recurring revenue realized.
    For past completed months, it is equal to Net Realized Recurring Commitment excluding Unrealized Commitment Fees in that month.
    For the current and future months, use the amount from the latest completed month (making this an estimate).
    The exact month of comparison is activated_comparison_month."
  }

  dimension: gross_activated_recurring_revenue_estimate {
    hidden: yes
    type: number
    sql: ${TABLE}.gross_activated_recurring_revenue_estimate ;;
    value_format_name: usd_0
    description: "Same logic used in net_activated_recurring_revenue_estimate, but is capped at Committed Recurring Revenue."
  }

  dimension: activatable_recurring_revenue {
    hidden: yes
    type: number
    value_format_name: usd_0
    sql: ${TABLE}.activatable_recurring_revenue ;;
    description: "Estimates the amount of Committed Recurring Revenue that can be converted into client spending, which the client is not yet spending today.
    Difference between committed_recurring_revenue and gross_activated_recurring_revenue_estimate.
    Can't be a negative amount."
  }

  dimension: consumed_dbc_credits {
    hidden: yes
    type: number
    sql: ${TABLE}.consumed_dbc_credits ;;
    value_format_name: usd_0
    description: "Total consumed DBC credits, calculated from invoices and transactions."
  }


#}

##################
#--- MEASURES ---#
##################

#{

  measure: count {
    type: count
    description: "Counts the number of organization + primary product code combinations this month."
    drill_fields: [detail*]
  }

  measure: sum_committed_recurring_revenue {
    type: sum
    sql: ${committed_recurring_revenue} ;;
    value_format_name: usd_0
    description: "Committed recurring revenue this month."
    group_label: "Committed Revenue"
    drill_fields: [detail*]
  }

  measure: sum_net_change_in_committed_recurring_revenue {
    type: sum
    sql: ${net_change_in_committed_recurring_revenue} ;;
    value_format_name: usd_0
    description: "The net change between this month and the previous month in committed recurring revenue."
    group_label: "Net Change In Committed Revenue"
    drill_fields: [detail*]
  }

  measure: sum_committed_one_time_revenue {
    type: sum
    sql: ${committed_one_time_revenue} ;;
    value_format_name: usd_0
    description: "Committed one-time revenue this month."
    group_label: "Committed Revenue"
    drill_fields: [detail*]
  }

  measure: sum_net_change_in_committed_one_time_revenue {
    type: sum
    sql: ${net_change_in_committed_one_time_revenue} ;;
    value_format_name: usd_0
    description: "The net change between this month and the previous month in committed one-time revenue."
    group_label: "Net Change In Committed Revenue"
    drill_fields: [detail*]
  }

  measure: sum_committed_revenue {
    type: sum
    sql: ${committed_revenue} ;;
    value_format_name: usd_0
    description: "Total committed revenue (recurring and one-time) this month."
    group_label: "Committed Revenue"
    drill_fields: [detail*]
  }

  measure: sum_net_change_in_committed_revenue {
    type: sum
    sql: ${net_change_in_committed_revenue} ;;
    value_format_name: usd_0
    description: "The net change between this month and the previous month in committed revenue."
    group_label: "Net Change In Committed Revenue"
    drill_fields: [detail*]
  }

  measure: sum_committed_primary_recurring_quantity {
    type: sum
    sql: ${committed_primary_recurring_quantity} ;;
    value_format_name: decimal_0
    description: "Committed quantity, only for the main products that drive seat pricing. See 'Quantity Type' field. Not available for admin-only order forms."
    group_label: "Committed Quantity"
    drill_fields: [detail*]
  }

  measure: sum_net_change_in_committed_primary_recurring_quantity {
    type: sum
    sql: ${net_change_in_committed_primary_recurring_quantity} ;;
    value_format_name: decimal_0
    description: "The net change between this month and the previous month in committed primary recurring quantity."
    group_label: "Net Change In Committed Quantity"
    drill_fields: [detail*]
  }

  measure: sum_committed_quantity {
    type: sum
    sql: ${committed_quantity} ;;
    value_format_name: decimal_0
    description: "Listed quantity in the opportunity line item. For recurring line items, this is the monthly quantity. Not available for admin-only order forms."
    group_label: "Committed Quantity"
    drill_fields: [detail*]
  }

  measure: sum_net_change_in_committed_quantity {
    type: sum
    sql: ${net_change_in_committed_quantity} ;;
    value_format_name: decimal_0
    description: "The net change between this month and the previous month in committed quantity."
    group_label: "Net Change In Committed Quantity"
    drill_fields: [detail*]
  }

  measure: sum_actual_revenue {
    type: sum
    sql: ${actual_revenue} ;;
    value_format_name: usd_0
    description: "Reported Revenue for the Reporting Month, Organization ID, and Primary Product.
    Only includes revenue streams with a Primary Product Code, and includes Unrealized Commitment Fees.
    Includes Products that do have Committed Revenues that month.
    If the primary_product_code is 'missing_product' and the count of products is equal to 1 (i.e. there is no committed revenues for another product that month), then Actual Revenue is calculated without considering Primary Product."
    group_label: "Actual Revenue"
    drill_fields: [detail*]
  }

  measure: sum_actual_recurring_revenue {
    type: sum
    sql: ${actual_recurring_revenue} ;;
    value_format_name: usd_0
    description: "Same as Actual Revenue, but only includes revenue streams that are considered Recurring in dim_revenue_stream."
    group_label: "Actual Revenue"
    drill_fields: [detail*]
  }

  measure: sum_unrealized_commitment_fee {
    type: sum
    sql: ${unrealized_commitment_fee} ;;
    value_format_name: usd_0
    description: "Unrealized Commitment Fees that were recognized as Revenue that month.
    Included in Actual Revenues, Realized Commitment metrics, and also the Recurring versions of these metrics.
    Excluded from Net and Gross Activated Recurring Revenue Estimate."
    group_label: "Actual Revenue"
    drill_fields: [detail*]
  }

  measure: sum_net_realized_commitment {
    type: sum
    sql: ${net_realized_commitment} ;;
    value_format_name: usd_0
    description: "Reported Revenues for Primary Products only."
    group_label: "Total Realization"
    drill_fields: [detail*]
  }

  measure: sum_gross_realized_commitment {
    type: sum
    sql: ${gross_realized_commitment} ;;
    value_format_name: usd_0
    description: "Net Realized Commitment capped at Committed Revenue."
    group_label: "Total Realization"
    drill_fields: [detail*]
  }

  measure: sum_under_realized_commitment {
    type: sum
    sql: ${under_realized_commitment} ;;
    value_format_name: usd_0
    description: "Committed Revenue minus Gross Realized Commitment."
    group_label: "Total Realization"
    drill_fields: [detail*]
  }

  measure: sum_over_realized_commitment {
    type: sum
    sql: ${over_realized_commitment} ;;
    value_format_name: usd_0
    description: "If Net Realized Commitment is greater than Committed Revenue, then it is Net Realized Commitment minus Committed Revenue."
    group_label: "Total Realization"
    drill_fields: [detail*]
  }

  measure: sum_committed_no_comparison {
    type: sum
    sql: ${committed_no_comparison} ;;
    value_format_name: usd_0
    label: "Sum Committed Revenue With No Comparison"
    description: "Committed Revenue that does not have a Net Realized Commitment comparison."
    group_label: "Total Realization"
    drill_fields: [detail*]
  }

  measure: sum_net_realized_recurring_commitment {
    type: sum
    sql: ${net_realized_recurring_commitment} ;;
    value_format_name: usd_0
    description: "Reported Recurring Revenues for Primary Products only."
    group_label: "Recurring Realization"
    drill_fields: [detail*]
  }

  measure: sum_gross_realized_recurring_commitment {
    type: sum
    sql: ${gross_realized_recurring_commitment} ;;
    value_format_name: usd_0
    description: "Net Realized Recurring Commitment capped at Committed Recurring Revenue."
    group_label: "Recurring Realization"
    drill_fields: [detail*]
  }

  measure: sum_under_realized_recurring_commitment {
    type: sum
    sql: ${under_realized_recurring_commitment} ;;
    value_format_name: usd_0
    description: "Committed Recurring Revenue minus Gross Realized Recurring Commitment."
    group_label: "Recurring Realization"
    drill_fields: [detail*]
  }

  measure: sum_over_realized_recurring_commitment {
    type: sum
    sql: ${over_realized_recurring_commitment} ;;
    value_format_name: usd_0
    description: "If Net Realized Recurring Commitment is greater than Committed Recurring Revenue, then it is Net Realized Recurring Commitment minus Committed Recurring Revenue."
    group_label: "Recurring Realization"
    drill_fields: [detail*]
  }

  measure: sum_recurring_committed_no_comparison {
    type: sum
    sql: ${recurring_committed_no_comparison} ;;
    value_format_name: usd_0
    label: "Sum Committed Recurring Revenue With No Comparison"
    description: "Committed Recurring Revenue that does not have a Net Realized Recurring Commitment comparison."
    group_label: "Recurring Realization"
    drill_fields: [detail*]
  }

  measure: sum_net_activated_recurring_revenue_estimate {
    type: sum
    sql: ${net_activated_recurring_revenue_estimate} ;;
    value_format_name: usd_0
    description: "The actual or estimated recurring revenue realized.
    For past completed months, it is equal to Net Realized Recurring Commitment excluding Unrealized Commitment Fees in that month.
    For the current and future months, use the amount from the latest completed month (making this an estimate).
    The exact month of comparison is activated_comparison_month."
    group_label: "Activatable Recurring Revenue"
    drill_fields: [detail*]
  }

  measure: sum_gross_activated_recurring_revenue_estimate {
    type: sum
    sql: ${gross_activated_recurring_revenue_estimate} ;;
    value_format_name: usd_0
    description: "Same logic used in net_activated_recurring_revenue_estimate, but is capped at Committed Recurring Revenue."
    group_label: "Activatable Recurring Revenue"
    drill_fields: [detail*]
  }

  measure: sum_activatable_recurring_revenue {
    type: sum
    sql: ${activatable_recurring_revenue} ;;
    value_format_name: usd_0
    description: "Estimates the amount of Committed Recurring Revenue that can be converted into client spending, which the client is not yet spending today.
    Difference between committed_recurring_revenue and gross_activated_recurring_revenue_estimate.
    Can't be a negative amount."
    group_label: "Activatable Recurring Revenue"
    drill_fields: [detail*]
  }

  measure: sum_consumed_dbc_credits {
    type: sum
    sql: ${consumed_dbc_credits} ;;
    value_format_name: usd_0
    description: "Total consumed DBC credits, calculated from invoices and transactions."
    drill_fields: [detail*]
  }


#}

}
