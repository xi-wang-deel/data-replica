include: "../base/dim_country_role_requirements.view.lkml"
view: +dim_country_role_requirements {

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
    sql: (${dim_country_assignments.assignment_id} is null and ${is_required} = true) ;;
  }

  dimension: is_required_role_filled {
    group_label: "Requirement Flags"
    type: yesno
    sql: (${dim_country_assignments.assignment_id} is not null and ${is_required} = true) ;;
    description: "False if the role is not required OR is not filled, true if the role is required and is filled"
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
    drill_fields: [country_code, assignment_name, assignment_team, is_required, dim_country_assignments.count_distinct_assigned_profiles, dim_country_assignments.list_assigned_emails]
  }

  measure: count_missing_roles {
    group_label: "Missing Counts"
    type: count_distinct
    sql: ${unique_key} ;;
    filters: [is_required_role_missing: "yes"]
    drill_fields: [country_code, assignment_name, assignment_team, is_required, dim_country_assignments.count_distinct_assigned_profiles, dim_country_assignments.list_assigned_emails]
  }

  measure: count_missing_countries {
    group_label: "Missing Counts"
    type: count_distinct
    sql: ${country_code} ;;
    filters: [is_required_role_missing: "yes"]
    drill_fields: [country_code, count_filled_required_roles, count_minimum_required_roles, pct_roles_filled]
  }

  measure: count_countries {
    group_label: "Totals"
    type: count_distinct
    sql: ${country_code} ;;
    drill_fields: [country_code, count_filled_required_roles, count_minimum_required_roles, pct_roles_filled]
  }

  measure: count_filled_required_roles {
    group_label: "Filled Counts"
    type: count_distinct
    sql: ${unique_key} ;;
    filters: [is_required_role_filled: "yes"]
    drill_fields: [country_code, assignment_name, assignment_team, is_required, dim_country_assignments.count_distinct_assigned_profiles, dim_country_assignments.list_assigned_emails]
  }

  measure: pct_roles_filled {
    group_label: "Percentages"
    type: number
    sql: case
          when ${count_filled_required_roles} >= ${count_minimum_required_roles}
            then 1
          else ${count_filled_required_roles}/nullif(${count_minimum_required_roles}, 0)
        end ;;
    value_format_name: percent_2
    drill_fields: [country_code, assignment_name, assignment_team, is_required,is_required_role_missing,dim_country_assignments.count_distinct_assigned_profiles, dim_country_assignments.list_assigned_emails]
  }

  measure: pct_countries_with_missing_roles {
    group_label: "Percentages"
    type: number
    sql: ${count_missing_countries}/nullif(${count_countries}, 0) ;;
    value_format_name: percent_2
    drill_fields: [country_code, count_missing_roles, count_filled_required_roles, count_minimum_required_roles, pct_roles_filled]
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}
