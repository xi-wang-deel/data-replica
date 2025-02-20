include: "../base/fact_deel_engage_assignments.view.lkml"

view: +fact_deel_engage_assignments {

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

  measure: count_distinct_assignment_id {
    type: count_distinct
    label: "Count distinct - Assignments"
    sql: ${assignment_id} ;;
    drill_fields: [detail*]
    description: "Count the unique Assignments"
  }

  measure: count_distinct_organization_id {
    type: count_distinct
    label: "Count distinct - Organizations"
    sql: ${company_id} ;;
    drill_fields: [detail*]
    description: "Count the unique Companies with users with assignments"
  }

  measure: count_distinct_company_user_id_with_assignment{
    type: count_distinct
    label: "Count distinct - Workers with Assignments"
    sql: ${company_user_id} ;;
    drill_fields: [detail*]
    description: "Distinct count the company users with assignments"
  }

  measure: count_distinct_user_id_with_assignment {
    type: count_distinct
    label: "Count distinct - Users with Assignments"
    sql: ${user_id} ;;
    drill_fields: [detail*]
    description: "One user can have multiple worker ids attached to them. Every company id corresponds to a separate company the user might have an account to."
  }

  measure: assignments_per_worker {
    type: number
    value_format: "0.0"
    label: "Ratio - Assignments per Worker"
    sql: ${count_distinct_assignment_id} / ${count_distinct_company_user_id_with_assignment} ;;
    drill_fields: [detail*]
    description: "Average assignments per Worker"
  }

  measure: total_count_of_assignments {
    type: count
    label: "Count - Assignments"
    sql: ${assignment_id} ;;
    drill_fields: [detail*]
    description: "Count of Assignments"
  }

#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}
