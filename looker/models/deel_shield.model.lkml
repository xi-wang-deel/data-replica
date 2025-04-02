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


# Specific other schemas includes, order alphabetically

include: "/looker/views/connectivity/growth/*/*fact_contract_compliance_statuses.view.lkml"
include: "/looker/views/core/*/*dim_organization.view.lkml"

################
#---EXPLORES---#
################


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
}

explore: cor_mutual_termination_agreements {
  view_label: "» COR Mutual Termination Agreements"
}
