connection: "snowflake_analytics"

# Source schema includes

include: "/looker/views/contracts/extra/base/dim_candidates.view.lkml"
include: "/looker/views/contracts/extra/base/dim_requisitions.view.lkml"
include: "/looker/views/contracts/extra/base/dim_vendors.view.lkml"
include: "/looker/views/contracts/extra/base/ic_health_insurance.view.lkml"

# Specific other schemas includes, order alphabetically
include: "/looker/views/core/base/dim_contracts.view.lkml"
include: "/looker/views/core/refined/+dim_contracts.view.lkml"
include: "/looker/views/core/utilities/base/dim_country.view.lkml"


#####################
#---ACCESS GRANTS---#
#####################

access_grant: can_access_pii_data {
  user_attribute: can_access_pii_data
  allowed_values: [ "yes" ]
}

################
#---EXPLORES---#
################

explore: dim_candidates {
  view_label: "» Candidates"
}

explore: dim_requisitions {
  view_label: "» Requisitions"
}

explore: dim_vendors {
  view_label: "» Vendors"
}

explore: ic_health_insurance {
  label: "IC Health Insurance"
  view_label: "» IC Health Insurance"
  join: dim_contracts {
    view_label: "Contracts"
    type: left_outer
    relationship: many_to_one
    fields: [
      dim_contracts.contract_type_group,
      dim_contracts.is_shielded,
      dim_contracts.company_name,
      dim_contracts.status
      ]
    sql_on: ${ic_health_insurance.contract_id} = ${dim_contracts.contract_id} ;;
  }
  join: dim_country {
    view_label: "Country"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_contracts.worker_residential_country} = ${dim_country.alpha_2} ;;
  }
}
