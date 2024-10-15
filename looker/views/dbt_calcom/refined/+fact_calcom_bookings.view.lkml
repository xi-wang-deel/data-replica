include: "/looker/views/dbt_calcom/base/fact_calcom_bookings.view.lkml"

view: +fact_calcom_bookings {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:06/07/24;;
## Updated date:06/07/24;;
## Description:' Cal.com refined table to track bookings. ';;

#}


#################
#------SETS------#
##################

#{

  set: detail {
    fields: [booking_link, booking_host_email, host_department, location, status, title, attendees_email_list, zendesk_ticket_link, started_at_time, ended_at_time, booking_duration_time, salesforce_opportunity_id]
  }

  set: user_detail {
    fields: [booking_host_email]
  }

#}

#######################
#------PARAMETERS-----#
#######################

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

  dimension: dynamic_timeframe_started_at {
    label: "Started Dynamic Timeframe"
    group_label: "2 -  Started At Timeframes"
    type: string
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${started_at_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${started_at_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${started_at_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${started_at_quarter})
    END ;;
    description: "Dynamic field that allows diverse timeframes agregation for the field started_at. Insert the Timeframe Aggregation Filter to make it work"

  }

#}

##################
#---DIMENSIONS---#
##################

 #{

  dimension: zendesk_ticket_link {
    label: "Zendesk Ticket"
    group_label: "1 - Booking Details"
    type: string
    sql: ${zendesk_ticket_id}  ;;
    html: <a href="https://letsdeel.zendesk.com/agent/tickets/{{ value }}" target="_blank"><img src="https://d1eipm3vz40hy0.cloudfront.net/images/logos/zendesk-favicon.ico" height=16 width=16> {{ value }}</a> ;;
    description: "Hyperlink to Zendesk Ticket UI"
  }

  dimension: booking_link {
    label: "Booking Link"
    group_label: "1 - Booking Details"
    type: string
    sql: ${booking_id}  ;;
    html:<a href="https://app.cal.com/booking/{{ value }}" target="_blank">📅 {{ value }}</a>;;
    description: "Hyperlink to Cal.com UI"
  }

  dimension:  booking_duration_time{
  label: "Booking Duration"
    group_label: "1 - Booking Details"
  type: number
    value_format: "[hh]:mm:ss"
  sql: ${duration_in_seconds} / 86400.0;;
  description: "Booking Duration in time format"
  }

  #}


##################
#----MEASURES----#
##################

#{

  measure: count {
    type: count
    drill_fields: [detail*]
  }

  measure: count_distinct_hosts {
    type: count_distinct
    group_label: "Hosts"
    sql: ${booking_host_email} ;;
    filters: [user_id: "NOT NULL"]
    drill_fields: [user_detail*]
  }

  measure: avg_booking_duration{
    label: "Average Booking Duration"
    group_label: "Booking"
    type: average
    value_format: "[hh]:mm:ss"
    sql: ${duration_in_seconds} / 86400.0 ;;
    drill_fields: [detail*]
    description: "Average duration for the aggregated bookings"
  }

  measure: median_booking_duration{
    label: "Median Booking Duration"
    group_label: "Booking"
    type: median
    value_format: "[hh]:mm:ss"
    sql: ${duration_in_seconds} / 86400.0 ;;
    drill_fields: [detail*]
    description: "median duration for the aggregated bookings"
  }

  #}

}
