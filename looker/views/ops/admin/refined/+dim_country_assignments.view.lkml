include: "../base/dim_country_assignments.view.lkml"
view: +dim_country_assignments {

##################
#---VIEW ADMIN---#
##################

## Owner: Hannah Webb
## Created date: 17-07-2024
## Description: Adds measures to dim_country_assignments view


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
  }

  measure: count_distinct_assigned_roles {
    type: count_distinct
    group_label: "Assignee counts"
    sql: ${assigned_role} ;;
  }

  measure: count_distinct_countries {
    type: count_distinct
    sql: ${country_code} ;;
    drill_fields: [country_code]
  }

  measure: list_assigned_emails {
    type: string
    sql: listagg(${assigned_email}, ', ') ;;
    drill_fields: [assigned_role, country_code, assigned_email, assigned_full_name, assigned_user_id]
  }

  measure: count_distinct_assigned_prms {
    type: count_distinct
    group_label: "Assignee counts"
    description: "Unique count of assigned PRMs"
    sql: ${admin_profile_id} ;;
    filters: [assigned_role: "PRM,EOR PRM,GP PRM"]
    drill_fields: [admin_profile_id, country_code, assigned_role, assigned_email, assigned_full_name]
  }

  measure: count_assigned_gp_prms {
    type: count_distinct
    group_label: "Assignee counts"
    description: "Unique count of GP PRMs"
    sql: ${admin_profile_id} ;;
    filters: [assigned_role: "GP PRM"]
    drill_fields: [admin_profile_id, country_code, assigned_role, assigned_email, assigned_full_name]
  }

  measure: count_assigned_eor_prms {
    type: count_distinct
    group_label: "Assignee counts"
    description: "Unique count of EOR PRMs"
    sql: ${admin_profile_id} ;;
    filters: [assigned_role: "EOR PRM"]
    drill_fields: [admin_profile_id, country_code, assigned_role, assigned_email, assigned_full_name]
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}
