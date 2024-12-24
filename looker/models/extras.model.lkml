connection: "snowflake_analytics"

# Source schema includes
# include: "../views/dbt_deel_extra/*/*.view.lkml"

# Specific other schemas includes, order alphabetically
include: "../views/dbt_deel_extra/base/ic_health_insurance.view.lkml"
include: "../views/dbt_contracts/base/dim_contracts.view.lkml"



################
#---EXPLORES---#
################


explore: ic_health_insurance {
  label: "IC Health Insurance"
  view_label: "» IC Health Insurance"
  join: dim_contracts {
    view_label: "Contracts"
    type: left_outer
    relationship: many_to_one
    fields: [dim_contracts.contract_type_group,dim_contracts.is_shielded, dim_contracts.company_name]
    sql_on: ${ic_health_insurance.contract_id} = ${dim_contracts.contract_id} ;;
  }
}
