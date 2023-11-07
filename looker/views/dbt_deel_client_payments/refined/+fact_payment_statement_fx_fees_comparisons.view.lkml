include: "/looker/views/dbt_deel_client_payments/base/fact_payment_statement_fx_fees_comparisons.view.lkml"
view: +fact_payment_statement_fx_fees_comparisons {


  measure: projected_revenue_wo_dynamic_fees_in_usd {
    label: "Projected Revenue W/o Dynamic Fees in USD"
    hidden: no
    type: sum
    sql: ${standard_exchange_fee}/${revenues.fx_rate};;
    value_format_name: usd_0
    drill_fields: [detail*]
    description: "Projected revenue without additional dynamic fees for certain segments of clients"
  }

  measure: additional_revenue_in_usd {
    label: "Additional Dynamic Fees Revenue in USD"
    hidden: no
    type: number
    sql: ${revenues.revenue_in_usd} - ${projected_revenue_wo_dynamic_fees_in_usd} ;;
    value_format_name: usd_0
    drill_fields: [detail*]
    description: "Difference between projected revenue without additional dynamic fees and actual revenue"
  }

}
