include: "../base/fact_mobility_feature_adoption.view.lkml"
view: +fact_mobility_feature_adoption {

##################
#------SETS------#
##################

#{
  set: detail {
    fields: [process_id, case_id, reporting_date, event_name]
  }

#}

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{

  dimension: is_feature_adopted_on_date {
    type: yesno
    sql: ${adoption_status} = 1;;
    description: "Boolean for the feature being adopted on that specific date"
  }

  dimension: is_feature_adopted {
    type: yesno
    sql: ${overall_adoption_status} = 1;;
    description: "Boolean for the feature being adopted overall"
  }

#}

#######################
#  CUSTOM MEASURES  #
#######################

#{

  measure: number_cases {
    type: count_distinct
    sql: ${case_id} ;;
    drill_fields: [detail*]
    group_label: "Case Feature Metrics"
    description: "Measure for the number of cases"
  }

  measure: number_active_cases {
    type: count_distinct
    sql: ${case_id} ;;
    drill_fields: [detail*]
    filters: [is_active_case_on_date: "Yes"]
    group_label: "Case Feature Metrics"
    description: "Measure for the number of active cases on date"
  }

  measure: number_adopted_cases {
    type: count_distinct
    sql: ${case_id} ;;
    drill_fields: [detail*]
    filters: [is_feature_adopted_on_date: "Yes", is_active_case_on_date: "Yes"]
    group_label: "Case Feature Metrics"
    description: "Measure for the number of cases with adopted feature"
  }

  measure: case_adoption_rate {
    sql: div0(${number_adopted_cases}, ${number_active_cases}) ;;
    drill_fields: [detail*]
    value_format_name: percent_0
    group_label: "Case Feature Metrics"
    description: "Measure for the number of cases with adopted feature over the total number of active cases"
  }

  measure: number_processes {
    type: count_distinct
    sql: ${process_id} ;;
    drill_fields: [detail*]
    group_label: "Process Feature Metrics"
    description: "Measure for the number of cases"
  }

  measure: number_active_processes {
    type: count_distinct
    sql: ${process_id} ;;
    drill_fields: [detail*]
    filters: [is_active_case_on_date: "Yes"]
    group_label: "Process Feature Metrics"
    description: "Measure for the number of active cases on date"
  }

  measure: number_adopted_processes {
    type: count_distinct
    sql: ${process_id} ;;
    drill_fields: [detail*]
    filters: [is_feature_adopted_on_date: "Yes", is_active_case_on_date: "Yes"]
    group_label: "Process Feature Metrics"
    description: "Measure for the number of processes with adopted feature"
  }

  measure: process_adoption_rate {
    sql: div0(${number_adopted_processes}, ${number_active_processes}) ;;
    drill_fields: [detail*]
    value_format_name: percent_0
    group_label: "Process Feature Metrics"
    description: "Measure for the number of processes with adopted feature over the total number of active cases"
  }

  measure: number_events {
    type: sum
    sql: ${event_count} ;;
    drill_fields: [detail*]
    description: "Measure for the number of events performed on a specific date"
  }

}
