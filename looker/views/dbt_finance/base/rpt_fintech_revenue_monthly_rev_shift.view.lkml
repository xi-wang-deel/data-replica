view: rpt_fintech_revenue_monthly_rev_shift {
  sql_table_name:
   -- if dev -- dev_analytics.rpt_finance.rpt_fintech_revenue_monthly_rev_shift
   -- if prod -- analytics.rpt_finance.rpt_fintech_revenue_monthly_rev_shift
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HENRIQUE_MIYAMOTO' ;;
## Created date:09/18/24;;
## Updated date:09/18/24;;
## Description:'
        # This reporting model aggregates the FX Spread Fintech revenue (MoM) change per organization_id and contract aggregation
        # It explains the variation in GMV and FX Spread revenue shifts when the invoice issued month (issued_at_month) differs from the payment month (paid_at_month)';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: unique_key {
    type: string
    primary_key: yes
    group_label: " IDs"
    sql: ${TABLE}.unique_key ;;
    description: ""
  }

  dimension: organization_id {
    type: string
    group_label: " IDs"
    sql: ${TABLE}.organization_id ;;
    description: "The id of each organization in the Deel platform"
  }

  dimension: type {
    type: string
    sql: ${TABLE}.type ;;
    description: "Type of the organization. Currently we have individual, company or null"
  }

  dimension: month_diff {
    type: number
    group_label: " Month Diff"
    sql: ${TABLE}.month_diff ;;
    description: "Difference between invoice issued_month and paid_month"
  }

  dimension: organization_revenue_type {
    type: string
    sql: ${TABLE}.organization_revenue_type ;;
    description: "Churn, new org or normal"
  }

  dimension: contract_aggregation {
    type: string
    sql: ${TABLE}.contract_aggregation ;;
    description: "Definition from revenue: EOR, IC, GP or Others"
  }

  dimension: revenue_shift_type {
    type: string
    sql: ${TABLE}.revenue_shift_type ;;
    description: "Issued and paid in current month, Revenue shift or Not paid invoice"
  }

  dimension: revenue_shift_subtype {
    type: string
    sql: ${TABLE}.revenue_shift_subtype ;;
    description: "More granularity when invoice is revenue shift: Revenue shift 1 month, Revenue shift more than 1 month, Revenue shift paid before issue date"
  }

  dimension: amount_usd {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.amount_usd ;;
    description: "amount of the invoice pay-in in USD"
  }

  dimension: fx_payin_spread_usd {
    type: number
    value_format_name: decimal_2
    sql: ${TABLE}.fx_payin_spread_usd ;;

    description: "Revenue stream id 16 realized by deel, in USD (converted at the moment the payin is processed by Deel)"
  }

  dimension_group: ref {
    type: time
    timeframes: [
      raw,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.month ;;
    description: "Invoice issued_at or paid_at, depending on type dimension (issued or paid)"
  }

#}

}
