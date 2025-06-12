include: "../base/fact_mobility_process_stages.view.lkml"
view: +fact_mobility_process_stages {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [process_id,
      process_status_name,
      minutes_in_status]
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

#{

  measure: count {
    type: count
    description: "Count of all the stages"
  }

  measure: number_processes {
    type: count_distinct
    sql: ${process_id};;
    drill_fields: [detail*]
    description: "Measure for the number of processes"
    group_label: "Aggregated Process Stage Dimensions"
  }

  measure: number_breached_stages {
    type: count_distinct
    sql: ${process_stage_id};;
    filters: [is_sla_breached: "Yes"]
    drill_fields: [detail*]
    description: "Measure for the number of stages that breached sla"
    group_label: "Aggregated Process Stage Dimensions"
  }

  measure: avg_hours_in_status {
    type: average
    sql: ${minutes_in_status} / 60 ;;
    value_format_name: decimal_0
    drill_fields: [detail*]
    description: "Average number of hours it took for our agents to move the case to the next status, or hours it has been in the current status"
    group_label: "Aggregated Process Stage Dimensions"
  }

  measure: avg_days_in_status {
    type: average
    sql: ${minutes_in_status} / 1440 ;;
    value_format_name: decimal_0
    drill_fields: [detail*]
    description: "Average number of days it took for our agents to move the case to the next status, or days it has been in the current status"
    group_label: "Aggregated Process Stage Dimensions"
  }

}
