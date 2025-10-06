include: "../base/rpt_mobility_linked_cases_groups.view.lkml"
view: +rpt_mobility_linked_cases_groups {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [group_id]
  }

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{

  dimension: has_dependent_case {
    type: yesno
    sql: ${number_dependent_linked_cases} > 0 ;;
    description: "Boolean for the Group having at least 1 Dependant Case"
  }

#}

#######################
#  CUSTOM MEASURES  #
#######################

#{

  measure: number_bulk_quote_groups {
    type: count_distinct
    sql: ${group_id} ;;
    filters: [is_bulk_quote: "yes"]
    drill_fields: [detail*]
    description: "Measure for the number groups that have a bulk quote"
  }

  measure: number_dependent_groups {
    type: count_distinct
    sql: ${group_id} ;;
    filters: [has_dependent_case: "yes"]
    drill_fields: [detail*]
    description: "Measure for the number groups that have a dependent case"
  }

  measure: number_groups {
    type: count_distinct
    sql: ${group_id} ;;
    drill_fields: [detail*]
    description: "Measure for the number of groups"
  }

  measure: avg_number_linked_cases {
    type: average
    sql: ${number_linked_cases} ;;
    value_format_name: decimal_1
    drill_fields: [detail*]
    description: "Measure for the average of cases linked to a group"
  }

  measure: avg_number_dependent_linked_cases {
    type: average
    sql: ${number_dependent_linked_cases} ;;
    value_format_name: decimal_1
    drill_fields: [detail*]
    description: "Measure for the average of dependent cases linked to a group"
  }


}
