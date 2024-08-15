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
## Description: For each expected revenue by primary product, compares revenue actuals each month.;;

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

  dimension: expected_primary_recurring_quantity {
    hidden: yes
    type: string
    sql: ${TABLE}.expected_primary_recurring_quantity ;;
    description: ""
  }

  dimension: count_primary_products_this_month {
    hidden: yes
    type: number
    sql: ${TABLE}.count_primary_products_this_month ;;
    description: ""
  }

  dimension: revenue_actuals {
    hidden: yes
    type: string
    sql: ${TABLE}.revenue_actuals ;;
    description: "Reported Revenue for Primary Products only."
  }

  dimension: realized_revenue {
    hidden: yes
    type: string
    sql: ${TABLE}.realized_revenue ;;
    description: "Revenue Actuals capped at Expected Revenue."
  }

  dimension: under_realized_revenue {
    hidden: yes
    type: string
    sql: ${TABLE}.under_realized_revenue ;;
    description: "Expected Revenue minus Realized Revenue."
  }

  dimension: over_realized_revenue {
    hidden: yes
    type: string
    sql: ${TABLE}.over_realized_revenue ;;
    description: "If Revenue Actual is greater than Expected Revenue, then it’s Revenue Actuals minus Expected Revenue."
  }

  dimension: expected_revenue_with_no_comparison {
    hidden: yes
    type: string
    sql: ${TABLE}.expected_no_comparison ;;
    description: "Expected Revenue that does not have a Revenue Actuals comparison."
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
    sql: ${expected_one_time_revenue} ;;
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

  measure: sum_revenue_actuals {
    type: sum
    sql: ${revenue_actuals} ;;
    value_format_name: usd_0
    description: "Reported Revenue for Primary Products only."
  }

  measure: sum_realized_revenue {
    type: sum
    sql: ${realized_revenue} ;;
    value_format_name: usd_0
    description: "Revenue Actuals capped at Expected Revenue."
  }

  measure: sum_under_realized_revenue {
    type: sum
    sql: ${under_realized_revenue} ;;
    value_format_name: usd_0
    description: "Expected Revenue minus Realized Revenue."
  }

  measure: sum_over_realized_revenue {
    type: sum
    sql: ${over_realized_revenue} ;;
    value_format_name: usd_0
    description: "If Revenue Actual is greater than Expected Revenue, then it’s Revenue Actuals minus Expected Revenue."
  }

  measure: sum_expected_revenues_with_no_comparison {
    type: sum
    sql: ${expected_revenue_with_no_comparison} ;;
    value_format_name: usd_0
    description: "Expected Revenue that does not have a Revenue Actuals comparison."
  }

#}

}
