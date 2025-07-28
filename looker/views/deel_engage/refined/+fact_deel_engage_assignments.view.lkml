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

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
      assignment_id,
      assignment_type,
      hris_organization_user_id,
      created_at_date,
      updated_at_date,
      dim_deel_engage_companies.organization_id,
      dim_deel_engage_companies.company_name
    ]
  }

  set: detail_2 {
    fields: [
      assignment_id,
      assignment_type,
      hris_organization_user_id,
      assignee_name,
      assignee_email,
      created_at_date,
      updated_at_date,
      completions.user_organization_id,
      dim_organization_deel_academy.company_name
    ]
  }

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension: goal_owner_name {
    label: "Goal Owner Name"
    view_label: "Deel HQ Goals"
    type: string
    sql: ${assignments_goals.assignee_name} ;;
  }


#}

################
#---MEASURES---#
################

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
    sql: ${organization_id} ;;
    drill_fields: [detail*]
    description: "Count the unique Companies with users with assignments"
  }

  measure: count_distinct_user_id_with_assignment {
    type: count_distinct
    label: "Count distinct - Users with Assignments"
    sql: ${hris_organization_user_id} ;;
    drill_fields: [detail_2*]
    description: "One user can have multiple worker ids attached to them. Every company id corresponds to a separate company the user might have an account to."
    value_format_name: decimal_0
  }

  measure: count_distinct_user_id_with_completion {
    type: number
    label: "Count distinct - Users with Completions"
    sql: count(distinct case when ${completions.percentage} = 100 then ${assignments.hris_organization_user_id} end);;
    drill_fields: [detail_2*]
    description: "Count of unique users with completed assignments."
    value_format_name: decimal_0
  }

  measure: perc_user_id_with_completion {
    type: number
    label: "% Users with Completions"
    sql: ${count_distinct_user_id_with_completion} / nullif(${count_distinct_user_id_with_assignment}, 0);;
    drill_fields: [detail*]
    description: "Percentage of users with completed assignments."
    value_format_name: percent_0
  }

  measure: assignments_per_worker {
    type: number
    value_format: "0.0"
    label: "Ratio - Assignments per Worker"
    sql: ${count_distinct_assignment_id} / ${count_distinct_user_id_with_assignment} ;;
    drill_fields: [detail*]
    description: "Average assignments per Worker"
  }

  measure: total_count_of_assignments {
    type: count
    label: "Count - Assignments"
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
