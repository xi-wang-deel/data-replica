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
      assignments.assignment_id,
      assignments.created_at_date,
      assignments.updated_at_date,
      assignments.assignment_type,
      dim_organization_deel_academy.company_name,
      assignments.hris_organization_user_id,
      assignments.assignee_name,
      assignments.assignee_email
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


  dimension: assignment_status {
    type: string
    sql: CASE WHEN ${TABLE}.started_at IS NULL THEN 'Not Started'
              WHEN ${TABLE}.completed_at IS NOT NULL THEN 'Completed'
              ELSE 'In Progress' END;;
    html:
    {% if value == 'Completed' %}
    <p style="color: black; background-color: #C2EEB5;">{{ value }}</p>
    {% elsif value == 'In Progress' %}
    <p style="color: black; background-color: #FFCF25;">{{ value }}</p>
    {% else %}
    <p style="color: white; background-color: #FFA69B;">{{ value }}</p>
    {% endif %} ;;
    description: "Completion status of the assignment"
  }


#}

################
#---MEASURES---#
################

#{

  measure: total_count_of_assignments {
    type: count_distinct
    label: "Count - Assignments"
    sql: ${unique_key} ;;
    drill_fields: [detail*]
    description: "Count of Assignments"
  }

  measure: count_distinct_assignment_id {
    type: count_distinct
    label: "Count distinct - Assignments"
    sql: ${assignment_id} ;;
    drill_fields: [detail_2*]
    description: "Count of unique Assignments"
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

  measure: count_distinct_user_id_assignment_id {
    type: count_distinct
    label: "Count distinct - User/Assignment Pairs"
    sql: concat(${hris_organization_user_id}, ${assignment_id}) ;;
    drill_fields: [detail_2*]
    description: "Count of distinct pairs of user_id / assignment_id."
    value_format_name: decimal_0
  }

  measure: assignments_per_worker {
    type: number
    value_format: "0.0"
    label: "Ratio - Assignments per Worker"
    sql: ${count_distinct_assignment_id} / ${count_distinct_user_id_with_assignment} ;;
    drill_fields: [detail*]
    description: "Average assignments per Worker"
  }

  measure: count_certificates {
    type: count_distinct
    label: "Count Certificates"
    sql: ${issued_certificates} ;;
    drill_fields: [detail*]
    description: "Title of the certificate issued by completing the assignment"
  }

#}


#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}
}
