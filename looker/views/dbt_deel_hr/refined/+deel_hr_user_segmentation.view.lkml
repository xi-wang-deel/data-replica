include: "/looker/views/dbt_deel_hr/base/deel_hr_user_segmentation.view.lkml"

view: +deel_hr_user_segmentation {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'GUILLERMO GARCIA' ;;
## Created date:08/07/24;;
## Updated date:08/07/24;;
## Description:'Refined View for Deel HR User Segmentation';;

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
    description: "Count distinct hris_profiles"
  }

#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}
