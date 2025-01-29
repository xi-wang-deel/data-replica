include: "../base/fact_role_assignments.view.lkml"

view: +fact_role_assignments {

##################
#---VIEW ADMIN---#
##################

## Owner: luiz.brito
## Created date: 2025-01-28
## Updated date: 2025-01-28
## Description: .


##################
#---PARAMETERS---#
##################

#{
#}

############
#---SETS---#
############

#{
#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

#}

#################
#--- MEASURES ---#
#################

#{

  measure: count_profiles {
    type: count_distinct
    sql: ${profile_id};;
    description: "Count distinct number of profiles"
    value_format_name: decimal_0
  }

  measure: count_roles {
    type: count_distinct
    sql: ${role_id};;
    description: "Count distinct number of roles"
    value_format_name: decimal_0
  }

  measure: count_organizations {
    type: count_distinct
    sql: CASE WHEN ${role_scope} = 'organization' THEN ${organization_id} END;;
    description: "Count distinct number of organzizations"
    value_format_name: decimal_0
  }

  measure: count_teams {
    type: count_distinct
    sql: CASE WHEN ${role_scope} = 'team' THEN ${team_id} END;;
    description: "Count distinct number of teams"
    value_format_name: decimal_0
  }

  measure: count_legal_entities {
    type: count_distinct
    sql: CASE WHEN ${role_scope} = 'entity' THEN ${legal_entity_id} END;;
    description: "Count distinct number of entities"
    value_format_name: decimal_0
  }

  measure: count_custom_roles {
    type: count_distinct
    sql: CASE WHEN ${is_custom_role} THEN ${unique_key} ELSE null END;;
    description: "Count distinct number of custom roles"
    value_format_name: decimal_0
  }

  measure: count_profiles_multi_team_role {
    type: count_distinct
    sql: CASE WHEN ${count_unique_team_roles} > 1 AND ${role_scope} = 'team' THEN ${profile_id} END;;
    description: "Count distinct profiles with multi team roles"
    value_format_name: decimal_0
  }
#}
}
