include: "/looker/views/dbt_ops/base/dim_entity_assignments.view.lkml"
view: +dim_entity_assignments {

##################
#---VIEW ADMIN---#
##################

## Owner: Hannah Webb
## Created date: 17-07-2024
## Description: Adds measures to dim_entity_assignments view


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
  measure: count_distinct_assigned_profiles {
    type: count_distinct
    sql: ${admin_profile_id} ;;
    description: "Number of unique admin profiles assigned"
  }

  measure: count_distinct_assigned_roles {
    type: count_distinct
    sql: ${assigned_role} ;;
    description: "Number of unique roles assigned"
  }

  measure: count_distinct_countries {
    type: count_distinct
    sql: ${entity_country_code} ;;
    description: "Number of unique entity country codes"
  }

  measure: count_distinct_entities {
    type: count_distinct
    sql: ${legal_entity_id} ;;
    description: "Number of unique legal entities"
  }

  measure: count_gp_assignments {
    type: count_distinct
    sql: ${legal_entity_id} ;;
    filters: [entity_assignment_type: "GP"]
    description: "Number of GP legal entities"
  }

  measure: count_eor_assignments {
    type: count_distinct
    sql: ${legal_entity_id} ;;
    filters: [entity_assignment_type: "EOR"]
    description: "Number of EOR legal entities"
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}
