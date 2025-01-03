include: "../base/fact_admin_skill_assignments.view.lkml"
view: +fact_admin_skill_assignments {

##################
#---VIEW ADMIN---#
##################

## Owner: Luiz Brito
## Created date: 02-01-2024
## Description: Adds measures to fact_admin_skill_assignments view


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
  measure: count_distinct_assigned_skills_profiles {
    type: count_distinct
    sql: ${admin_profile_skill_id} ;;
    description: "Total number of skills assigned to profiles"
  }

  measure: count_distinct_profiles_with_skills {
    type: count_distinct
    sql: ${admin_profile_id} ;;
    description: "Number of unique profiles with skills assigned"
  }

  measure: count_distinct_assigned_skills {
    type: count_distinct
    sql: ${skill_id} ;;
    description: "Number of unique skill ids assigned"
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}
