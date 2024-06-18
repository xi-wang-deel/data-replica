include: "/looker/views/dbt_deel_hr/base/dim_zavvy_companies.view.lkml"

view: +dim_zavvy_companies {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'PENKO_ATANASCHEV' ;;
## Created date:06/04/24;;
## Updated date:06/04/24;;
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

  measure: count_distinct_company_id {
    label: "Count distinct - Organizations"
    type: count_distinct
    sql: ${company_id} ;;
    drill_fields: [detail*]
    description: "Count distinct Zavvy companies"
  }


  measure: count_distinct_deel_organizations {
    label: "Count distinct - Deel Organization IDs"
    type: count_distinct
    sql: ${deel_organization_id} ;;
    drill_fields: [detail*]
    description: "Count distinct Zavvy companies with corresponding Deel organization ids"
  }


#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}
