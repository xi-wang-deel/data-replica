connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_eor/*/*.view.lkml"
include: "../views/dbt_eor/*.view.lkml"
include: "../views/dbt_product/core_payroll/*/*.view.lkml"
include: "../views/dbt_deel_public/*.view.lkml"
include: "../views/dbt_postgres_rds/dim_team.view.lkml"


################
#---EXPLORES---#
################

explore: data_changes_management_logs {
}


explore: eor_offcycle_payroll_requests {
  label: "On Demand Payroll Requests"

  join: fact_invoices {
    type: left_outer
    relationship: one_to_one
    sql_on: ${eor_offcycle_payroll_requests.invoice_id} = ${fact_invoices.invoice_id} ;;
    fields: [fact_invoices.invoice_id, fact_invoices.admin_dash_link,  fact_invoices.created_date,
      fact_invoices.issued_date, fact_invoices.issued_week, fact_invoices.issued_month , fact_invoices.issued_quarter, fact_invoices.paid_date]
  }
}

explore: employee_tax_documents {
  label: "Employee Tax Documents"

  join: dim_legal_entity {
    view_label: "Client Legal Entity"
    type: left_outer
    relationship: many_to_one
    sql_on: ${employee_tax_documents.client_legal_entity_id} = ${dim_legal_entity.legal_entity_id} ;;
  }
}
