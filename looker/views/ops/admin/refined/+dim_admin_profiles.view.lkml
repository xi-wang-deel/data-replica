include: "../base/dim_admin_profiles.view.lkml"
view: +dim_admin_profiles {

##################
#---VIEW ADMIN---#
##################

## Owner: Luiz Brito
## Created date: 02-01-2024
## Description: Adds measures to dim_admin_profiles view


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

  measure: count_distinct_total_profiles {
    group_label: "Total profiles"
    type: count_distinct
    sql: ${admin_profile_id} ;;
    description: "Number of unique total profiles"
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}
