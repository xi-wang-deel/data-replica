include: "../base/dim_entity_assignments.view.lkml"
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
    group_label: "Assignee counts"
    sql: ${admin_profile_id} ;;
    description: "Number of unique admin profiles assigned"
  }

  measure: count_distinct_assigned_roles {
    group_label: "Assignee counts"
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
    group_label: "Entity counts"
    type: count_distinct
    sql: ${legal_entity_id} ;;
    description: "Number of unique legal entities"
    drill_fields: [legal_entity_id, entity_name, entity_country_code]
  }

  measure: count_gp_assignments {
    group_label: "Entity counts"
    type: count_distinct
    label: "Count Distinct GP Entities"
    sql: ${legal_entity_id} ;;
    filters: [entity_assignment_type: "GP"]
    description: "Number of GP legal entities"
    drill_fields: [legal_entity_id, entity_name, entity_country_code]
  }

  measure: count_eor_assignments {
    group_label: "Entity counts"
    label: "Count Distinct EOR Entities"
    type: count_distinct
    sql: ${legal_entity_id} ;;
    filters: [entity_assignment_type: "EOR"]
    description: "Number of EOR legal entities"
    drill_fields: [legal_entity_id, entity_name, entity_country_code]
  }

  measure: count_active_contracts {
    group_label: "Contract counts"
    type: sum
    sql: ${active_contracts} ;;
    description: "Total number of active contracts"
  }

  measure: count_active_or_onboarding_contracts {
    group_label: "Contract counts"
    type: sum
    sql: ${active_or_onboarding_contracts} ;;
    description: "Total number of active or onboarding contracts"
  }

  measure: count_gp_active_contracts {
    group_label: "Contract counts"
    type: sum
    sql: ${active_contracts} ;;
    filters: [entity_assignment_type: "GP"]
    description: "Total number of active contracts"
  }

  measure: count_gp_active_or_onboarding_contracts {
    group_label: "Contract counts"
    type: sum
    sql: ${active_or_onboarding_contracts} ;;
    filters: [entity_assignment_type: "GP"]
    description: "Total number of active or onboarding contracts"
  }

  measure: count_eor_active_contracts {
    group_label: "Contract counts"
    type: sum
    sql: ${active_contracts} ;;
    filters: [entity_assignment_type: "EOR"]
    description: "Total number of active contracts"
  }

  measure: count_eor_active_or_onboarding_contracts {
    group_label: "Contract counts"
    type: sum
    sql: ${active_or_onboarding_contracts} ;;
    filters: [entity_assignment_type: "EOR"]
    description: "Total number of active or onboarding contracts"
  }

  measure: count_prm_assigned {
    group_label: "Assignee counts"
    type: count_distinct
    label: "Count Distinct Assigned PRMs"
    sql: ${admin_profile_id} ;;
    filters: [assigned_role: "PRM"]
    drill_fields: [admin_profile_id, assigned_full_name, assigned_email, assigned_role]
    description: "Number of Assigned PRMs"
  }

  measure: list_assigned_emails {
    type: string
    sql: listagg(${assigned_email}, ', ') ;;
    drill_fields: [assigned_role, entity_name, entity_assignment_type, assigned_email, assigned_full_name, assigned_user_id]
  }


#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}
