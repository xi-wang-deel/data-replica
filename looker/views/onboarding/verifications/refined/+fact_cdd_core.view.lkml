include: "../base/fact_cdd_core.view.lkml"
view: +fact_cdd_core {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [cdd_core_id,
      status,
      organization_id,
      legal_entity_id
    ]
  }

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{

  dimension: is_approved {
    type:  yesno
    sql: ${status} = 'APPROVED' ;;
    description: "boolena for has the CDD been approved"
  }

  dimension: is_rejected {
    type:  yesno
    sql: ${status} = 'REJECTED' ;;
    description: "boolean for has the CDD been rejected"
  }

  dimension: is_submitted {
    type:  yesno
    sql: ${status} != 'PENDING' ;;
    description: "boolean for has the CDD been submitted for review"
  }

  dimension: is_completed {
    type:  yesno
    sql: ${status} in ('APPROVED','REJECTED')  ;;
    description: "boolean for has the CDD been completed"
  }

  dimension_group: completed_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: case when ${is_completed} then ${updated_at_raw} end ;;
    description: "date the cdd process is completed"
  }

  dimension: hours_to_complete {
    type:  number
    sql: datediff('hours', ${created_at_raw}, ${completed_at_raw}) ;;
    description: "date the cdd process is completed"
  }

  dimension: cdd_core_type {
    type: string
    sql: case when ${legal_entity_id} is not null then 'Entity' else 'Contractor' end ;;
    description: "Type of profile the cdd was performed on"
  }


#}

#######################
#  CUSTOM MEASURES  #
#######################

  measure: count_cdd_process {
    type: count_distinct
    sql: ${cdd_core_id} ;;
    drill_fields: [detail*]
    description: "number of created cdd processes"
  }

  measure: count_completed_cdd_process {
    type: count_distinct
    sql: ${cdd_core_id} ;;
    filters: [is_completed: "yes"]
    drill_fields: [detail*]
    description: "number of completed cdd processes"
  }

  measure: count_approved_cdd_process {
    type: count_distinct
    sql: ${cdd_core_id} ;;
    filters: [is_approved: "yes"]
    drill_fields: [detail*]
    description: "number of approved cdd processes"
  }

  measure: count_submitted_cdd_process {
    type: count_distinct
    sql: ${cdd_core_id} ;;
    filters: [is_submitted: "yes"]
    drill_fields: [detail*]
    description: "number of submitted cdd processes"
  }

  measure: count_rejected_cdd_process {
    type: count_distinct
    sql: ${cdd_core_id} ;;
    filters: [is_rejected: "yes"]
    drill_fields: [detail*]
    description: "number of rejected cdd processes"
  }

  measure: count_legal_entities {
    type: count_distinct
    sql: ${legal_entity_id} ;;
    drill_fields: [detail*]
    description: "number of entities that create CDD"
  }

  measure: count_approved_entities {
    type: count_distinct
    sql: ${legal_entity_id} ;;
    filters: [is_approved: "yes"]
    drill_fields: [detail*]
    description: "number of entities with approved CDD"
  }

  measure: count_submitted_entities {
    type: count_distinct
    sql: ${legal_entity_id} ;;
    filters: [is_submitted: "yes"]
    drill_fields: [detail*]
    description: "number of entities with submitted CDD"
  }

  measure: count_rejected_entities {
    type: count_distinct
    sql: ${legal_entity_id} ;;
    filters: [is_rejected: "yes"]
    drill_fields: [detail*]
    description: "number of entities with rejected CDD"
  }

  measure: avg_hours_to_complete {
    type: average
    value_format_name: decimal_1
    sql: ${hours_to_complete};;
    drill_fields: [detail*]
    description: "Average number of days it takes to complete a CDD"
  }

  measure: avg_number_of_rejections {
    type: average
    value_format_name: decimal_1
    sql: ${number_rejections};;
    drill_fields: [detail*]
    description: "Average number of rejections per rejected CDD"
  }

  measure: avg_number_of_uploaded_documents {
    type: average
    value_format_name: decimal_1
    sql: ${number_uploaded_documents};;
    drill_fields: [detail*]
    description: "Average number of uploaded documents per submitted CDD"
  }

#}

}
