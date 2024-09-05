include: "/looker/views/dbt_finance/base/rpt_fintech_revenue_monthly_rev_stream_diff.view.lkml"
view: +rpt_fintech_revenue_monthly_rev_stream_diff {


##################
#---VIEW ADMIN---#
##################

## Owner: Henrique Akio
## Created date:09/04/24;;
## Updated date:09/04/24;;


##################
#---PARAMETERS---#
##################

#{
  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }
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
  dimension: month_filter {
    type: string
    sql: substr(${ref_month}, 0, 7) ;;
  }
#}

#################
#--- MEASURES ---#
#################

#{
  measure: total_fintech_revenue_usd {
    type: sum
    group_label: " Month Revenue Stream USD"
    value_format_name: currency_value_format
    sql: ${fintech_revenue_usd} ;;
    description: "Reference month fintech revenue in USD, revenue_category = 'Fintech invoice'"
  }

  measure: total_provider_variable_usd {
    type: sum
    group_label: " Month Revenue Stream USD"
    value_format_name: currency_value_format
    sql: ${provider_variable_usd} ;;
    description: "Reference month provider variable revenue"
  }

  measure: total_fx_spread_usd {
    type: sum
    group_label: " Month Revenue Stream USD"
    value_format_name: currency_value_format
    sql: ${fx_spread_usd} ;;
    description: "Reference month FX spread revenue"
  }

  measure: total_provider_fixed_usd {
    type: sum
    group_label: " Month Revenue Stream USD"
    value_format_name: currency_value_format
    sql: ${provider_fixed_usd} ;;
    description: "Reference month provider fixed revenue"
  }

  measure: total_not_paid_invoices_usd {
    type: sum
    group_label: " Month Revenue Stream USD"
    value_format_name: currency_value_format
    sql: ${not_paid_invoices_usd} ;;
    description: "Reference month not paid invoices revenue"
  }

  measure: total_late_payment_fee_usd {
    type: sum
    group_label: " Month Revenue Stream USD"
    value_format_name: currency_value_format
    sql: ${late_payment_fee_usd} ;;
    description: "Reference month late payment fee revenue"
  }

  measure: total_refund_usd {
    type: sum
    group_label: " Month Revenue Stream USD"
    value_format_name: currency_value_format
    sql: ${refund_usd} ;;
    description: "Reference month invoice refund revenue"
  }

  measure: total_previous_fintech_revenue_usd {
    type: sum
    group_label: " Previous Month Revenue Stream USD"
    value_format_name: currency_value_format
    sql: ${previous_fintech_revenue_usd} ;;
    description: "Previous month fintech revenue in USD, revenue_category = 'Fintech invoice'"
  }

  measure: total_previous_provider_variable_usd {
    type: sum
    group_label: " Previous Month Revenue Stream USD"
    value_format_name: currency_value_format
    sql: ${previous_provider_variable_usd} ;;
    description: "Previous month provider variable revenue usd"
  }

  measure: total_previous_fx_spread_usd {
    type: sum
    group_label: " Previous Month Revenue Stream USD"
    value_format_name: currency_value_format
    sql: ${previous_fx_spread_usd} ;;
    description: "Previous month FX spread (%)"
  }

  measure: total_previous_provider_fixed_usd {
    type: sum
    group_label: " Previous Month Revenue Stream USD"
    value_format_name: currency_value_format
    sql: ${previous_provider_fixed_usd} ;;
    description: "Previous month provider fixed revenue usd"
  }

  measure: total_previous_not_paid_invoices_usd {
    type: sum
    group_label: " Previous Month Revenue Stream USD"
    value_format_name: currency_value_format
    sql: ${previous_not_paid_invoices_usd} ;;
    description: "Previous month not paid invoices revenue in USD"
  }

  measure: total_previous_late_payment_fee_usd {
    type: sum
    group_label: " Previous Month Revenue Stream USD"
    value_format_name: currency_value_format
    sql: ${previous_late_payment_fee_usd} ;;
    description: "Previous month Late payment fee in USD"
  }

  measure: total_previous_refund_usd {
    type: sum
    group_label: " Previous Month Revenue Stream USD"
    value_format_name: currency_value_format
    sql: ${previous_refund_usd} ;;
    description: "Previous month refund invoices revenue"
  }

  measure: total_impact_provider_variable_usd {
    type: sum
    group_label: " Revenue Impact USD"
    value_format: "[>=1000]+$#,##0,\K;[<-999]$#,##0,\K"
    sql: ${impact_provider_variable_usd} ;;
    description: "The difference between the reference provider variable revenue and the previous month provider variable revenue"
  }

  measure: total_impact_fx_spread_usd {
    type: sum
    group_label: " Revenue Impact USD"
    value_format: "[>=1000]+$#,##0,\K;[<-999]$#,##0,\K"
    sql: ${impact_fx_spread_usd} ;;
    description: "The difference between the reference month FX spread revenue and the previous month FX spread revenue"
  }

  measure: total_impact_provider_fixed_usd {
    type: sum
    group_label: " Revenue Impact USD"
    value_format: "[>=1000]+$#,##0,\K;[<-999]$#,##0,\K"
    sql: ${impact_provider_fixed_usd} ;;
    description: "The difference between the reference provider fixed revenue and the previous month provider fixed revenue"
  }

  measure: total_impact_not_paid_invoices_usd {
    type: sum
    group_label: " Revenue Impact USD"
    value_format: "[>=1000]+$#,##0,\K;[<-999]$#,##0,\K"
    sql: ${impact_not_paid_invoices_usd} ;;
    description: "The difference between the reference not paid invoices revenue and the previous month not paid invoices revenue"
  }

  measure: total_impact_refund_usd {
    type: sum
    group_label: " Revenue Impact USD"
    value_format: "[>=1000]+$#,##0,\K;[<-999]$#,##0,\K"
    sql: ${impact_refund_usd} ;;
    description: "The difference between the reference refund invoices revenue and the previous month refund invoices revenue"
  }

  measure: total_impact_late_payment_fee_usd {
    type: sum
    group_label: " Revenue Impact USD"
    value_format: "[>=1000]+$#,##0,\K;[<-999]$#,##0,\K"
    sql: ${impact_late_payment_fee_usd} ;;
    description: "The difference between the reference month late payment fee revenue and the previous month late payment fee revenue"
  }

  measure: total_rev_stream_residual_usd {
    type: sum
    group_label: " Revenue Impact USD"
    value_format_name: currency_value_format
    sql: ${rev_stream_residual_usd} ;;
    description: "Difference between the fintech revenue and the revenue streams"
  }

  measure: total_gmv_usd {
    type: sum
    group_label: " FX Month USD"
    value_format_name: currency_value_format
    sql: ${gmv_usd} ;;
    description: "Reference month invoice GMV"
  }

  measure: total_fx_gmv_usd {
    type: sum
    group_label: " FX Month USD"
    value_format_name: currency_value_format
    sql: ${fx_gmv_usd} ;;
    description: "Reference month FX GMV USD"
  }

  measure: ratio_fx_gmv {
    type: number
    group_label: " FX Month USD"
    value_format_name: percent_2
    sql: ${total_fx_gmv_usd} / ${total_gmv_usd};;
    description: "Reference month ratio between GMV and FX GMV"
  }

  measure: ratio_fx_revenue_fx_gmv {
    type: number
    group_label: " FX Month USD"
    value_format_name: percent_2
    sql: ${total_fx_spread_usd} / ${total_fx_gmv_usd} ;;
    description: "Reference month ratio between FX GMV and FX revenue"
  }

  measure: total_previous_gmv_usd {
    type: sum
    group_label: " FX Previous Month USD"
    value_format_name: currency_value_format
    sql: ${previous_gmv_usd} ;;
    description: "Previous month GMV (sum of invoice payment amount in USD)"
  }

  measure: total_previous_fx_gmv_usd {
    type: sum
    group_label: " FX Previous Month USD"
    value_format_name: currency_value_format
    sql: ${previous_fx_gmv_usd} ;;
    description: "Previous month FX GMV in USD"
  }

  measure: total_revenue_diff_usd {
    type: sum
    group_label: " FX Impact USD"
    value_format: "[>=1000]+$#,##0,\K;[<-999]$#,##0,\K"
    sql: ${revenue_diff_usd} ;;
    description: "Difference of the reference month and last month fintech revenue in USD"
  }

  measure: total_hypothetical_gmv_usd {
    type: sum
    group_label: " FX Month USD"
    value_format_name: currency_value_format
    sql: ${hypothetical_gmv_usd} ;;
    description: "Is the GMV this month would have had if it had the same ratios as last month (previous_ratio_fx_gmv_usd * previous_ratio_fx_revenue_fx_gmv_usd,)"
  }

  measure: total_fx_impact_gmv_usd {
    type: sum
    group_label: " FX Impact USD"
    value_format: "[>=1000]+$#,##0,\K;[<-999]$#,##0,\K"
    sql: ${fx_impact_gmv_usd} ;;
    description: "USD impact in the pay-in FX spread revenue due to the difference in invoice GMV"
  }

  measure: total_fx_impact_fx_gmv_usd {
    type: sum
    group_label: " FX Impact USD"
    value_format: "[>=1000]+$#,##0,\K;[<-999]$#,##0,\K"
    sql: ${fx_impact_fx_gmv_usd} ;;
    description: "USD impact in the pay-in FX spread revenue due to the difference in invoice FX GMV"
  }

  measure: total_fx_impact_fx_revenue_usd {
    type: sum
    group_label: " FX Impact USD"
    value_format: "[>=1000]+$#,##0,\K;[<-999]$#,##0,\K"
    sql: ${fx_impact_fx_revenue_usd} ;;
    description: "USD impact in the pay-in FX spread revenue due to the difference in FX spread ratio"
  }

  measure: total_fx_residual_usd {
    type: sum
    group_label: " FX Impact USD"
    value_format_name: currency_value_format
    sql: ${fx_residual_usd} ;;
    description: "The FX impact is calculated using the proportion of GMV, FX GMV and FX Spread.
    This calculation will not match 100% of the difference, the residual is this difference.
    In the future we might use the proportion to force the calculation to result in the same amount,
    but first we'll validate the numbers and check if everything is consistent"
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
