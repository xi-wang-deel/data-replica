include: "/looker/views/dbt_ops/intryc/base/fact_intryc_evaluations.view.lkml"

view: +fact_intryc_evaluations {
  ##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:11/03/21;;
## Updated date:11/03/23;;
## Description:' Table with Playvox evaluations aggregated table. ';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [intryc_ticket_id, zendesk_ticket_id, evaluation_status, workload_name, scorecard_name, evaluator_name, reviewee_name, score, is_passed, completed_at_date ]

  }



#}


########################
#------PARAMETERS------#
########################

#{

parameter: timeframe_picker {
  label: "Date Aggregation"
  type: string
  allowed_value: { value: "Date" }
  allowed_value: { value: "Week" }
  allowed_value: { value: "Month" }
  allowed_value: { value: "Quarter" }
  default_value: "Date"
}

  dimension: dynamic_timeframe_evaluation_created {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${created_at_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${created_at_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${created_at_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${created_at_quarter})
    END ;;
    description: "Dynamic timeframe allowing date agregation in filters - created_at."
  }

dimension: dynamic_timeframe_evaluation_completed {
  type: string
  sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${completed_at_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${completed_at_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${completed_at_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${completed_at_quarter})
    END ;;
  description: "Dynamic timeframe allowing date agregation in filters - completed_at."
}

#}

########################
#---CUSTOM DIMENSIONS---#
########################

#{

  dimension_group: reviewee_cohort_week_number {
    type: duration
    intervals: [week]
    sql_start: ${agent_cohort_starting_flag_raw};;
    sql_end: ${created_at_time};;
    description: "The week age between the Agent finished Onboarding and the tickets creation"
  }


#}

########################
#---CUSTOM MEASURES---#
########################


#{
  measure: count {
    type: count
    drill_fields: [detail*]
  }

  measure: count_distinct_ZD_tickets {
    type: count_distinct
    sql: ${zendesk_ticket_id} ;;
    drill_fields: [detail*]
  }

  measure: avg_score_per_evaluation {
    type: average
    precision: 2
    value_format: "0.0%"
    sql: ${score};;
    drill_fields: [detail*]
  }

  measure: number_of_failed_evaluations {
    type: count
    filters: {
      field: is_passed
      value: "No"
    }
    drill_fields: [detail*]
  }

  measure: number_of_achieved_evaluations {
    type: count
    filters: {
      field: is_passed
      value: "Yes"
    }
    drill_fields: [detail*]
  }

  measure: failure_rate {
    type: number
    value_format: "0.0%"
    sql: ${number_of_failed_evaluations}* 1.0 /NULLIF(${count},0) ;;
  }

#}


}
