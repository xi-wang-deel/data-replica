include: "../base/fact_mobility_processes.view.lkml"
view: +fact_mobility_processes {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [case_id,
      process_id,
      gm_agent,
      process_type_name,
      process_status_name,
      is_closed]
  }

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{

  parameter: core_dimensions_parameter {
    group_label: "Core Dimensions"
    type: unquoted
    description: "Parameter field to select a core dimension."
    allowed_value: {
      label: "Total"
      value: "overall_total"
    }

    allowed_value: {
      label: "Process Status"
      value: "process_status_name"
    }

    allowed_value: {
      label: "Process Status Kind"
      value: "process_status_kind"
    }

    allowed_value: {
      label: "Agent"
      value: "agent"
    }

    allowed_value: {
      label: "Process Status Order"
      value: "process_status_order"
    }

    allowed_value: {
      label: "Process Type"
      value: "process_type_name"
    }
  }



  dimension: dynamic_core_dimension {
    group_label: "Core Dimensions"
    type: string
    description: "Uses the relevant dimension based on the field selected in core_dimensions_parameter."
    sql:
    {% if core_dimensions_parameter._parameter_value == 'overall_total' %}
    'Overall Total'
    {% elsif core_dimensions_parameter._parameter_value == 'process_status_name' %}
      ${process_status_name}
    {% elsif core_dimensions_parameter._parameter_value == 'agent' %}
      ${agent}
    {% elsif core_dimensions_parameter._parameter_value == 'process_status_order' %}
      ${process_status_order}
    {% elsif core_dimensions_parameter._parameter_value == 'process_status_kind' %}
      ${process_status_kind}
    {% elsif core_dimensions_parameter._parameter_value == 'process_type_name' %}
      ${process_type_name}
    {% else %}
    NULL
    {% endif %}
    ;;
  }


#}

#######################
#  CUSTOM MEASURES  #
#######################

#{

  measure: number_closed_processes {
    type: count_distinct
    sql: case when ${is_closed} then ${process_id} end ;;
    drill_fields: [detail*]
    description: "Measure for the number of processes that were closed"
  }

  measure: number_decision_processes {
    type: count_distinct
    sql: case when ${is_approved} or ${is_rejected} then ${process_id} end ;;
    drill_fields: [detail*]
    description: "Measure for the number of processes that were finished"
  }

  measure: number_decision_cases {
    type: count_distinct
    sql: case when ${is_approved} or ${is_rejected} then ${case_id} end ;;
    drill_fields: [detail*]
    description: "Measure for the number of cases that were finished"
  }

  measure: number_approved_cases {
    type: count_distinct
    sql:${case_id};;
    filters: [is_approved: "yes"]
    drill_fields: [detail*]
    description: "Measure for the number of cases that were approved"
  }

  measure: number_rejected_cases {
    type: count_distinct
    sql: ${case_id};;
    filters: [is_rejected: "yes"]
    drill_fields: [detail*]
    description: "Measure for the number of cases that were rejected"
  }

  measure: number_approved_processes {
    type: count_distinct
    sql:${process_id};;
    filters: [is_approved: "yes"]
    drill_fields: [detail*]
    description: "Measure for the number of processes that were approved"
  }

  measure: number_rejected_processes {
    type: count_distinct
    sql: ${process_id};;
    filters: [is_rejected: "yes"]
    drill_fields: [detail*]
    description: "Measure for the number of processes that were rejected"
  }

  measure: number_rfe_processes {
    type: count_distinct
    sql: ${process_id} ;;
    filters: [has_rfe: "yes"]
    drill_fields: [detail*]
    description: "Measure for the number of processes that went through the RFE process"
  }

  measure: number_rfe_cases {
    type: count_distinct
    sql: ${case_id} ;;
    filters: [has_rfe: "yes"]
    drill_fields: [detail*]
    description: "Measure for the number of cases that went through the RFE process"
  }

  measure: number_processes_closed_before_eta {
    type: count_distinct
    sql: case when ${is_completed_before_eta} then ${process_id} end ;;
    filters: [is_completed_before_eta: "yes"]
    drill_fields: [detail*]
    description: "Measure for the number of processes that were rejected"
  }

  measure: avg_hours_in_progress {
    type: average
    sql: ${minutes_in_progress} / 60 ;;
    value_format_name: decimal_0
    drill_fields: [detail*]
    description: "Average number of hours it took for our agents to close the case"
  }

  measure: number_positive_closed_processes {
    type: count_distinct
    sql: ${process_id} ;;
    filters: [process_status_kind: "POSITIVE_FINAL"]
    drill_fields: [detail*]
    description: "Measure for the number of processes that were closed in a positive manner"
  }

  measure: number_negative_closed_processes {
    type: count_distinct
    sql: ${process_id} ;;
    filters: [process_status_kind: "NEGATIVE_FINAL"]
    drill_fields: [detail*]
    description: "Measure for the number of processes that were closed in a negative manner"
  }

  measure: number_neutral_closed_processes {
    type: count_distinct
    sql: ${process_id} ;;
    filters: [process_status_kind: "NEUTRAL_FINAL"]
    drill_fields: [detail*]
    description: "Measure for the number of processes that were closed in a neutral manner"
  }


}
