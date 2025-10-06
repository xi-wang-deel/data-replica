include: "../base/fact_time_off_managers_monthly_amplitude_events.view.lkml"

view: +fact_time_off_managers_monthly_amplitude_events {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LEONARDO_RABAJOLI' ;;
## Created date:08/05/25;;
## Updated date:08/05/25;;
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

  measure: count_hris_profiles {
    type: count_distinct
    sql: ${hris_profile_id} ;;
  }

  measure: count_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
  }

#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
