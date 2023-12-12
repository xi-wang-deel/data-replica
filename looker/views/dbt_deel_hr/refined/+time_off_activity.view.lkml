include: "/looker/views/dbt_deel_hr/base/time_off_activity.view.lkml"

view: +time_off_activity {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'GUILLERMO_GARCIA' ;;
## Created date:12/06/23;;
## Updated date:12/06/23;;
## Description:'';;

#}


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

  measure: count_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [organization_id]
    description: "Count distinct organizations"
  }

#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}
