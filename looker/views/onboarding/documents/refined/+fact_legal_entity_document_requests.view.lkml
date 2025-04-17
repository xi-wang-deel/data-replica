include: "../base/fact_legal_entity_document_requests.view.lkml"
view: +fact_legal_entity_document_requests {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [legal_entity_id,
      legal_entity_document_requirements_name,
      status
    ]
  }

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{


#}

#######################
#  CUSTOM MEASURES  #
#######################

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

  measure: number_submissions {
    type: count_distinct
    sql: case when ${submitted_at_date} is not null then concat(${legal_entity_document_requirements_name}, ${legal_entity_id}, ${status}) end ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Submissions"
  }

  measure: number_requests {
    type: count_distinct
    sql: case when ${legal_entity_document_requirements_name} is not null then concat(${legal_entity_document_requirements_name}, ${legal_entity_id}, ${status}) end ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Requests"
  }

  measure: number_approved_submissions {
    type: count_distinct
    sql: case when ${status} = 'APPROVED' then concat(${legal_entity_document_requirements_name}, ${legal_entity_id}, ${status}) end ;;
    drill_fields: [detail*]
    description: "Measure for the Number of Submissions that were approved"
  }

  measure: date_diff_requested_reviewed {
    type: sum
    sql: datediff('day', ${created_at_raw}, ${reviewed_at_raw}) ;;
    drill_fields: [detail*]
    description: "Days difference between document requested and document reviewed"
  }

  measure: hour_diff_requested_reviewed {
    type: sum
    sql: datediff('hour', ${created_at_raw}, ${reviewed_at_raw}) ;;
    drill_fields: [detail*]
    description: "Hours difference between document requested and document reviewed"
  }

  measure: date_diff_requested_submitted {
    type: sum
    sql: datediff('day', ${created_at_raw}, ${submitted_at_raw}) ;;
    drill_fields: [detail*]
    description: "Days difference between document requested and document submitted"
  }

  measure: hour_diff_requested_submitted {
    type: sum
    sql: datediff('hour', ${created_at_raw}, ${submitted_at_raw}) ;;
    drill_fields: [detail*]
    description: "Hours difference between document requested and document submitted"
  }

  measure: date_diff_submitted_reviewed{
    type: sum
    sql: datediff('day', ${submitted_at_raw}, ${reviewed_at_raw}) ;;
    drill_fields: [detail*]
    description: "Days difference between document submitted and document requested"
  }

  measure: hour_diff_submitted_reviewed{
    type: sum
    sql: datediff('hour', ${submitted_at_raw}, ${reviewed_at_raw}) ;;
    drill_fields: [detail*]
    description: "Hours difference between document submitted and document requested"
  }

  measure: avg_hour_diff_submitted_reviewed{
    type: average
    value_format_name: decimal_2
    sql: datediff('hour', ${submitted_at_raw}, ${reviewed_at_raw}) ;;
    drill_fields: [detail*]
    description: "Average difference in hours between document submitted and document requested"
  }

}
