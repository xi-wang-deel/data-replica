include: "/looker/views/dbt_product/platform_core/base/fact_custom_role_events.view.lkml"
view: +fact_custom_role_events {

##################
#---VIEW ADMIN---#
##################

## Owner: Luiz Brito
## Created date: 2024-12-12
## Updated date: 2024-12-12
## Description:


##################
#---PARAMETERS---#
##################

#{ -- this enables to expand/collapse the code inside
#}

############
#---SETS---#
############

#{
#}


##################
#---DIMENSIONS---#
##################

#{

#}

##################
#----MEASURES----#
##################

#{
  measure: count_distinct_custom_roles {
    type: count_distinct
    description: "count distinct custom roles"
    sql: ${role_id};;
  }

  measure: count_distinct_organizations {
    type: count_distinct
    description: "count distinct organizations that interacted with custom roles"
    sql: ${organization_id};;
  }

  measure: count_distinct_profiles {
    type: count_distinct
    description: "count distinct profiles that interacted with custom roles"
    sql: ${profile_id};;
  }

  measure: count_distinct_teams {
    type: count_distinct
    description: "count distinct teams that where assigned custom roles"
    sql: ${team_id};;
  }

  measure: count_distinct_assigned_custom_roles {
    type: count_distinct
    filters: [event_type: "custom_role_assigned"]
    description: "count distinct assigned custom roles"
    sql: ${role_id};;
  }

  measure: count_distinct_created_custom_roles {
    type: count_distinct
    filters: [event_type: "custom_role_created"]
    description: "count distinct created custom roles"
    sql: ${role_id};;
  }

  measure: count_distinct_organizations_assigned {
    type: count_distinct
    filters: [event_type: "custom_role_assigned"]
    description: "count distinct organizations that assigned custom roles"
    sql: ${organization_id};;
  }

  measure: count_distinct_organizations_created {
    type: count_distinct
    filters: [event_type: "custom_role_created"]
    description: "count distinct organizations that created custom roles"
    sql: ${organization_id};;
  }

#}

}
