include: "/looker/views/dbt_deel_extra/base/equities_with_contracts.view.lkml"

view: +equities_with_contracts {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ISIN_PESCH' ;;
## Created date:11/17/23;;
## Updated date:11/17/23;;
## Description:'View file for tracking equity metric in contract granularity';;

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


#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}
