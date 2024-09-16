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

  dimension: pk {
    primary_key: yes
    hidden: yes
    type: string
    sql:concat(coalesce(${reporting_month}::string,''), '-', ${organization_id}, '-', coalesce(${organization_name}, ''), '-', ${primary_product_code}), ;;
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
