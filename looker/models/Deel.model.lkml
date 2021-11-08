connection: "snowflake_analytics"

include: "../views/DBT_OKRS/*.view.lkml"                # include all views in the views/ folder in this project
include: "../views/DBT_POSTGRES_RDS/*.view.lkml"
include: "../views/DBT_PAYMENTS/*.view.lkml"

explore: fact_invoice_components {
  join: fact_invoice_real {
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_invoice_components.real_invoice_id} = ${fact_invoice_real.invoice_id} ;;
  }
  join: fact_contracts {
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_invoice_components.contract_id} = ${fact_contracts.contract_id} ;;
  }
}

explore: fact_withdrawal {
  join: fact_payments {
    type: left_outer
    relationship: one_to_many
    sql_on: ${fact_withdrawal.transaction_id} = ${fact_payments.client_ref};;
  }
  join: dim_automation_rule {
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_withdrawal.automation_rule_id} = ${dim_automation_rule.automation_rule_id};;
  }
}

explore: fact_screenings {}

explore: fact_poa_verifications {}
