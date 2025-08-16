view: fact_pms_cycle_state_summary {
  label: "fact_pms_cycle_state_summary"
  sql_table_name:
   -- if dev -- dev_analytics.payroll.fact_pms_cycle_state_summary
   -- if prod -- analytics.payroll.fact_pms_cycle_state_summary
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:Joao Ducatti ;;
## Created date: 2025-08-15;;
## Updated date: 2025-08-15;;
## Description: 'Aggregated fact table at the cycle_id level containing metrics for state transitions';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: cycle_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.cycle_id ;;
    description: "The cycle ID"
  }

  dimension: state_path {
    type: string
    sql: ${TABLE}.state_path ;;
    description: "Concatenated string representing the sequence of state order values for the cycle,
    arranged chronologically based on the event sequence column.
    Each digit corresponds to the state's sequence number, and the string captures
    the complete path the cycle followed, including both forward advancements and reversions."
  }


#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    type: count
  }

  measure: minutes_inputs_submitted {
    type: average
    value_format_name: decimal_2
    group_label: "State Durations"
    sql: ${TABLE}.minutes_inputs_submitted ;;
    description: "Duration in minutes the cycle spent in the INPUTS SUBMITTED state"
  }

  measure: minutes_processing {
    type: average
    value_format_name: decimal_2
    group_label: "State Durations"
    sql: ${TABLE}.minutes_processing ;;
    description: "Duration in minutes the cycle spent in the PROCESSING state"
  }

  measure: minutes_pending_review {
    type: average
    value_format_name: decimal_2
    group_label: "State Durations"
    sql: ${TABLE}.minutes_pending_review ;;
    description: "Duration in minutes the cycle spent in the PENDING REVIEW state"
  }

  measure: minutes_pending_approval {
    type: average
    value_format_name: decimal_2
    group_label: "State Durations"
    sql: ${TABLE}.minutes_pending_approval ;;
    description: "Duration in minutes the cycle spent in the PENDING APPROVAL state"
  }

  measure: minutes_pending_outputs {
    type: average
    value_format_name: decimal_2
    group_label: "State Durations"
    sql: ${TABLE}.minutes_pending_outputs ;;
    description: "Duration in minutes the cycle spent in the PENDING OUTPUTS state"
  }

  measure: minutes_inputs_submitted_to_processing {
    type: average
    value_format_name: decimal_2
    group_label: "State Transition Durations"
    sql: ${TABLE}.minutes_inputs_submitted_to_processing ;;
    description: "Duration in minutes the cycle spent in all transitions from INPUTS SUBMITTED to PROCESSING state"
  }

  measure: minutes_processing_to_pending_review {
    type: average
    value_format_name: decimal_2
    group_label: "State Transition Durations"
    sql: ${TABLE}.minutes_processing_to_pending_review ;;
    description: "Duration in minutes the cycle spent in all transitions from PROCESSING to PENDING REVIEW state"
  }

  measure: minutes_pending_review_to_pending_approval {
    type: average
    value_format_name: decimal_2
    group_label: "State Transition Durations"
    sql: ${TABLE}.minutes_pending_review_to_pending_approval ;;
    description: "Duration in minutes the cycle spent in all transitions from PENDING REVIEW to PENDING APPROVAL state"
  }

  measure: minutes_pending_approval_to_pending_outputs {
    type: average
    value_format_name: decimal_2
    group_label: "State Transition Durations"
    sql: ${TABLE}.minutes_pending_approval_to_pending_outputs ;;
    description: "Duration in minutes the cycle spent in all transitions from PENDING APPROVAL to PENDING OUTPUTS state"
  }

  measure: minutes_pending_outputs_to_completed {
    type: average
    value_format_name: decimal_2
    group_label: "State Transition Durations"
    sql: ${TABLE}.minutes_pending_outputs_to_completed ;;
    description: "Duration in minutes the cycle spent in all transitions from PENDING OUTPUTS to COMPLETED state"
  }

  measure: count_inputs_submitted_to_gathering_inputs {
    type: average
    value_format_name: decimal_2
    group_label: "Count Transitions"
    sql: ${TABLE}.count_inputs_submitted_to_gathering_inputs ;;
    description: "Count of transitions from INPUTS SUBMITTED to GATHERING INPUTS within the cycle"
  }

  measure: count_processing_to_gathering_inputs {
    type: average
    value_format_name: decimal_2
    group_label: "Count Transitions"
    sql: ${TABLE}.count_processing_to_gathering_inputs ;;
    description: "Count of transitions from PROCESSING to GATHERING INPUTS within the cycle"
  }

  measure: count_pending_review_to_gathering_inputs {
    type: average
    value_format_name: decimal_2
    group_label: "Count Transitions"
    sql: ${TABLE}.count_pending_review_to_gathering_inputs ;;
    description: "Count of transitions from PENDING REVIEW to GATHERING INPUTS within the cycle"
  }

  measure: count_pending_review_to_processing {
    type: average
    value_format_name: decimal_2
    group_label: "Count Transitions"
    sql: ${TABLE}.count_pending_review_to_processing ;;
    description: "Count of transitions from PENDING REVIEW to PROCESSING within the cycle"
  }

  measure: count_pending_approval_to_processing {
    type: average
    value_format_name: decimal_2
    group_label: "Count Transitions"
    sql: ${TABLE}.count_pending_approval_to_processing ;;
    description: "Count of transitions from PENDING APPROVAL to PROCESSING within the cycle"
  }

  measure: count_pending_outputs_to_processing {
    type: average
    value_format_name: decimal_2
    group_label: "Count Transitions"
    sql: ${TABLE}.count_pending_outputs_to_processing ;;
    description: "Count of transitions from PENDING OUTPUTS to PROCESSING within the cycle"
  }

  measure: count_completed_to_processing {
    type: average
    value_format_name: decimal_2
    group_label: "Count Transitions"
    sql: ${TABLE}.count_completed_to_processing ;;
    description: "Count of transitions from COMPLETED to PROCESSING within the cycle"
  }

  measure: count_any_state_to_deactivated {
    type: average
    value_format_name: decimal_2
    group_label: "Count Transitions"
    sql: ${TABLE}.count_any_state_to_deactivated ;;
    description: "Count of transitions from any state to DEACTIVATED within the cycle"
  }

  measure: count_any_state_to_canceled {
    type: average
    value_format_name: decimal_2
    group_label: "Count Transitions"
    sql: ${TABLE}.count_any_state_to_canceled ;;
    description: "Count of transitions from any state to CANCELED within the cycle"
  }

  measure: count_deactivated_to_previous_state {
    type: average
    value_format_name: decimal_2
    group_label: "Count Transitions"
    sql: ${TABLE}.count_deactivated_to_previous_state ;;
    description: "Count of transitions from DEACTIVATED to any other state, except CANCELLED, within the cycle"
  }

  measure: count_canceled_to_previous_state {
    type: average
    value_format_name: decimal_2
    group_label: "Count Transitions"
    sql: ${TABLE}.count_canceled_to_previous_state ;;
    description: "Count of transitions from CANCELED to any other state within the cycle"
  }

  measure: total_transition_elapsed_minutes {
    type: average
    value_format_name: decimal_2
    group_label: "Total metrics"
    sql: ${TABLE}.total_transition_elapsed_minutes ;;
    description: "Total time the cycle spent to go from the first to the last PMS state"
  }

  measure: count_transitions {
    type: average
    value_format_name: decimal_2
    group_label: "Total metrics"
    sql: ${TABLE}.count_transitions ;;
    description: "Total number of state transitions per cycle"
  }

#}

}
