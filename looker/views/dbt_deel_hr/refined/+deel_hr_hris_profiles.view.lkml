include: "/looker/views/dbt_deel_hr/base/deel_hr_hris_profiles.view.lkml"

view: +deel_hr_hris_profiles {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ISIN_PESCH' ;;
## Created date:11/30/23;;
## Updated date:11/30/23;;
## Description:'View for main hris profiles table';;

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

  measure: count_hris_profiles {
    type: count_distinct
    sql: ${hris_profile_id} ;;
    drill_fields: [detail*]
    description: "Count distinct hris_profiles"
  }


  measure: count_organizations {
    type: count_distinct
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    description: "Count distinct organizations"
  }


  measure: count_active_hris_profiles {
    type: count_distinct
    sql: ${hris_profile_id} ;;
    drill_fields: [detail*]
    filters: [is_hris_profile_active: "yes"]
    description: "Count active hris profiles"
  }


  measure: count_equity_eligible_hris_profiles {
    type: count_distinct
    sql: ${hris_profile_id} ;;
    drill_fields: [detail*]
    filters: [is_hris_profile_equity_eligible: "yes"]
    description: "Count equity eligible hris profiles"
  }

#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}
