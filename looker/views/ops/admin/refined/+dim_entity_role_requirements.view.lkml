include: "../base/dim_entity_role_requirements.view.lkml"
view: +dim_entity_role_requirements {

##################
#---VIEW ADMIN---#
##################

## Owner: Hannah Webb
## Created date: 17-07-2024
## Description: Adds measures to dim_role_requirements view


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
  dimension: is_required_role_missing {
    group_label: "Requirement Flags"
    type: yesno
    sql: (${dim_entity_assignments.assignment_id} is null and ${is_required} = true) ;;
    description: "True if the role is missing and its required, False if the role is not required OR is filled"
  }

  dimension: is_required_role_filled {
    group_label: "Requirement Flags"
    type: yesno
    sql: (${dim_entity_assignments.assignment_id} is not null and ${is_required} = true) ;;
    description: "True if the role is not missing and is required, False if the role is not required OR is not filled"
  }
#}

#################
#--- MEASURES ---#
#################

#{
  measure: count_minimum_required_roles {
    group_label: "Totals"
    type: count_distinct
    sql: ${unique_key} ;;
    filters: [is_required: "yes"]
    drill_fields: [dim_payroll_entities.legal_entity_name, assignment_name, assignment_team, is_required, dim_entity_assignments.list_assigned_emails]
  }

  measure: count_entities {
    group_label: "Totals"
    type: count_distinct
    sql: ${payroll_legal_entity_id} ;;
    drill_fields: [dim_payroll_entities.legal_entity_name, count_filled_required_roles, count_minimum_required_roles, pct_roles_filled]
  }

  measure: count_missing_roles {
    group_label: "Missing Counts"
    type: count_distinct
    sql: ${unique_key} ;;
    filters: [is_required_role_missing: "yes"]
    drill_fields: [dim_payroll_entities.legal_entity_name, assignment_name, assignment_team, is_required, dim_entity_assignments.count_distinct_assigned_profiles, dim_entity_assignments.list_assigned_emails]
  }

  measure: count_missing_entities {
    group_label: "Missing Counts"
    type: count_distinct
    sql: ${payroll_legal_entity_id} ;;
    filters: [is_required_role_missing: "yes"]
    drill_fields: [dim_payroll_entities.legal_entity_name, count_filled_required_roles, count_minimum_required_roles, pct_roles_filled]
  }

  measure: count_filled_required_roles {
    group_label: "Filled Counts"
    type: count_distinct
    sql: ${unique_key} ;;
    filters: [is_required_role_filled: "yes"]
    drill_fields: [dim_payroll_entities.legal_entity_name, assignment_name, assignment_team, is_required, dim_entity_assignments.count_distinct_assigned_profiles, dim_entity_assignments.list_assigned_emails]
  }

  measure: pct_roles_filled {
    type: number
    sql: case
          when ${count_filled_required_roles} >= ${count_minimum_required_roles}
            then 1
          else ${count_filled_required_roles}/nullif(${count_minimum_required_roles}, 0)
        end ;;
    value_format_name: percent_2
    drill_fields: [dim_payroll_entities.legal_entity_name, assignment_name, assignment_team, is_required,dim_entity_assignments.count_distinct_assigned_profiles, dim_entity_assignments.list_assigned_emails,is_required_role_missing]
  }

  measure: pct_entities_with_missing_roles {
    type: number
    sql: ${count_missing_entities}/nullif(${count_entities}, 0);;
    value_format_name: percent_2
    drill_fields: [dim_payroll_entities.legal_entity_name, count_missing_roles, count_filled_required_roles, count_minimum_required_roles, pct_roles_filled]
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}
