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
    fields: [booking_link, booking_host_email, host_department, location, status, title, attendees_email_list, zendesk_ticket_link, started_at_time, ended_at_time, booking_duration_time]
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
    label: "Date Aggregation"
    description: "Parameter to use in the dynamic timeframes which lets you have different date aggregations (Date, Week, Month, etc)"
    type: string
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
  }

  dimension: dynamic_timeframe_started_at {
    type: string
    description: "Dynamic timeframe which uses a parameter to track the different date aggregations of the moment the booking started"
    sql:
    CASE
    WHEN {% parameter timeframe_picker %} = 'Date' THEN to_char(${started_at_date})
    WHEN {% parameter timeframe_picker %} = 'Week' THEN to_char(${started_at_week})
    WHEN {% parameter timeframe_picker %} = 'Month' THEN to_char(${started_at_month})
    WHEN {% parameter timeframe_picker %} = 'Quarter' THEN to_char(${started_at_quarter})
    END ;;
  }

#}

##################
#---DIMENSIONS---#
##################

 #{

  dimension: zendesk_ticket_link {
    label: "Zendesk Ticket"
    type: string
    sql: ${zendesk_ticket_id}  ;;
    html: <a href="https://letsdeel.zendesk.com/agent/tickets/{{ value }}" target="_blank"><img src="https://d1eipm3vz40hy0.cloudfront.net/images/logos/zendesk-favicon.ico" height=16 width=16> {{ value }}</a> ;;
    description: "Hyperlink to Zendesk Ticket UI"
  }

  dimension: booking_link {
    label: "Booking Link"
    type: string
    sql: ${booking_id}  ;;
    html:<a href="https://app.cal.com/booking/{{ value }}" target="_blank">📅 {{ value }}</a>;;
    description: "Hyperlink to Cal.com UI"
  }

  dimension:  booking_duration_time{
  label: "Booking Duration"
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
    sql: ${booking_host_email} ;;
    filters: [user_id: "NOT NULL"]
    drill_fields: [user_detail*]
  }

  measure: avg_booking_duration{
    label: "Average Booking Duration"
    type: average
    value_format: "[hh]:mm:ss"
    sql: ${duration_in_seconds} / 86400.0 ;;
    drill_fields: [detail*]
    description: "Average duration for the aggregated bookings"
  }

  measure: median_booking_duration{
    label: "Median Booking Duration"
    type: median
    value_format: "[hh]:mm:ss"
    sql: ${duration_in_seconds} / 86400.0 ;;
    drill_fields: [detail*]
    description: "median duration for the aggregated bookings"
  }

  #}

}
