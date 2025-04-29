include: "../base/rpt_onboarding_project.view.lkml"

view: +rpt_onboarding_project {

##################
#---PARAMETERS---#
##################

#{

#}

##################
#------SETS------#
##################

#{

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

#}

##################
#----MEASURES----#
##################

#{

  ### GENERAL ###
  measure: count_onboarding_projects {
    group_label: "General Metrics"
    label: "Count Onboarding Projects"
    description: "Count of Onboarding Projects."
    sql: ${onboarding_project_id} ;;
    type: count_distinct
    value_format_name: decimal_0
  }

  ### ASSIGNMENT ###
  measure: count_unassigned_onboarding_projects {
    group_label: "Assignment Metrics"
    label: "Count Unassigned Onboarding Projects"
    description: "Count of unassigned Onboarding Projects."
    sql: ${onboarding_project_id} ;;
    filters: [is_unassigned: "Yes"]
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: temp_count_unassigned_onboarding_projects_based_on_missing_date {
    group_label: "Assignment Metrics"
    label: "Count Unassigned Onboarding Projects Based On Missing Date"
    description: "Count of unassigned Onboarding Projects."
    sql: ${onboarding_project_id} ;;
    filters: [onboarding_assignment_date: "NULL"]
    type: count_distinct
    value_format_name: decimal_0
  }

  measure: perc_unassigned_onboarding_projects {
    group_label: "Assignment Metrics"
    label: "% Unassigned Onboarding Projects"
    description: "Percentage of unassigned Onboarding Projects."
    sql: ${count_unassigned_onboarding_projects} / nullif(${count_onboarding_projects}, 0) ;;
    type: number
    value_format_name: percent_2
  }

  measure: avg_days_to_assign {
    group_label: "Assignment Metrics"
    label: "AVG Days to Assign"
    description: "Average days between Created Date and Onboarding Assignment Date."
    sql: ${days_to_assign} ;;
    type: average
    value_format_name: decimal_2
  }

#}

}
