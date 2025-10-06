include: "../base/fact_mobility_vendor_cases.view.lkml"
view: +fact_mobility_vendor_cases {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [vendor_case_id,
    case_id,
    process_id,
    vendor_case_current_status,
    case_accepted_at_date,
    rejection_reason,
    note,
    vendor_case_created_at_date]
  }

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{

  dimension: was_case_assigned {
    type: yesno
    sql: ${vendor_case_current_status} in ('UNASSIGNED', 'ACCEPTED');;
    description: "Boolean for the case having being assigned"
  }

  dimension: days_from_assignment_to_completion {
    type: number
    sql: datediff('days', ${case_accepted_at_date}, ${cases.completed_at_date});;
    description: "Boolean for the case having being assigned"
  }

#}

#######################
#  CUSTOM MEASURES  #
#######################

#{

  measure: number_vendor_cases {
    type: count_distinct
    sql: ${vendor_case_id} ;;
    drill_fields: [detail*]
    description: "Measure for the number created vendor cases"
  }

  measure: number_assigned_cases {
    type: count_distinct
    sql: ${vendor_case_id} ;;
    filters: [was_case_assigned: "yes"]
    drill_fields: [detail*]
    description: "Measure for the number of cases that were assigned"
  }

  measure: number_current_assigned_cases {
    type: count_distinct
    sql: ${vendor_case_id} ;;
    filters: [vendor_case_current_status: "ACCEPTED"]
    drill_fields: [detail*]
    description: "Measure for the number of currently assigned cases"
  }

  measure: number_unassigned_cases {
    type: count_distinct
    sql: ${vendor_case_id} ;;
    filters: [vendor_case_current_status: "UNASSIGNED"]
    drill_fields: [detail*]
    description: "Measure for the number of currently assigned cases"
  }

  measure: number_declined_cases {
    type: count_distinct
    sql: ${vendor_case_id} ;;
    filters: [vendor_case_current_status: "DECLINED"]
    drill_fields: [detail*]
    description: "Measure for the number of declined cases"
  }

  measure: avg_hours_to_accept {
    type: average
    sql: ${hours_accepted_since_assigning} ;;
    drill_fields: [detail*]
    value_format_name: decimal_1
    description: "Measure for the avg hours to accept a case"
  }

  measure: median_days_to_complete_from_assignment {
    type: median
    sql: ${days_from_assignment_to_completion} ;;
    drill_fields: [detail*]
    description: "Measure for the median days to complete from case assignment"
  }

}
