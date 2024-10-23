connection: "snowflake_analytics"

# Standard includes
include: "../views/dbt/*.view.lkml"
include: "../views/dbt_postgres_rds/*.view.lkml"
# Specific includes, order alphabetically
include: "../views/dbt_deel_shield/*.view.lkml"
include: "../views/dbt_deel_shield/base/*.view.lkml"
include: "../views/dbt_deel_shield/refined/*.view.lkml"



################
#---EXPLORES---#
################


explore: shield_contracts {
  label: "Shield Contracts"
  view_label: "» Shield Contracts"

  join: deel_wav_review_requests {
    view_label: "Wav Review Requests"
    type: left_outer
    relationship: one_to_one
    sql_on: ${shield_contracts.contract_id} = ${deel_wav_review_requests.contract_id} ;;
    }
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

explore: shield_approvals {
  view_label: "» Shield Approvals"
}
