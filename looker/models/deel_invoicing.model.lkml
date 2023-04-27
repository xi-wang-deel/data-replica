connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_deel_invoicing/*.view.lkml"
include: "../views/dbt_payments_sorted/*.view.lkml"


################
#---EXPLORES---#
################


explore: deel_invoicing_line_item {
  label: "External Invoicing"
  view_label: "Invoice Line Item"
  join:  deel_invoicing_invoice{
    view_label: "Invoice"
    type: left_outer
    relationship: many_to_one
    sql_on: ${deel_invoicing_invoice.invoice_id} = ${deel_invoicing_line_item.invoice_id} ;;
  }

  join: sorted_business {
    view_label: "Business"
    type: left_outer
    relationship: many_to_one
    sql_on: ${deel_invoicing_invoice.issuer_id} = ${sorted_business.business_id} ;;
  }

  join: sorted_auth_user {
    view_label: "Auth User"
    type: left_outer
    relationship: many_to_one
    sql_on: ${sorted_business.owning_user_id} = ${sorted_auth_user.auth_user_id} ;;
  }
}
