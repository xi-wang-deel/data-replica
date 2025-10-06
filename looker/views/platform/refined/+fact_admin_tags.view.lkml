include: "../base/fact_admin_tags.view.lkml"

view: +fact_admin_tags {

##################
#---VIEW ADMIN---#
##################

## Owner: Luiz Brito
## Created date: 2025-09-11
## Updated date: 2025-09-11
## Description: Custom metrics for admin tags


##################
#---PARAMETERS---#
##################

#{
#}

############
#---SETS---#
############

#{

  set: drill_details {
    fields: [
      organization_id,
      organization_name
    ]
  }
#}

#################
#--- MEASURES ---#
#################

#{

  measure: count_organizations {
    type: count_distinct
    sql: ${organization_id};;
    drill_fields: [drill_details*]
    description: "The number of organizations with the admin tag"
    value_format_name: decimal_0
  }

  measure: count_contracts {
    type: count_distinct
    sql: ${contract_id};;
    drill_fields: [drill_details*]
    description: "The number of contracts with the admin tag"
    value_format_name: decimal_0
  }

  measure: count_profiles {
    type: count_distinct
    sql: ${profile_id};;
    drill_fields: [drill_details*]
    description: "The number of profiles with the admin tag"
    value_format_name: decimal_0
  }
}
