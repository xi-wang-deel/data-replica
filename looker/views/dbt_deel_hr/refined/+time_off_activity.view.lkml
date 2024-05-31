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

  measure: count_organizations_with_requests_in_the_last_3_months {
    type: count_distinct
    sql: case when ${requestors_last_3_months} > 0 then ${organization_id} end;;
    drill_fields: [organization_id]
    description: "Count of distinct organizations that had time off requests in the prior 3 months to the activity date"
  }

  measure: count_organizations_without_requests_in_the_last_3_months {
    type: count_distinct
    sql: case when ${requestors_last_3_months} = 0 then ${organization_id} end;;
    drill_fields: [organization_id]
    description: "Count of distinct organizations that did not have any time off requests in the prior 3 months to the activity date"
  }

  measure: count_adopted_organizations {
    type: count_distinct
    sql: case when ratio >= 0.2 then ${organization_id} else null end ;;
    drill_fields: [organization_id]
    description: "Count of distinct organizations, on a given activity date, that had a requestor to active worker ratio of 0.2 or greater"
  }

#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}
