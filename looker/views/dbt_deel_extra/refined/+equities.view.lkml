include: "/looker/views/dbt_deel_extra/base/equities.view.lkml"

view: +equities {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ISIN_PESCH' ;;
## Created date:11/17/23;;
## Updated date:11/17/23;;
## Description:'The main view file for equity feature';;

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


  measure: count_equities {
    type: count_distinct
    sql: ${equity_id} ;;
    drill_fields: [detail*]
    description: "Count distinct equities"
  }


  measure: count_hris_profiles {
    type: count_distinct
    sql: ${hris_profile_id} ;;
    drill_fields: [detail*]
    description: "Count distinct hris profiles"
  }


  measure: average_equity_count_per_hris_profile {
    type:  average
    sql:  ${equities_count_per_hris_profile.equities_count_equities} ;;
    description: "Average number of equity grants added per hris profile"
  }

#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}
