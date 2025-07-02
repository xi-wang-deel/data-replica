view: fact_calcom_bookings {
  sql_table_name:
   -- if dev -- dev_analytics.ops.fact_calcom_bookings
   -- if prod -- analytics.ops.fact_calcom_bookings
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:06/07/24;;
## Updated date:06/07/24;;
## Description:' Cal.com mart table to track bookings. ';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: booking_id {
    group_label: "1 - Booking Details"
    type: string
    sql: ${TABLE}.booking_id ;;
    description: "Unique identifier for each booking."
  }

  dimension: booking_uid {
    hidden: yes
    group_label: "1 - Booking Details"
    label: "Submission Booking ID"
    type: string
    sql: ${TABLE}.booking_uid ;;
    description: "The booking ID the form submission is linked to."
  }

  dimension: event_type_id {
    group_label: "1 - Booking Details"
    type: number
    sql: ${TABLE}.event_type_id ;;
    description: "Identifier for the type of event associated with the booking."
  }

  dimension: calcom_user_id {
    hidden: yes
    type: number
    sql: ${TABLE}.calcom_user_id ;;
    description: "Unique identifier for the Calcom user who made the booking."
  }

  dimension: zendesk_ticket_id {
    hidden: yes
    type: number
    sql: ${TABLE}.zendesk_ticket_id ;;
    description: "Identifier linking the booking to a corresponding Zendesk ticket."
  }

  dimension: title {
    group_label: "1 - Booking Details"
    type: string
    sql: ${TABLE}.title ;;
    description: "Title or subject of the booking."
  }

  dimension: additional_notes {
    group_label: "1 - Booking Details"
    type: string
    sql: ${TABLE}.additional_notes ;;
    description: "Description or notes associated with the booking."
  }

  dimension: status {
    group_label: "1 - Booking Details"
    type: string
    sql: ${TABLE}.status ;;
    description: "Current status of the booking (e.g., accepted, cancelled, rejected, awaiting host, pending)."
  }

  dimension: booking_host_email {
    group_label: "3 - Host Details"
    type: string
    sql: ${TABLE}.booking_host_email ;;
    description: "Email or identifier of the person who created the booking."
  }

  dimension: booking_host_name {
    group_label: "3 - Host Details"
    type: string
    sql: ${TABLE}.booking_host_name ;;
    description: "Name or identifier of the person who created the booking."
  }

  dimension: booking_team_name {
    group_label: "3 - Host Details"
    type: string
    sql: ${TABLE}.booking_team_name ;;
    description: "This field represents the name of the team assigned to the call invite in the booking. It is extracted from the `team` field within the JSON object associated with the booking event."
  }

  dimension: location {
    group_label: "1 - Booking Details"
    type: string
    sql: ${TABLE}.location ;;
    description: "Details about the location of the booking, indicating where the booked event or meeting will take place."
  }

  dimension: location_details {
    group_label: "1 - Booking Details"
    type: string
    sql: ${TABLE}.location_details ;;
    description: "Additional details about the location of the booking, offering more specific information about the booked venue or meeting place."
  }

  dimension: salesforce_opportunity_id {
    label: "Salesforce Opportunity ID"
    group_label: "1 - Booking Details"
    type: string
    sql: ${TABLE}.salesforce_opportunity_id ;;
    description: " The Salesforce Opportunity associated with the call, primarily used by the Deal Desk team."
  }

  dimension: problem_statement {
    label: "Problem Statement"
    group_label: "1 - Booking Details"
    type: string
    sql: ${TABLE}.problem_statement ;;
    description: " This field captures the core issue or user challenge that the booking is intended to address. It reflects the primary reason a user is scheduling a meeting, often related to support, onboarding, or a specific product concern.."
  }

  dimension: expected_outcome {
    label: "Expected Outcome"
    group_label: "1 - Booking Details"
    type: string
    sql: ${TABLE}.expected_outcome ;;
    description: " This field describes what the user hopes to achieve or resolve through the meeting. It provides context on user intent and helps assess whether the meeting objectives align with the problem statement.."
  }

  dimension: attendees_email_list {
    group_label: "3 - Attendees Details"
    type: string
    sql: ${TABLE}.attendees_email_list ;;
    description: "List of attendees' emails for the booking."
  }

  dimension: attendees_name_list {
    group_label: "3 - Attendees Details"
    type: string
    sql: ${TABLE}.attendees_name_list ;;
    description: "List of attendees for the booking, typically including their names."
  }

  dimension: requestor_email_id {
    group_label: "3 - Attendees Details"
    type: string
    hidden: yes
    sql: ${TABLE}.requestor_email_id ;;
  }

  dimension: cancellation_reason {
    group_label: "4 - Cancellation & Rescheduling"
    type: string
    sql: ${TABLE}.cancellation_reason ;;
    description: "The reason provided when a booking is cancelled."
  }

  dimension: cancellation_category {
    group_label: "4 - Cancellation & Rescheduling"
    type: string
    sql: ${TABLE}.cancellation_category ;;
    description: "Categorized cancellation reason (Spam, Test/Internal, Rescheduling, Issue Resolved, etc.)."
  }

  dimension: cancelled_by_email {
    group_label: "4 - Cancellation & Rescheduling"
    type: string
    sql: ${TABLE}.cancelled_by_email ;;
    description: "The email address of the user who cancelled the booking."
  }

  dimension: cancelled_by_role {
    group_label: "4 - Cancellation & Rescheduling"
    type: string
    sql: ${TABLE}.cancelled_by_role ;;
    description: "Role of the person who cancelled the booking (Host or Guest)."
  }

  dimension: rescheduled_by_email {
    group_label: "4 - Cancellation & Rescheduling"
    type: string
    sql: ${TABLE}.rescheduled_by_email ;;
    description: "The email address of the user who rescheduled the booking."
  }

  dimension: rescheduled_by_role {
    group_label: "4 - Cancellation & Rescheduling"
    type: string
    sql: ${TABLE}.rescheduled_by_role ;;
    description: "Role of the person who rescheduled the booking (Host or Guest)."
  }

  dimension: reschedule_reason {
    group_label: "4 - Cancellation & Rescheduling"
    type: string
    sql: ${TABLE}.reschedule_reason ;;
    description: "The reason provided when a booking is rescheduled."
  }

  dimension: rescheduled_from_u_id {
    group_label: "4 - Cancellation & Rescheduling"
    label: "Rescheduled From Booking ID"
    type: string
    sql: ${TABLE}.rescheduled_from_u_id ;;
    description: "The ID of the original booking when this one is the result of a reschedule."
  }

  dimension: is_host_absent {
    group_label: "5 - Attendance Status"
    type: yesno
    sql: ${TABLE}.is_host_absent ;;
    description: "A boolean flag indicating whether the host was marked absent from the meeting."
  }

  dimension: is_attendee_absent {
    group_label: "5 - Attendance Status"
    type: yesno
    sql: ${TABLE}.is_attendee_absent ;;
    description: "A boolean flag indicating whether the attendee was marked absent from the meeting."
  }

  dimension: is_cancelled {
    group_label: "6 - Status Flags"
    type: yesno
    sql: ${TABLE}.is_cancelled ;;
    description: "Boolean flag indicating if the booking was cancelled."
  }

  dimension: is_rescheduled {
    group_label: "6 - Status Flags"
    type: yesno
    sql: ${TABLE}.is_rescheduled ;;
    description: "Boolean flag indicating if the booking was rescheduled."
  }

  dimension: is_rescheduled_booking {
    group_label: "6 - Status Flags"
    label: "Is Result of Reschedule"
    type: yesno
    sql: ${TABLE}.is_rescheduled_booking ;;
    description: "Boolean flag indicating if this booking is the result of a reschedule."
  }

  dimension: is_cancelled_by_host {
    group_label: "6 - Status Flags"
    type: yesno
    sql: ${TABLE}.is_cancelled_by_host ;;
    description: "Boolean flag indicating if the booking was cancelled by the host."
  }

  dimension: is_cancelled_by_guest {
    group_label: "6 - Status Flags"
    type: yesno
    sql: ${TABLE}.is_cancelled_by_guest ;;
    description: "Boolean flag indicating if the booking was cancelled by a guest."
  }

  dimension: is_rescheduled_by_host {
    group_label: "6 - Status Flags"
    type: yesno
    sql: ${TABLE}.is_rescheduled_by_host ;;
    description: "Boolean flag indicating if the booking was rescheduled by the host."
  }

  dimension: is_rescheduled_by_guest {
    group_label: "6 - Status Flags"
    type: yesno
    sql: ${TABLE}.is_rescheduled_by_guest ;;
    description: "Boolean flag indicating if the booking was rescheduled by a guest."
  }

  dimension: has_zendesk_ticket {
    group_label: "6 - Status Flags"
    type: yesno
    sql: ${TABLE}.has_zendesk_ticket ;;
    description: "Boolean flag indicating if the booking has an associated Zendesk ticket."
  }

  dimension: has_salesforce_opportunity {
    group_label: "6 - Status Flags"
    type: yesno
    sql: ${TABLE}.has_salesforce_opportunity ;;
    description: "Boolean flag indicating if the booking has an associated Salesforce opportunity."
  }

  dimension: has_cancellation_reason {
    group_label: "6 - Status Flags"
    type: yesno
    sql: ${TABLE}.has_cancellation_reason ;;
    description: "Boolean flag indicating if a cancellation reason was provided."
  }

  dimension: is_same_day_booking {
    group_label: "6 - Status Flags"
    type: yesno
    sql: ${TABLE}.is_same_day_booking ;;
    description: "Boolean flag indicating if the booking was made on the same day as the meeting."
  }

  dimension: is_weekend_meeting {
    group_label: "6 - Status Flags"
    type: yesno
    sql: ${TABLE}.is_weekend_meeting ;;
    description: "Boolean flag indicating if the meeting is scheduled on a weekend."
  }

  dimension: booking_lead_time_category {
    group_label: "7 - Timing Analysis"
    type: string
    sql: ${TABLE}.booking_lead_time_category ;;
    description: "Categorized lead time between booking creation and meeting start (Same Day, 1 Day, 2-7 Days, etc.)."
  }

  dimension: meeting_day_type {
    group_label: "7 - Timing Analysis"
    type: string
    sql: ${TABLE}.meeting_day_type ;;
    description: "Type of day for the meeting (Weekend or Weekday)."
  }

  dimension: booking_lead_time_days {
    group_label: "7 - Timing Analysis"
    type: number
    sql: ${TABLE}.booking_lead_time_days ;;
    description: "Number of days between booking creation and meeting start."
  }

  dimension: booking_lead_time_minutes {
    group_label: "7 - Timing Analysis"
    type: number
    sql: ${TABLE}.booking_lead_time_minutes ;;
    description: "Number of minutes between booking creation and meeting start."
  }

  dimension: meeting_hour {
    group_label: "7 - Timing Analysis"
    type: number
    sql: ${TABLE}.meeting_hour ;;
    description: "Hour of day when the meeting is scheduled (0-23)."
  }

  dimension: meeting_day_of_week {
    group_label: "7 - Timing Analysis"
    type: number
    sql: ${TABLE}.meeting_day_of_week ;;
    description: "Day of week when the meeting is scheduled (0=Sunday, 1=Monday, etc.)."
  }

  dimension: duration_in_seconds {
    group_label: "7 - Timing Analysis"
    type: number
    sql: ${TABLE}.duration_in_seconds ;;
    description: "Duration of the meeting in seconds."
  }

  dimension_group: started_at {
    label: "Started"
    group_label: "2 -  Started At Timeframes"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.started_at ;;
    description: "Start time of the booking."
  }

  dimension_group: ended_at {
    label: "Ended"
    group_label: "2 - Ended At Timeframes"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.ended_at ;;
    description: "End time of the booking."
  }

  dimension_group: created_at {
    label: "Created"
    group_label: "2 - Created At Timeframes"
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "The date and time when the event booking is submitted."
  }


########################
#---   DEEL ORg Chart--#
########################

  dimension: host_department {
    label: "Host Department"
    group_label: "3 - Host Details"
    type: string
    sql: ${TABLE}.host_department ;;
    description: "Host Department defined in the Deel platform"
  }

  dimension: host_direct_manager_email {
    label: "Host Direct Manager Email"
    group_label: "3 - Host Details"
    type: string
    sql: ${TABLE}.host_direct_manager_email ;;
    description: "Direct Manager email defined in the Deel platform"
  }

  dimension: host_direct_manager_name {
    label: "Host Direct Manager Name"
    group_label: "3 - Host Details"
    type: string
    sql: ${TABLE}.host_direct_manager_name ;;
    description: "Direct Manager Name defined in the Deel platform"
  }

#}



 }
