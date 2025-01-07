include: "../base/fact_calcom_user_event_slots.view.lkml"

view: +fact_calcom_user_event_slots {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'IGNACIO_CHAIA' ;;
## Created date:12/17/24;;
## Updated date:12/17/24;;
## Description:'Refined layer for user event slots, including additional measures for bookings, availability, and durations.'

#}

##################
#------SETS------#
##################

#{
  set: event_slot_details {
    fields: [user_slot_event_id, booking_id, calcom_user_id, event_id, event_title, slot_date, slot_start_at_time, slot_end_at_time, is_booked, is_slot_available]
  }
#}

#######################
#------PARAMETERS-----#
#######################

#{

  parameter: timeframe_picker {
    label: "Timeframe Aggregation"
    type: string
    allowed_value: { value: "Time" }
    allowed_value: { value: "Date" }
    allowed_value: { value: "Week" }
    allowed_value: { value: "Month" }
    allowed_value: { value: "Quarter" }
    default_value: "Date"
    description: "Filter to define the Dynamic Timeframe aggregation desired. To be Only used with fields indicated as Dynamic Timeframe"
  }

  dimension: dynamic_timeframe_slot_start_at {
    label: "Slot Start At Dynamic Timeframe"
    group_label: "5 -  Slot Start/End Timeframes"
    type: string
    sql:
    case
    when {% parameter timeframe_picker %} = 'Time' then to_char(${slot_start_at_time})
    when {% parameter timeframe_picker %} = 'Date' then to_char(${slot_start_at_date})
    when {% parameter timeframe_picker %} = 'Week' then to_char(${slot_start_at_week})
    when {% parameter timeframe_picker %} = 'Month' then to_char(${slot_start_at_month})
    when {% parameter timeframe_picker %} = 'Quarter' then to_char(${slot_start_at_quarter})
    end ;;
    description: "Dynamic field that allows diverse timeframes agregation for the field started_at. Insert the Timeframe Aggregation Filter to make it work"

  }

  dimension: dynamic_timeframe_slot_end_at {
    label: "Slot End At Dynamic Timeframe"
    group_label: "5 -  Slot Start/End Timeframes"
    type: string
    sql:
    case
    when {% parameter timeframe_picker %} = 'Time' then to_char(${slot_end_at_time})
    when {% parameter timeframe_picker %} = 'Date' then to_char(${slot_end_at_date})
    when {% parameter timeframe_picker %} = 'Week' then to_char(${slot_end_at_week})
    when {% parameter timeframe_picker %} = 'Month' then to_char(${slot_end_at_month})
    when {% parameter timeframe_picker %} = 'Quarter' then to_char(${slot_end_at_quarter})
    end ;;
    description: "Dynamic field that allows diverse timeframes agregation for the field started_at. Insert the Timeframe Aggregation Filter to make it work"

  }

#}

##################
#---DIMENSIONS---#
##################

  #{


  dimension: booking_link {
    label: "Booking Link"
    group_label: "3 - Event Details"
    type: string
    sql: ${booking_id}  ;;
    html:<a href="https://app.cal.com/booking/{{ value }}" target="_blank">📅 {{ value }}</a>;;
    description: "Hyperlink to the booking details. Only avialable when the slot was booked."
  }

  dimension: event_link {
    label: "Event URL"
    group_label: "3 - Event Details"
    type: string
    sql: ${event_url}  ;;
    html:<a href = {{ value }} target="_blank">📅 {{ value }}</a>;;
    description: "Hyperlink to the landing page of the event"
  }

  dimension: booking_status {
    label: "Booking Status"
    group_label: "4 - Slot Information"
    type: string
    sql: case
         when ${is_booked} = 'Yes' then 'Booked'
         else 'Not Booked'
       end ;;
    description: "Indicates whether the slot has been booked or not."
  }

  dimension: availability_status {
    label: "Availability Status"
    group_label: "4 - Slot Information"
    type: string
    sql: case
         when ${is_slot_available} = 'Yes' then 'Available'
         else 'Unavailable'
       end ;;
    description: "Indicates whether the slot is available for booking."
  }

  dimension: event_type {
    label: "Event Type"
    group_label: "3 - Event Details"
    type: string
    sql: case
         when ${is_group_event} = 'Yes' then 'Group Event'
         when ${is_user_event} = 'Yes' then 'User Event'
         else 'Other'
       end ;;
    description: "Indicates if the event is group-level, user-level, or other."
  }

  dimension: user_first_slot_status {
    label: "User's First Slot Status"
    group_label: "4 - Slot Information"
    type: string
    sql: case
         when ${is_user_first_available_slot} = 'Yes' then 'First Available Slot'
         else 'Not First Available Slot'
       end ;;
    description: "Indicates if the slot is the user's first available slot."
  }

  #}


#######################
#      MEASURES       #
#######################

#{

#########################
# 1 - General Slot Metrics
#########################

  measure: total_slots {
    label: "Total Slots"
    group_label: "1 - General Slot Metrics"
    group_item_label: "Count of Slots"
    type: count_distinct
    sql: ${user_slot_event_id} ;;
    drill_fields: [event_slot_details*]
    description: "Total number of unique slots for events."
  }

  measure: total_booked_slots {
    label: "Total Booked Slots"
    group_label: "1 - General Slot Metrics"
    group_item_label: "Count of Booked Slots"
    type: count_distinct
    sql: ${user_slot_event_id} ;;
    filters: [is_booked: "Yes"]
    drill_fields: [event_slot_details*]
    description: "Count of slots that have been booked."
  }

  measure: total_available_slots {
    label: "Total Available Slots"
    group_label: "1 - General Slot Metrics"
    group_item_label: "Count of Available Slots"
    type: count_distinct
    sql: ${user_slot_event_id} ;;
    filters: [is_slot_available: "Yes"]
    drill_fields: [event_slot_details*]
    description: "Count of slots that are still available for booking."
  }

  measure: pct_booked_slots {
    label: "% Booked Slots"
    group_label: "1 - General Slot Metrics"
    group_item_label: "Percentage of Booked Slots"
    type: number
    value_format: "0.0%"
    sql: ${total_booked_slots} * 1.0 / nullif(${total_slots}, 0) ;;
    drill_fields: [event_slot_details*]
    description: "Percentage of slots that have been booked."
  }

#########################
# 2 - Future Slot Metrics
#########################

 measure: total_future_slots {
  label: "Total Future Slots"
  group_label: "2 - Future Slot Metrics"
  group_item_label: "Count of Future Slots"
  type: count_distinct
  sql: case
         when ${slot_start_at_time} > current_timestamp() then ${user_slot_event_id}
       end ;;
  drill_fields: [event_slot_details*]
  description: "Count of all slots starting in the future (UTC time)."
}

measure: total_future_available_slots {
  label: "Total Future Available Slots"
  group_label: "2 - Future Slot Metrics"
  group_item_label: "Count of Future Available Slots"
  type: count_distinct
  sql: case
         when ${slot_start_at_time} > current_timestamp() and ${is_booked} = 'No' then ${user_slot_event_id}
       end ;;
  drill_fields: [event_slot_details*]
  description: "Count of slots that are not booked and start in the future (UTC time)."
}

measure: total_future_booked_slots {
  label: "Total Future Booked Slots"
  group_label: "2 - Future Slot Metrics"
  group_item_label: "Count of Future Booked Slots"
  type: count_distinct
  sql: case
         when ${slot_start_at_time} > current_timestamp() and ${is_booked} = 'Yes' then ${user_slot_event_id}
       end ;;
  drill_fields: [event_slot_details*]
  description: "Count of slots that have been booked and start in the future (UTC time)."
}

  measure: running_total_future_booked_slots {
    label: "Running Total Future Booked Slots"
    group_label: "2 - Future Slot Metrics"
    group_item_label: "Cumulative Future Booked Slots"
    type: running_total
    sql: case
         when ${slot_start_at_time} > current_timestamp() AND ${is_booked} = 'Yes' then 1
         ELSE 0
       end ;;
    drill_fields: [event_slot_details*]
    description: "Cumulative count of booked slots starting in the future."
  }

  measure: running_total_future_available_slots {
    label: "Running Total Future Available Slots"
    group_label: "2 - Future Slot Metrics"
    group_item_label: "Cumulative Future Available Slots"
    type: running_total
    sql: case
         when ${slot_start_at_time} > current_timestamp() AND ${is_booked} = 'No' then 1
         ELSE 0
       end ;;
    drill_fields: [event_slot_details*]
    description: "Cumulative count of available slots starting in the future."
  }

measure: pct_future_available_slots {
  label: "% Future Available Slots"
  group_label: "2 - Future Slot Metrics"
  group_item_label: "Percentage of Future Available Slots"
  type: number
  value_format: "0.0%"
  sql: ${total_future_available_slots} * 1.0 / NULLIF(${total_future_slots}, 0) ;;
  drill_fields: [event_slot_details*]
  description: "Percentage of slots that are available (not booked) starting in the future (UTC time)."
}

measure: pct_future_booked_slots {
  label: "% Future Booked Slots"
  group_label: "2 - Future Slot Metrics"
  group_item_label: "Percentage of Future Booked Slots"
  type: number
  value_format: "0.0%"
  sql: ${total_future_booked_slots} * 1.0 / NULLIF(${total_future_slots}, 0) ;;
  drill_fields: [event_slot_details*]
  description: "Percentage of slots that have been booked starting in the future (UTC time)."
}

#########################
# 3 - Event Duration Metrics
#########################

  measure: total_event_duration_minutes {
    label: "Total Event Duration (Minutes)"
    group_label: "3 - Event Duration Metrics"
    group_item_label: "Sum of Event Durations"
    type: sum
    sql: ${event_length_minutes} ;;
    drill_fields: [event_slot_details*]
    description: "Total duration of events across all slots in minutes."
  }

  measure: avg_event_duration_minutes {
    label: "Average Event Duration (Minutes)"
    group_label: "3 - Event Duration Metrics"
    group_item_label: "Average Event Duration"
    type: average
    sql: ${event_length_minutes} ;;
    value_format: "0.0"
    drill_fields: [event_slot_details*]
    description: "Average duration of events across all slots in minutes."
  }

#########################
# 4 - Booking and Event Type Metrics
#########################

  measure: total_group_events {
    label: "Total Group Events"
    group_label: "4 - Booking and Event Metrics"
    group_item_label: "Count of Group Events"
    type: count_distinct
    sql: ${event_id} ;;
    filters: [is_group_event: "Yes"]
    drill_fields: [event_slot_details*]
    description: "Count of events categorized as group-level events."
  }

  measure: total_user_level_events {
    label: "Total User-Level Events"
    group_label: "4 - Booking and Event Metrics"
    group_item_label: "Count of User-Level Events"
    type: count_distinct
    sql: ${event_id} ;;
    filters: [is_user_event: "Yes"]
    drill_fields: [event_slot_details*]
    description: "Count of events categorized as user-specific events."
  }

#}

}
