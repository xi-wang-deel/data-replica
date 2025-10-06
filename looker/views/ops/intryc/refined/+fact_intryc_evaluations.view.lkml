include: "../base/fact_intryc_evaluations.view.lkml"

view: +fact_intryc_evaluations {
##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:11/03/21;;
## Updated date:11/03/23;;
## Description:' Table with Intryc evaluations aggregated table. ';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [intryc_ticket_id, zendesk_ticket_id, evaluation_status, completed_evaluation_status , workload_name, sampling_rule_name, scorecard_name, evaluator_name, reviewee_name, score, is_passed, completed_at_date,               evaluation_duration_in_minutes, evaluation_product_question_comment, evaluation_process_question_comment, evaluation_infra_question_comment, evaluation_knowledge_question_comment, evaluation_qa_question_comment, evaluation_other_question_comment]
  }



#}


########################
#------PARAMETERS------#
########################

#{

parameter: timeframe_picker {
  label: "Timeframe Aggregation"
  type: string
  allowed_value: { value: "Date" }
  allowed_value: { value: "Week" }
  allowed_value: { value: "Month" }
  allowed_value: { value: "Quarter" }
  default_value: "Date"
  description: "Filter to define the Dynamic Timeframe aggregation desired. To be Only used with fields indicated as Dynamic Timeframe"
}

  dimension: dynamic_timeframe_evaluation_created {
    label: "Created Dynamic Timeframe"
    group_label: "2 - Created At Timeframes"
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${created_at_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${created_at_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${created_at_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${created_at_quarter})
    END ;;
    description: "Dynamic field that allows diverse timeframes agregation for the field created_at. Insert the Timeframe Aggregation Filter to make it work"
  }

dimension: dynamic_timeframe_evaluation_completed {
  label: "Completed Dynamic Timeframe"
  group_label: "2 - Completed At Timeframes"
  type: string
  sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${completed_at_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${completed_at_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${completed_at_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${completed_at_quarter})
    END ;;
  description: "Dynamic field that allows diverse timeframes agregation for the field completed_at. Insert the Timeframe Aggregation Filter to make it work"
}

#}

########################
#---CUSTOM DIMENSIONS---#
########################

#{

  dimension_group: reviewee_cohort_week_number {
    group_label: "4 - Reviewee"
    type: duration
    intervals: [week]
    sql_start: ${agent_cohort_starting_flag_raw};;
    sql_end: ${created_at_time};;
    description: "The week age between the Agent finished Onboarding and the tickets creation"
  }

  dimension: evaluation_duration_in_minutes {
    group_label: "1 - Evaluation Details"
    type: number
    sql: ${evaluation_duration_in_seconds}/60.0 ;;
    description: "Number of minutes spent on the evaluation by the QA. This means the time they spend on the main evaluations page."
    value_format_name: duration_minutes
  }

  dimension: evaluation_duration_in_hours {
    group_label: "1 - Evaluation Details"
    type: number
    sql: ${evaluation_duration_in_seconds}/3600.0 ;;
    description: "Number of hours spent on the evaluation by the QA. This means the time they spend on the main evaluations page."
    value_format_name: duration_hours
  }

  dimension_group: time_from_zd_ticket_closed_to_evaluation{
  group_label: "1 - Evaluation Details"
    type: duration
    intervals: [minute, hour, day]
    sql_start: coalesce(${zd_ticket_solved_at_date}, ${created_at_date}) ;;
    sql_end: ${created_at_date};;
    description: "Time elapsed between the Zendesk ticket being closed (or solved) and its evaluation. If the tickets solved timestamp is not available for ongoing tickets, the tickets creation time is used as the start point. Useful for understanding how quickly tickets are evaluated after resolution."
  }


#}

########################
#---CUSTOM MEASURES---#
########################


#{
  measure: count {
    label: "Evaluations #"
    group_label: "Count"
    type: count
    drill_fields: [detail*]
  }

  measure: count_distinct_ZD_tickets {
    label: "ZD tickets #"
    group_label: "Count"
    type: count_distinct
    sql: ${zendesk_ticket_id} ;;
    drill_fields: [detail*]
  }

  measure: avg_score_per_evaluation {
    label: "Score Avg"
    group_label: "Score"
    type: average
    precision: 2
    value_format: "0.0%"
    sql: ${score};;
    drill_fields: [detail*]
  }

  measure: number_of_failed_evaluations {
    label: "Failed #"
    group_label: "Score"
    type: count
    filters: {
      field: is_passed
      value: "No"
    }
    drill_fields: [detail*]
  }

  measure: number_of_achieved_evaluations {
    label: "Achieved #"
    group_label: "Score"
    type: count
    filters: {
      field: is_passed
      value: "Yes"
    }
    drill_fields: [detail*]
  }

  measure: failure_rate {
    label: "Failure %"
    group_label: "Score"
    type: number
    value_format: "0.0%"
    sql: ${number_of_failed_evaluations}* 1.0 /NULLIF(${count},0) ;;
  }

  measure: avg_evaluation_duration_in_seconds {
    label: "Avg Duration in Seconds"
    group_label: "Evaluation Duration"
    type: average
    sql: ${evaluation_duration_in_seconds} ;;
    #value_format_name: duration_seconds
  }

  measure: avg_evaluation_duration_in_minutes {
    label: "Avg Duration in Minutes"
    group_label: "Evaluation Duration"
    type: average
    sql: ${evaluation_duration_in_minutes} ;;
    value_format_name: duration_minutes
  }

  measure: avg_evaluation_duration_in_hours {
    label: "Avg Duration in Hours"
    group_label: "Evaluation Duration"
    type: average
    sql: ${evaluation_duration_in_hours} ;;
    value_format_name: duration_hours
  }

  measure: avg_time_from_zd_ticket_closed_to_evaluation_minutes {
  label: "Avg Minutes from ZD Ticket Closed to Evaluation"
  group_label: "Time between Ticket Closed & Evaluation"
  type: average
  sql: ${minutes_time_from_zd_ticket_closed_to_evaluation} ;;
  value_format_name: decimal_2
}

  measure: avg_time_from_zd_ticket_closed_to_evaluation_hours {
      label: "Avg Hs from ZD Ticket Closed to Evaluation"
      group_label: "Time between Ticket Closed & Evaluation"
      type: average
      sql: ${hours_time_from_zd_ticket_closed_to_evaluation} ;;
      value_format_name: decimal_2
  }

    measure: avg_time_from_zd_ticket_closed_to_evaluation_days {
      label: "Avg Days from ZD Ticket Closed to Evaluation"
      group_label: "Time between Ticket Closed & Evaluation"
      type: average
      sql: ${days_time_from_zd_ticket_closed_to_evaluation} ;;
      value_format_name: decimal_2
    }

#}


}
