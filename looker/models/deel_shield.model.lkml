connection: "snowflake_analytics"

# Source schema includes

#include: "../views/dbt_deel_shield/*/*.view.lkml"

include: "/looker/views/connectivity/growth/*/*fact_contract_compliance_statuses.view.lkml"
include: "/looker/views/contracts/shield/*/*misclassification_assessments.view.lkml"
include: "/looker/views/contracts/shield/*/*misclassification_signals.view.lkml"
include: "/looker/views/contracts/shield/*/*shield_approvals.view.lkml"
include: "/looker/views/contracts/shield/base/cor_mutual_termination_agreements.view.lkml"
include: "/looker/views/contracts/shield/base/shield_au_taxes_hourly_reports.view.lkml"
include: "/looker/views/contracts/shield/base/tax_data.view.lkml"
include: "/looker/views/core/invoices/base/dim_payment_statements.view.lkml"
include: "/looker/views/core/invoices/base/dim_child_invoices.view.lkml"


# Specific other schemas includes, order alphabetically

include: "/looker/views/connectivity/growth/*/*fact_contract_compliance_statuses.view.lkml"
include: "/looker/views/core/*/*dim_organization.view.lkml"
include: "/looker/views/core/invoices/base/fact_invoices.view.lkml"
include: "/looker/views/core/invoices/base/fact_hourly_report.view.lkml"
include: "/looker/views/core/base/dim_contracts.view.lkml"

################
#---EXPLORES---#
################

access_grant: can_access_pii_data {
  user_attribute: can_access_pii_data
  allowed_values: ["yes"]
}


explore: misclassification_assessments {
  view_label: "» Misclassification Assessments"
  join: dim_organization {
    view_label: "Organizations"
    type: left_outer
    relationship: one_to_one
    fields: [dim_organization.organization_id,dim_organization.account_name,dim_organization.account_owner,dim_organization.account_owner_email,dim_organization.company_name,dim_organization.csm,dim_organization.admin_org_link]
    sql_on: ${dim_organization.organization_id} = ${misclassification_assessments.organization_id} ;;
  }
}

explore: contract_compliance_statuses {
  view_label: "» Contract Compliance Statuses"
  from: fact_contract_compliance_statuses
  join: dim_organization {
    view_label: "Organizations"
    type: left_outer
    relationship: one_to_one
    sql_on: ${contract_compliance_statuses.organization_id} = ${dim_organization.organization_id} ;;
  }
}

explore: misclassification_signals {
  view_label: "» Misclassification Signals"
}

explore: tax_data {
  label:  "Shield AU Tax Data"
  view_label: "» Shield AU Tax Data"
}

explore: shield_approvals {
  view_label: "» Shield Approvals"
}

explore: shield_au_taxes_hourly_reports {
  label:  "Shield AU Taxes Hourly Reports"
  view_label: "» Shield AU Taxes Hourly Reports"
  join: fact_hourly_report {
    view_label: "Hourly Report"
    type: left_outer
    relationship: one_to_one
    sql_on: ${shield_au_taxes_hourly_reports.hourly_report_id} = ${fact_hourly_report.hourly_report_id} ;;
    fields: []
  }
  join: fact_invoices {
    from: dim_child_invoices
    view_label: "Invoices"
    type: left_outer
    relationship: one_to_one
    sql_on: ${fact_hourly_report.invoice_id} = ${fact_invoices.invoice_id} ;;
    fields: [due_date,paid_date,currency,issued_date,issued_month,status]
  }
  join: dim_contracts {
    view_label: "COR Contracts"
    type: left_outer
    relationship: many_to_one
    sql_on: ${fact_hourly_report.shield_source_contract_id} = ${dim_contracts.contract_id} ;;
    fields: [contract_oid,contract_type_group,state,organization_id,company_name,worker_email,worker_name]
  }
}

explore: cor_mutual_termination_agreements {
  view_label: "» COR Mutual Termination Agreements"


}
