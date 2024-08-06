include: "/looker/views/dbt_ops/base/dim_country_assignments.view.lkml"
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
  }
#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}
