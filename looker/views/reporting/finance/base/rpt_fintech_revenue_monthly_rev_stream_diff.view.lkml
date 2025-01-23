view: rpt_fintech_revenue_monthly_rev_stream_diff {
  sql_table_name:
   -- if dev -- dev_analytics.rpt_finance.rpt_fintech_revenue_monthly_rev_stream_diff
   -- if prod -- analytics.rpt_finance.rpt_fintech_revenue_monthly_rev_stream_diff
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:09/04/24;;
## Updated date:09/04/24;;
## Description:'';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: fintech_revenue_usd {
    type: number
    group_label: " Month Revenue Stream USD"
    value_format_name: decimal_2
    sql: ${TABLE}.fintech_revenue_usd ;;
    description: "Reference month fintech revenue in USD, revenue_category = 'Fintech invoice'"
  }

  dimension: provider_variable_usd {
    type: number
    group_label: " Month Revenue Stream USD"
    value_format_name: decimal_2
    sql: ${TABLE}.provider_variable_usd ;;
    description: "Reference month provider variable revenue"
  }

  dimension: fx_spread_usd {
    type: number
    group_label: " Month Revenue Stream USD"
    value_format_name: decimal_2
    sql: ${TABLE}.fx_spread_usd ;;
    description: "Reference month FX spread revenue"
  }

  dimension: provider_fixed_usd {
    type: number
    group_label: " Month Revenue Stream USD"
    value_format_name: decimal_2
    sql: ${TABLE}.provider_fixed_usd ;;
    description: "Reference month provider fixed revenue"
  }

  dimension: not_paid_invoices_usd {
    type: number
    group_label: " Month Revenue Stream USD"
    value_format_name: decimal_2
    sql: ${TABLE}.not_paid_invoices_usd ;;
    description: "Reference month not paid invoices revenue"
  }

  dimension: late_payment_fee_usd {
    type: number
    group_label: " Month Revenue Stream USD"
    value_format_name: decimal_2
    sql: ${TABLE}.late_payment_fee_usd ;;
    description: "Reference month late payment fee revenue"
  }

  dimension: refund_usd {
    type: number
    group_label: " Month Revenue Stream USD"
    value_format_name: decimal_2
    sql: ${TABLE}.refund_usd ;;
    description: "Reference month invoice refund revenue"
  }

  dimension: previous_fintech_revenue_usd {
    type: number
    group_label: " Previous Month Revenue Stream USD"
    value_format_name: decimal_2
    sql: ${TABLE}.previous_fintech_revenue_usd ;;
    description: "Previous month fintech revenue in USD, revenue_category = 'Fintech invoice'"
  }

  dimension: previous_provider_variable_usd {
    type: number
    group_label: " Previous Month Revenue Stream USD"
    value_format_name: decimal_2
    sql: ${TABLE}.previous_provider_variable_usd ;;
    description: "Previous month provider variable revenue usd"
  }

  dimension: previous_fx_spread_usd {
    type: number
    group_label: " Previous Month Revenue Stream USD"
    value_format_name: decimal_2
    sql: ${TABLE}.previous_fx_spread_usd ;;
    description: "Previous month FX spread (%)"
  }

  dimension: previous_provider_fixed_usd {
    type: number
    group_label: " Previous Month Revenue Stream USD"
    value_format_name: decimal_2
    sql: ${TABLE}.previous_provider_fixed_usd ;;
    description: "Previous month provider fixed revenue usd"
  }

  dimension: previous_not_paid_invoices_usd {
    type: number
    group_label: " Previous Month Revenue Stream USD"
    value_format_name: decimal_2
    sql: ${TABLE}.previous_not_paid_invoices_usd ;;
    description: "Previous month not paid invoices revenue in USD"
  }

  dimension: previous_late_payment_fee_usd {
    type: number
    group_label: " Previous Month Revenue Stream USD"
    value_format_name: decimal_2
    sql: ${TABLE}.previous_late_payment_fee_usd ;;
    description: "Previous month Late payment fee in USD"
  }

  dimension: previous_refund_usd {
    type: number
    group_label: " Previous Month Revenue Stream USD"
    value_format_name: decimal_2
    sql: ${TABLE}.previous_refund_usd ;;
    description: "Previous month refund invoices revenue"
  }

  dimension: impact_provider_variable_usd {
    type: number
    group_label: " Revenue Impact USD"
    value_format_name: decimal_2
    sql: ${TABLE}.impact_provider_variable_usd ;;
    description: "The difference between the reference provider variable revenue and the previous month provider variable revenue"
  }

  dimension: impact_fx_spread_usd {
    type: number
    group_label: " Revenue Impact USD"
    value_format_name: decimal_2
    sql: ${TABLE}.impact_fx_spread_usd ;;
    description: "The difference between the reference month FX spread revenue and the previous month FX spread revenue"
  }

  dimension: impact_provider_fixed_usd {
    type: number
    group_label: " Revenue Impact USD"
    value_format_name: decimal_2
    sql: ${TABLE}.impact_provider_fixed_usd ;;
    description: "The difference between the reference provider fixed revenue and the previous month provider fixed revenue"
  }

  dimension: impact_not_paid_invoices_usd {
    type: number
    group_label: " Revenue Impact USD"
    value_format_name: decimal_2
    sql: ${TABLE}.impact_not_paid_invoices_usd ;;
    description: "The difference between the reference not paid invoices revenue and the previous month not paid invoices revenue"
  }

  dimension: impact_refund_usd {
    type: number
    group_label: " Revenue Impact USD"
    value_format_name: decimal_2
    sql: ${TABLE}.impact_refund_usd ;;
    description: "The difference between the reference refund invoices revenue and the previous month refund invoices revenue"
  }

  dimension: impact_late_payment_fee_usd {
    type: number
    group_label: " Revenue Impact USD"
    value_format_name: decimal_2
    sql: ${TABLE}.impact_late_payment_fee_usd ;;
    description: "The difference between the reference month late payment fee revenue and the previous month late payment fee revenue"
  }

  dimension: rev_stream_residual_usd {
    type: number
    group_label: " Revenue Impact USD"
    value_format_name: decimal_2
    sql: ${TABLE}.rev_stream_residual_usd ;;
    description: "Difference between the fintech revenue and the revenue streams"
  }

  dimension: gmv_usd {
    type: number
    group_label: " FX Month USD"
    value_format_name: decimal_2
    sql: ${TABLE}.gmv_usd ;;
    description: "Reference month invoice GMV"
  }

  dimension: fx_gmv_usd {
    type: number
    group_label: " FX Month USD"
    value_format_name: decimal_2
    sql: ${TABLE}.fx_gmv_usd ;;
    description: "Reference month FX GMV USD"
  }

  dimension: ratio_fx_gmv_usd {
    type: number
    group_label: " FX Month USD"
    value_format_name: decimal_2
    sql: ${TABLE}.ratio_fx_gmv_usd ;;
    description: "Reference month ratio between GMV and FX GMV"
  }

  dimension: ratio_fx_revenue_fx_gmv_usd {
    type: number
    group_label: " FX Month USD"
    value_format_name: decimal_2
    sql: ${TABLE}.ratio_fx_revenue_fx_gmv_usd ;;
    description: "Reference month ratio between FX GMV and FX revenue"
  }

  dimension: previous_gmv_usd {
    type: number
    group_label: " FX Previous Month USD"
    value_format_name: decimal_2
    sql: ${TABLE}.previous_gmv_usd ;;
    description: "Previous month GMV (sum of invoice payment amount in USD)"
  }

  dimension: previous_fx_gmv_usd {
    type: number
    group_label: " FX Previous Month USD"
    value_format_name: decimal_2
    sql: ${TABLE}.previous_fx_gmv_usd ;;
    description: "Previous month FX GMV in USD"
  }

  dimension: previous_ratio_fx_gmv_usd {
    type: number
    group_label: " FX Previous Month USD"
    value_format_name: decimal_2
    sql: ${TABLE}.previous_ratio_fx_gmv_usd ;;
    description: "Previous month ratio between GMV and FX GMV"
  }

  dimension: previous_ratio_fx_revenue_fx_gmv_usd {
    type: number
    group_label: " FX Previous Month USD"
    value_format_name: decimal_2
    sql: ${TABLE}.previous_ratio_fx_revenue_fx_gmv_usd ;;
    description: "Previous month ratio between FX GMV and FX revenue"
  }

  dimension: revenue_diff_usd {
    type: number
    group_label: " FX Impact USD"
    value_format_name: decimal_2
    sql: ${TABLE}.revenue_diff_usd ;;
    description: "Difference of the reference month and last month fintech revenue in USD"
  }

  dimension: hypothetical_gmv_usd {
    type: number
    group_label: " FX Month USD"
    value_format_name: decimal_2
    sql: ${TABLE}.hypothetical_gmv_usd ;;
    description: "Is the GMV this month would have had if it had the same ratios as last month (previous_ratio_fx_gmv_usd * previous_ratio_fx_revenue_fx_gmv_usd,)"
  }

  dimension: fx_impact_gmv_usd {
    type: number
    group_label: " FX Impact USD"
    value_format_name: decimal_2
    sql: ${TABLE}.fx_impact_gmv_usd ;;
    description: "USD impact in the pay-in FX spread revenue due to the difference in invoice GMV"
  }

  dimension: fx_impact_fx_gmv_usd {
    type: number
    group_label: " FX Impact USD"
    value_format_name: decimal_2
    sql: ${TABLE}.fx_impact_fx_gmv_ratio_usd ;;
    description: "USD impact in the pay-in FX spread revenue due to the difference in invoice FX GMV"
  }

  dimension: fx_impact_fx_revenue_usd {
    type: number
    group_label: " FX Impact USD"
    value_format_name: decimal_2
    sql: ${TABLE}.fx_impact_revenue_fx_ratio_usd ;;
    description: "USD impact in the pay-in FX spread revenue due to the difference in FX spread ratio"
  }

  dimension: fx_residual_usd {
    type: number
    group_label: " FX Impact USD"
    value_format_name: decimal_2
    sql: ${TABLE}.fx_residual_usd ;;
    description: "The FX impact is calculated using the proportion of GMV, FX GMV and FX Spread.
This calculation will not match 100% of the difference, the residual is this difference.
In the future we might use the proportion to force the calculation to result in the same amount,
but first we'll validate the numbers and check if everything is consistent"
  }

  dimension_group: ref {
    type: time
    timeframes: [month]
    sql: ${TABLE}.month ;;
    description: "Reference month"
  }

  dimension_group: previous {
    type: time
    timeframes: [month]
    sql: ${TABLE}.previous_month ;;
    description: "Reference month - 1 month.
    (e.g. if reference month: 2024-06; previous month will be 2024-05)"
  }

#}

}
