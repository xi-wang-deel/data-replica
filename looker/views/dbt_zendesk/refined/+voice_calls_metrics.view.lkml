include: "/looker/views/dbt_zendesk/base/voice_calls_metrics.view.lkml"
view: +voice_calls_metrics {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:12/14/23;;
## Updated date:12/14/24;;
## Description:' 'Voice Call Metrics Extended;;

#}

##################
#------SETS------#
##################

#{
  set: call_detail {
    fields: [ticket_link, created_time, agent_name, call_category_type, completion_status, duration, hold_time]
  }

  set: first_call_detail {
    fields: [ticket_link, created_time, tickets.created_time,agent_name, call_category_type, completion_status, duration, minutes_from_ticket_creation_to_first_call]
  }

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
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

  dimension: dynamic_timeframe_call_created {
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${created_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${created_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${created_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${created_quarter})
    END ;;
    description: "Dynamic timeframe allowing date agregation in filters - created_at."
  }

#}

##################
#---DIMENSIONS---#
##################

#{
  dimension: ticket_link {
    type: string
    sql: ${ticket_id} ;;
    html: <a href="https://letsdeel.zendesk.com/agent/tickets/{{ value }}" target="_blank"><img src="https://d1eipm3vz40hy0.cloudfront.net/images/logos/zendesk-favicon.ico" height=16 width=16> {{ value }}</a> ;;
  }

  dimension_group: time_from_ticket_creation_to_first_call{
    group_label: "Call Metrics"
    type: duration
    intervals: [minute,hour,day]
    sql_start: ${tickets.created_raw} ;;
    sql_end: ${created_raw};;
    description:  "Time it took from the ticket creation until the first call to the user was made"
  }

  dimension: minutes_from_ticket_creation_to_first_call{
    group_label: "Call Metrics"
    type: number
    value_format: "[hh]:mm:ss"
    sql: iff( ${call_category_type} = 'New', datediff( minute,${tickets.created_raw}, ${created_raw}), null);;
    description:  "Minutes it took from the ticket creation until the first call to the user was made"
  }

  dimension: is_call_outbound_completed {
    group_label: "Call Details"
    type: yesno
    sql: ${direction} = 'outbound' and ${completion_status} = 'completed' ;;
  }


#}

##################
#---MEASURES---  #
##################

#{

  measure: count_calls {
    type: count
    drill_fields: [call_detail*]
  }

  measure: count_calls_completed {
    group_label: "Call Metrics"
    type: count
    filters: [is_call_outbound_completed: "Yes"]
    drill_fields: [call_detail*]
    description: "Count of Outbound Completed Calls"
  }

  measure: median_calls_duration_minutes {
    group_label: "Call Metrics"
    type: number
    value_format: "[hh]:mm:ss"
    sql: median(${duration}) ;;
    drill_fields: [call_detail*]
    #value_format_name: duration_minutes
  }

  measure: median_calls_hold_time_minutes {
    group_label: "Call Metrics"
    type: number
    value_format: "[hh]:mm:ss"
    sql: median(${hold_time}) ;;
    drill_fields: [call_detail*]
    #value_format_name: duration_minutes
  }

  measure: median_minutes_from_ticket_creation_to_first_call {
    group_label: "Call Metrics"
    type: median
    sql: ${minutes_from_ticket_creation_to_first_call};;
    filters: [call_category_type: "New"]
    drill_fields: [first_call_detail*]
    #value_format_name: duration_minutes
  }

#}


   }
