connection: "snowflake_analytics"

# Specific includes, order alphabetically
include: "../views/dbt_postgres_rds/fact_invoices.view.lkml"
include: "../views/dbt_revenue_service/refined/+fact_revenue_service_parallel_check.view.lkml"
include: "../views/dbt_revenue/dim_revenue_stream.view.lkml"

################
#---EXPLORES---#
################

explore: revenue_service_parallel_check {
  view_name: fact_revenue_service_parallel_check
  view_label: "» Revenue Service Parallel Check"

  join: dim_revenue_stream {
    view_label: "Revenue Stream"
    type:  left_outer
    sql_on: ${fact_revenue_service_parallel_check.revenue_stream_id} = ${dim_revenue_stream.revenue_stream_id} ;;
    relationship: many_to_one
    fields: [revenue_stream_id, revenue_stream, revenue_category, business_unit, new_revenue_type, new_revenue_stream]
  }

  join: fact_invoices {
    view_label: "Invoice Details"
    sql_on: ${fact_revenue_service_parallel_check.invoice_id} = ${fact_invoices.invoice_id} ;;
    relationship: many_to_one
    fields: [fact_invoices.admin_dash_link, organization_id, parent_invoice_id, status, issued_date, paid_date, created_date, amount_usd]
  }
}
