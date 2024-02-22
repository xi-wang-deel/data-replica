include: "/looker/views/dbt_zendesk/base/tickets_history_fact.view.lkml"
view: +tickets_history_fact {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:12/14/21;;
## Updated date:12/14/24;;
## Description:' 'Tickets History Fact Extended;;

#}

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [tickets.ticket_link, tickets.created_date, tickets.status, tickets.via_channel, requester.name, tickets.subject, assignee.name, groups.name, tickets_reopened.reopened, tickets.hours_to_first_response,tickets.days_to_solve, tickets_rating.score, tickets_rating.comment, tickets.minutes_to_solve]
  }

#}

##################
#---DIMENSIONS---#
##################

#{


#}

##################
#---MEASURES---  #
##################

#{


  measure: total_number_of_distinct_assignees {
    group_label: "Distinct Assignees"
    type: sum
    sql: ${number_of_distinct_assignees} ;;
    drill_fields: [detail*]
  }

  measure: average_number_of_distinct_assignees {
    group_label: "Distinct Assignees"
    type: average
    sql: ${number_of_distinct_assignees} ;;
    value_format_name: decimal_2
    drill_fields: [detail*]
  }

  measure: median_number_of_distinct_assignees {
    group_label: "Distinct Assignees"
    type: median
    sql: ${number_of_distinct_assignees} ;;
    drill_fields: [detail*]
  }

  measure: number_of_distinct_assignees_p90 {
    group_label: "Distinct Assignees"
    type: percentile
    percentile: 90
    sql: ${number_of_distinct_assignees};;
    drill_fields: [detail*]
  }

  measure: number_of_distinct_assignees_p95 {
    group_label: "Distinct Assignees"
    type: percentile
    percentile: 95
    sql: ${number_of_distinct_assignees};;
    drill_fields: [detail*]
  }

  measure: average_number_of_cx_distinct_assignees {
    group_label: "Distinct Assignees"
    type: average
    sql: ${number_of_cx_distinct_assignees} ;;
    value_format_name: decimal_2
    drill_fields: [detail*]
  }

  measure: median_number_of_cx_distinct_assignees {
    group_label: "Distinct Assignees"
    type: median
    sql: ${number_of_cx_distinct_assignees} ;;
    drill_fields: [detail*]
  }

  measure: total_number_of_assignee_changes {
    group_label: "Assignee Changes"
    type: sum
    sql: ${number_of_assignee_changes} ;;
    drill_fields: [detail*]
  }

  measure: avg_number_of_assignee_changes {
    group_label: "Assignee Changes"
    type: average
    sql: ${number_of_assignee_changes} ;;
    value_format_name: decimal_2
    drill_fields: [detail*]
  }

  measure: median_number_of_assignee_changes {
    group_label: "Assignee Changes"
    type: median
    sql: ${number_of_assignee_changes} ;;
    drill_fields: [detail*]
  }

  measure: total_number_of_distinct_groups {
    group_label: "Distinct Groups"
    type: sum
    sql: ${number_of_distinct_groups} ;;
    drill_fields: [detail*]
  }

  measure: avg_number_of_distinct_groups {
    group_label: "Distinct Groups"
    type: average
    sql: ${number_of_distinct_groups} ;;
    value_format_name: decimal_2
    drill_fields: [detail*]
  }

  measure: median_number_of_distinct_groups {
    group_label: "Distinct Groups"
    type: median
    sql: ${number_of_distinct_groups} ;;
    drill_fields: [detail*]
  }

  measure: total_number_of_cx_distinct_groups {
    group_label: "Distinct CX Groups"
    type: sum
    sql: ${number_of_cx_distinct_groups} ;;
    drill_fields: [detail*]
  }

  measure: avg_number_of_cx_distinct_groups {
    group_label: "Distinct CX Groups"
    type: average
    sql: ${number_of_cx_distinct_groups} ;;
    value_format_name: decimal_2
    drill_fields: [detail*]
  }

  measure: median_number_of_cx_distinct_groups {
    group_label: "Distinct CX Groups"
    type: median
    sql: ${number_of_cx_distinct_groups} ;;
    drill_fields: [detail*]
  }

#}

}
