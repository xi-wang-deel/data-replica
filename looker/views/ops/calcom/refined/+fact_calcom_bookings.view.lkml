include: "../base/fact_calcom_bookings.view.lkml"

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
    fields: [booking_link, booking_host_email, host_department, location, status, title, attendees_email_list, zendesk_ticket_link, started_at_time, ended_at_time, booking_duration_time, salesforce_opportunity_id, is_host_absent, is_attendee_absent, cancellation_reason, cancellation_category, cancelled_by_email, cancelled_by_role, is_cancelled, is_rescheduled, is_cancelled_by_host, is_cancelled_by_guest, booking_lead_time_category]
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
    sql: ${booking_uid}  ;;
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

  dimension: cancellation_category {
    group_label: "4 - Cancellation & Rescheduling"
    type: string
    sql: ${TABLE}.cancellation_category ;;
    description: "Categorized cancellation reason (e.g., Test/Internal, Rescheduling, Issue Resolved, etc.)."
  }

  dimension: cancelled_by_role {
    group_label: "4 - Cancellation & Rescheduling"
    type: string
    sql: ${TABLE}.cancelled_by_role ;;
    description: "Role of the person who cancelled the booking (Host or Guest)."
  }

  dimension: rescheduled_by_role {
    group_label: "4 - Cancellation & Rescheduling"
    type: string
    sql: ${TABLE}.rescheduled_by_role ;;
    description: "Role of the person who rescheduled the booking (Host or Guest)."
  }

  dimension: attendance_status {
    group_label: "5 - Attendance Status"
    type: string
    sql: CASE
           WHEN ${TABLE}.is_host_absent AND ${TABLE}.is_attendee_absent THEN 'Both Absent'
           WHEN ${TABLE}.is_host_absent THEN 'Host Absent'
           WHEN ${TABLE}.is_attendee_absent THEN 'Attendee Absent'
           ELSE 'Both Present'
         END ;;
    description: "Overall attendance status showing who was absent from the meeting."
  }

  dimension: booking_lead_time_days {
    group_label: "7 - Timing Analysis"
    type: number
    sql: ${TABLE}.booking_lead_time_days ;;
    description: "Number of days between booking creation and meeting start."
  }

  dimension: meeting_hour {
    group_label: "7 - Timing Analysis"
    type: number
    sql: ${TABLE}.meeting_hour ;;
    description: "Hour of day the meeting is set to begin (0-23)."
  }

  dimension: meeting_day_of_week {
    group_label: "7 - Timing Analysis"
    type: number
    sql: ${TABLE}.meeting_day_of_week ;;
    description: "Day of week the meeting is set to begin (0=Sunday, 1=Monday, etc.)."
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
    filters: [calcom_user_id: "NOT NULL"]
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

  measure: count_cancelled {
    label: "Count of Cancelled Bookings"
    group_label: "Booking"
    type: count
    filters: [is_cancelled: "yes"]
    drill_fields: [detail*]
    description: "Number of bookings that ended up being cancelled."
  }

  measure: count_rescheduled {
    label: "Count of Rescheduled Bookings"
    group_label: "Booking"
    type: count
    filters: [is_rescheduled: "yes"]
    drill_fields: [detail*]
    description: "Number of bookings marked as rescheduled."
  }

  measure: cancel_rate {
    label: "Cancellation Rate"
    group_label: "Booking"
    type: number
    sql: ${count_cancelled} / NULLIF(${count},0);;
    value_format: "0.0%"
    drill_fields: [detail*]
    description: "Ratio of cancelled bookings to total bookings."
  }

  measure: reschedule_rate {
    label: "Reschedule Rate"
    group_label: "Booking"
    type: number
    sql: ${count_rescheduled} / NULLIF(${count},0);;
    value_format: "0.0%"
    drill_fields: [detail*]
    description: "Percentage of bookings that were rescheduled."
  }

  measure: avg_lead_time_days {
    label: "Average Lead Time (Days)"
    group_label: "Booking"
    type: average
    sql: ${booking_lead_time_days};;
    drill_fields: [detail*]
    description: "Average number of days between booking creation and meeting start."
  }

  measure: median_lead_time_days {
    label: "Median Lead Time (Days)"
    group_label: "Booking"
    type: median
    sql: ${booking_lead_time_days};;
    drill_fields: [detail*]
    description: "Median number of days between booking creation and meeting start."
  }

  measure: count_host_absent {
    label: "Count of Host Absent"
    group_label: "Attendance"
    type: count
    filters: [is_host_absent: "yes"]
    drill_fields: [detail*]
    description: "Number of bookings where the host was marked as absent."
  }

  measure: count_attendee_absent {
    label: "Count of Attendee Absent"
    group_label: "Attendance"
    type: count
    filters: [is_attendee_absent: "yes"]
    drill_fields: [detail*]
    description: "Number of bookings where the attendee was marked as absent."
  }

  measure: count_both_absent {
    label: "Count of Both Absent"
    group_label: "Attendance"
    type: count
    filters: [is_host_absent: "yes", is_attendee_absent: "yes"]
    drill_fields: [detail*]
    description: "Number of bookings where both host and attendee were marked as absent."
  }

  measure: count_any_absent {
    label: "Count of Any Absent"
    group_label: "Attendance"
    type: count
    filters: [attendance_status: "-Both Present"]
    drill_fields: [detail*]
    description: "Number of bookings where at least one participant (host or attendee) was absent."
  }

  measure: host_absence_rate {
    label: "Host Absence Rate"
    group_label: "Attendance"
    type: number
    value_format: "0.0%"
    sql: ${count_host_absent} / NULLIF(${count}, 0) ;;
    description: "Percentage of bookings where the host was marked as absent."
  }

  measure: attendee_absence_rate {
    label: "Attendee Absence Rate"
    group_label: "Attendance"
    type: number
    value_format: "0.0%"
    sql: ${count_attendee_absent} / NULLIF(${count}, 0) ;;
    drill_fields: [detail*]
    description: "Percentage of bookings where the attendee was marked as absent."
  }

  measure: any_absence_rate {
    label: "Any Absence Rate"
    group_label: "Attendance"
    type: number
    value_format: "0.0%"
    sql: ${count_any_absent} / NULLIF(${count}, 0) ;;
    drill_fields: [detail*]
    description: "Percentage of bookings where at least one participant was absent."
  }

  # Combined measures for analysis
  measure: absence_by_cancellation_rate {
    label: "Absence Rate for Non-cancelled"
    group_label: "Attendance"
    type: number
    value_format: "0.0%"
    sql: SUM(CASE WHEN ${TABLE}.is_cancelled = FALSE AND (${TABLE}.is_host_absent = TRUE OR ${TABLE}.is_attendee_absent = TRUE) THEN 1 ELSE 0 END) / NULLIF(SUM(CASE WHEN ${TABLE}.is_cancelled = FALSE THEN 1 ELSE 0 END), 0) ;;
    drill_fields: [detail*]
    description: "Percentage of non-cancelled bookings that had at least one absent participant."
  }

  #}

}
