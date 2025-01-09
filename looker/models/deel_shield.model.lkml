connection: "snowflake_analytics"

# Source schema includes

#include: "../views/dbt_deel_shield/*/*.view.lkml"

# Specific other schemas includes, order alphabetically

include: "../views/dbt_deel_shield/base/cor_mutual_termination_agreements.view.lkml"
include: "../views/dbt_deel_shield/base/fact_contract_compliance_statuses.view.lkml"
include: "../views/dbt_deel_shield/base/misclassification_assessments.view.lkml"
include: "../views/dbt_deel_shield/base/misclassification_signals.view.lkml"
include: "../views/dbt_deel_shield/base/shield_approvals.view.lkml"
include: "../views/dbt_deel_shield/refined/+fact_contract_compliance_statuses.view.lkml"
include: "../views/dbt_deel_shield/refined/+misclassification_assessments.view.lkml"
include: "../views/dbt_deel_shield/refined/+misclassification_signals.view.lkml"
include: "../views/dbt_postgres_rds/dim_organization.view.lkml"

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

explore: shield_approvals {
  view_label: "» Shield Approvals"
}

explore: cor_mutual_termination_agreements {
  view_label: "» COR Mutual Termination Agreements"
}
