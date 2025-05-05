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

  set: onboarding_project_detail {
    fields: [
      rpt_onboarding_project.created_date,
      rpt_onboarding_project.organization_id,
      rpt_onboarding_project.onboarding_project_id,
      rpt_onboarding_project.opportunity_id,
      rpt_onboarding_project.success_plan_id,
      dim_organization.company_name,
      dim_organization.account_owner,
      rpt_onboarding_project.onboarding_assignment_date,
      rpt_onboarding_project.is_unassigned,
      rpt_onboarding_project.assignment_delay_reason,
      rpt_onboarding_project.days_to_assign
    ]
  }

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
    drill_fields: [onboarding_project_detail*]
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
    drill_fields: [onboarding_project_detail*]
  }

  measure: count_sla_breach_onboarding_projects {
    group_label: "Assignment Metrics"
    label: "Count SLA Breach Onboarding Projects"
    description: "Count of Onboarding Projects in breach of SLA."
    sql: ${onboarding_project_id} ;;
    filters: [is_sla_breach: "Yes"]
    type: count_distinct
    value_format_name: decimal_0
    drill_fields: [onboarding_project_detail*]
  }

  measure: perc_sla_breach_onboarding_projects {
    group_label: "Assignment Metrics"
    label: "% SLA Breach Onboarding Projects"
    description: "Percentage of Onboarding Projects in breach of SLA."
    sql: ${count_sla_breach_onboarding_projects} / nullif(${count_onboarding_projects}, 0) ;;
    type: number
    value_format_name: percent_2
    drill_fields: [onboarding_project_detail*]
  }

  measure: avg_days_to_assign {
    group_label: "Assignment Metrics"
    label: "AVG Days to Assign"
    description: "Average days between Created Date and Onboarding Assignment Date."
    sql: ${days_to_assign} ;;
    type: average
    value_format_name: decimal_2
    drill_fields: [onboarding_project_detail*]
  }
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
