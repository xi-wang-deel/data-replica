include: "/looker/views/dbt_eor/base/eor_employee_onboarding_escalations.view.lkml"
view: +eor_employee_onboarding_escalations {


##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MACIEJ_SZTURO' ;;
## Created date:11/03/23;;
## Updated date:11/03/23;;
## Description: This table contains details on all events in which an onboarding flow was escalated from GSC to HRX.;;

#}


##################
#---PARAMETERS---#
##################

#{

  parameter: timeframe_picker {
    label: "Date Aggregation"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    default_value: "Date"
  }

#}

############
#---SETS---#
############

#{

  set: detail {
    fields: [contract.contract_oid,
      contract.admin_dash_link,
      escalation_event_id,
      onboarding_flow_id,
      escalation_reporter_email,
      escalation_status,
      leading_event_name,
      resolution_event_name,
      leading_event_time,
      resolution_time,
      return_time,
      return_reason,
      hours_from_event_start_to_escalation,
      hours_from_escalation_to_return_or_resolution,
      hours_from_return_to_resolution
    ]
  }

#}

#########################
#---CUSTOM DIMENSIONS---#
#########################

#{

  dimension: dynamic_timeframe_escalated {
    type: string
    sql:
      case
        when {% parameter timeframe_picker %} = 'Date' THEN ${escalation_date}
        when {% parameter timeframe_picker %} = 'Week' THEN ${escalation_week}
        when {% parameter timeframe_picker %} = 'Month' THEN ${escalation_month}
      end ;;
    description: "Dynamic timeframe allowing date agregation in filters - escalation date."
  }

  dimension: hours_from_event_start_to_escalation {
    type: number
    label: "Duration of task before escalation [hours]"
    group_label: "Processing times"
    sql: datediff('minutes', ${leading_event_time}, ${escalation_time})/ 60;;
    value_format_name: duration_hours
    description: "Time difference in hours between event start and escalation. Duration of task before escalation [hours]."
  }

  dimension: hours_from_escalation_to_return_or_resolution {
    type: number
    label: "Duration of escalation [hours]"
    group_label: "Processing times"
    sql: datediff('minutes', ${escalation_time}, coalesce(${return_time}, ${resolution_time})) / 60;;
    value_format_name: duration_hours
    description: "Time difference in hours between escalation and resolution or deescalation. Duration of escalation [hours]."
  }

  dimension: hours_from_return_to_resolution {
    type: number
    label: "Duration of task after deescalation [hours]"
    group_label: "Processing times"
    sql: iff(${return_time} <= ${resolution_time}, datediff('minutes', ${return_time}, ${resolution_time}) / 60, null) ;;
    value_format_name: duration_hours
    description: "Time difference in hours between event start and escalation. Duration of task after deescalation [hours]."
  }

#}

#################
#--- MEASURES ---#
#################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

  measure: avg_hours_from_event_start_to_escalation {
    type: average
    label: "AVG Duration of task before escalation [hours]"
    group_label: "Processing times"
    sql:  ${hours_from_event_start_to_escalation} ;;
    drill_fields: [detail*]
    value_format_name: duration_hours
    description: "AVG Time difference in hours between event start and escalation. Duration of task before escalation [hours]."
  }

  measure: avg_hours_from_escalation_to_return_or_resolution {
    type: average
    label: "AVG Duration of escalation [hours]"
    group_label: "Processing times"
    sql:  ${hours_from_escalation_to_return_or_resolution} ;;
    drill_fields: [detail*]
    value_format_name: duration_hours
    description: "AVG Time difference in hours between escalation and resolution or deescalation. Duration of escalation [hours]."
  }

  measure: avg_hours_from_return_to_resolution {
    type: average
    label: "AVG Duration of task after deescalation [hours]"
    group_label: "Processing times"
    sql:  ${hours_from_return_to_resolution} ;;
    drill_fields: [detail*]
    value_format_name: duration_hours
    description: "AVG Time difference in hours between event start and escalation. Duration of task after deescalation [hours]."
  }

  measure: median_hours_from_event_start_to_escalation {
    type: number
    label: "Median Duration of task before escalation [hours]"
    group_label: "Processing times"
    sql:  median(${hours_from_event_start_to_escalation}) ;;
    drill_fields: [detail*]
    value_format_name: duration_hours
    description: "Median Time difference in hours between event start and escalation. Duration of task before escalation [hours]."
  }

  measure: median_hours_from_escalation_to_return_or_resolution {
    type: number
    label: "Median Duration of escalation [hours]"
    group_label: "Processing times"
    sql:  median(${hours_from_escalation_to_return_or_resolution}) ;;
    drill_fields: [detail*]
    value_format_name: duration_hours
    description: "Median Time difference in hours between escalation and resolution or deescalation. Duration of escalation [hours]."
  }

  measure: median_hours_from_return_to_resolution {
    type: number
    label: "Median Duration of task after deescalation [hours]"
    group_label: "Processing times"
    sql:  median(${hours_from_return_to_resolution}) ;;
    drill_fields: [detail*]
    value_format_name: duration_hours
    description: "Median Time difference in hours between event start and escalation. Duration of task after deescalation [hours]."
  }

#}

#########################################
#---DUMMY MEASURES - FOR DRILL DOWN SETS---#
#########################################

#{
#}

}
