connection: "snowflake_analytics"


# Source schema includes

include: "/looker/views/ops/admin/*/*.view.lkml"

# Specific other schemas includes, order alphabetically

include: "/looker/views/core/base/*dim_legal_entity.view.lkml"
include: "/looker/views/core/base/*dim_organization.view.lkml"

include: "/looker/views/payroll/payroll/*/*derived_contracts_per_prm_by_entity.view.lkml"
include: "/looker/views/payroll/payroll/*/*dim_payroll_entities.view.lkml"

include: "/looker/views/platform/*/*fact_admin_tags.view.lkml"

include: "/looker/views/connectivity/ops_connect/*/*dim_admin_profile_eor_contracts.view.lkml"

################
#---EXPLORES---#
################

explore: dim_country_assignments {
  label: "Country Assignments"
  view_label: "» Country Assignments"

  join: dim_payroll_entities {
    view_label: "Payroll Countries"
    type: left_outer
    relationship: many_to_many
    sql_on: ${dim_country_assignments.country_code} = ${dim_payroll_entities.country_code} ;;
    fields: [dim_payroll_entities.payroll_region, dim_payroll_entities.payroll_subregion, dim_payroll_entities.payroll_region_tier]
  }
}

explore: dim_country_role_requirements {
  label:  "Country Assignments (with required roles)"
  view_label: "» Role Requirements"

  join: dim_country_assignments {
    view_label: "Country Assignments"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_country_role_requirements.country_code} = ${dim_country_assignments.country_code}
            and ${dim_country_role_requirements.assignment_id} = ${dim_country_assignments.assignment_id};;
  }
}

explore: dim_entity_role_requirements {
  label:  "Entity Assignments (with required roles)"
  view_label: "» Role Requirements"

  join: dim_entity_assignments {
    view_label: "Entity Assignments"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_entity_role_requirements.payroll_legal_entity_id} = ${dim_entity_assignments.legal_entity_id}
      and ${dim_entity_role_requirements.assignment_id} = ${dim_entity_assignments.assignment_id};;
  }

  join: dim_payroll_entities {
    view_label: "Payroll Settings details"
    type: left_outer
    relationship: many_to_many
    sql_on: ${dim_entity_role_requirements.payroll_legal_entity_id} = ${dim_payroll_entities.payroll_legal_entity_id} ;;
  }
}

explore: dim_entity_assignments {
  label: "Payroll Entity Assignments"
  view_label: "» Entity Assignments"

  join: contracts_per_prm {
    from: derived_contracts_per_prm_by_entity
    view_label: "Contracts per PRM"
    type: left_outer
    relationship: many_to_one
    sql_on: ${dim_entity_assignments.legal_entity_id} = ${contracts_per_prm.payroll_legal_entity_id} ;;
  }

  join: dim_payroll_entities {
    view_label: "Payroll Settings details"
    type: full_outer
    relationship: many_to_many
    sql_on: ${dim_entity_assignments.legal_entity_id} = ${dim_payroll_entities.payroll_legal_entity_id} ;;
  }

  join:  admin_tags {
    from: fact_admin_tags
    view_label: "Organization Tag"
    type: left_outer
    relationship: many_to_many
    sql_on: ${dim_payroll_entities.organization_id} = ${admin_tags.organization_id}  ;;
  }

  join: dim_legal_entity {
    sql_on: ${dim_entity_assignments.legal_entity_id} = ${dim_legal_entity.legal_entity_id}  ;;
    type: left_outer
    relationship: many_to_one
    view_label: "Payroll Legal Entity Details"
    fields: [dim_legal_entity.organization_id]
  }

  join: dim_organization {
    sql_on: ${dim_legal_entity.organization_id} = ${dim_organization.organization_id} ;;
    type: left_outer
    relationship: many_to_one
    view_label: "Payroll Organization Details"
    fields: [
      dim_organization.organization_id,
      dim_organization.company_name,
      dim_organization.has_paygroup_tag,
      dim_organization.tag_name_list
      ]
  }

}

explore: dim_admin_profiles {
  label: "Skills Assignments"
  view_label: "» Admin Profiles"

  join: fact_admin_skill_assignments {
    view_label: "Skills Assignments"
    type: left_outer
    relationship: one_to_many
    sql_on: ${dim_admin_profiles.admin_profile_id} = ${fact_admin_skill_assignments.admin_profile_id} ;;
  }
}

explore: dim_admin_profile_eor_contracts {
  label: "Admin Profiles EOR Contracts"
  view_label: "Admin Profiles EOR Contracts"
}

# VALUE FORMATS

named_value_format: currency_value_format {
  value_format: "[>=1000000]$0.00,,\"M\";[>=1000]$0,\"K\";$0"
}

named_value_format: duration_seconds {
  value_format: "0 \" sec\""
}

named_value_format: duration_minutes {
  value_format: "0.0 \" min\""
}

named_value_format: duration_hours {
  value_format: "0.0 \" h\""
}

named_value_format: duration_days {
  value_format: "0.0 \" d\""
}
