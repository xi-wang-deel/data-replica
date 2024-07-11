include: "/looker/views/dbt_deel_hr/base/dim_hris_profile_demographics.view.lkml"

view: +dim_hris_profile_demographics {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'GUILLERMO GARCIA' ;;
## Created date:07/10/24;;
## Updated date:07/10/24;;
## Description:'Refined view for main hris profiles demographics table';;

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

  set: detail {
    fields: [
    ]
  }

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
    drill_fields: [detail*]
    description: "Count distinct organizations"
  }

#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}
