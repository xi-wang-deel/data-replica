include: "/looker/views/dbt_deel_hr/base/dim_hris_profile_demographics.view.lkml"

view: +dim_hris_profile_demographics {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'LEONARDO RABAJOLI' ;;
## Created date:07/10/24;;
## Updated date:11/15/24;;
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

  measure: count_hris_profiles {
    type: count_distinct
    sql: ${hris_profile_id} ;;
    drill_fields: [detail*]
    description: "Count distinct HRIS profiles"
  }

  measure: count_demographic_fields {
    type: count_distinct
    sql: ${demographic_option_type} ;;
    drill_fields: [detail*]
    description: "Count distinct Demographic Fields"
  }
#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}
