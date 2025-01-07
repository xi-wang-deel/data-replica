view: fact_calcom_user_event_slots {
  sql_table_name:
   -- if dev -- dev_analytics.ops.fact_calcom_user_event_slots
   -- if prod -- analytics.ops.fact_calcom_user_event_slots
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'IGNACIO_CHAIA' ;;
## Created date:12/17/24;;
## Updated date:12/17/24;;
## Description:'Fact table capturing user event slots, bookings, and availability details for scheduling analysis.'

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: user_slot_event_id {
    label: "User Slot Event ID"
    group_label: "1 - Event Identifiers"
    type: string
    sql: ${TABLE}.user_slot_event_id ;;
    description: "A unique identifier for the event-user-slot combination."
  }

  dimension: booking_id {
    label: "Booking ID"
    group_label: "1 - Event Identifiers"
    type: string
    sql: ${TABLE}.booking_id ;;
    description: "The unique identifier for each booking record."
  }

  dimension: calcom_user_id {
    label: "Calcom User ID"
    group_label: "2 - User Information"
    type: number
    sql: ${TABLE}.calcom_user_id ;;
    description: "The ID of the user who owns this event."
  }

  dimension: event_id {
    label: "Event ID"
    group_label: "1 - Event Identifiers"
    type: number
    sql: ${TABLE}.event_id ;;
    description: "The unique identifier for the user event."
  }

  dimension: parent_event_id {
    label: "Parent Event ID"
    group_label: "1 - Event Identifiers"
    type: string
    sql: ${TABLE}.parent_event_id ;;
    description: "The ID of the parent event -- Applicable only for Group Events."
  }

  dimension: team_id {
    label: "Team ID"
    group_label: "2 - Organizational Details"
    type: string
    sql: ${TABLE}.team_id ;;
    description: "The ID of the team -- Applicable only for Group Events."
  }

  dimension: event_title {
    label: "Event Title"
    group_label: "3 - Event Details"
    type: string
    sql: ${TABLE}.event_title ;;
    description: "The title or name of the event."
  }

  dimension: event_description {
    label: "Event Description"
    group_label: "3 - Event Details"
    type: string
    sql: ${TABLE}.event_description ;;
    description: "A detailed description of the event."
  }

  dimension: event_slug {
    label: "Event Slug"
    group_label: "3 - Event Details"
    type: string
    sql: ${TABLE}.event_slug ;;
    description: "Slug of the event as shown in the frontend."
  }

  dimension: event_url {
    label: "Event URL"
    group_label: "3 - Event Details"
    type: string
    sql: ${TABLE}.event_url ;;
    hidden: yes
    description: "Hyperlink to the actual event."
  }

  dimension: event_owner {
    label: "Event Owner"
    group_label: "3 - Event Details"
    type: string
    sql: ${TABLE}.event_owner ;;
    description: "The user name for the owner of the event."
  }

  dimension: event_length_minutes {
    label: "Event Duration (Minutes)"
    group_label: "3 - Event Details"
    type: number
    sql: ${TABLE}.event_length_minutes ;;
    description: "The length or duration of the event in minutes."
  }

  dimension: slot_date {
    label: "Slot Date"
    group_label: "4 - Slot Information"
    type: date
    sql: ${TABLE}.slot_date ;;
    description: "The date of the slot."
  }

  dimension_group: slot_start_at {
    label: "Slot Start Time"
    group_label: "5 -  Slot Start/End Timeframes"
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
    sql: ${TABLE}.slot_start_at ;;
    description: "The start timestamp of the slot."
  }

  dimension_group: slot_end_at {
    label: "Slot End Time"
    group_label: "5 -  Slot Start/End Timeframes"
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
    sql: ${TABLE}.slot_end_at ;;
    description: "The end timestamp of the slot."
  }

  dimension: is_group_event {
    label: "Is Group Event?"
    group_label: "3 - Event Details"
    type: yesno
    sql: ${TABLE}.is_group_event ;;
    description: "Indicates if the event is a group-level event."
  }

  dimension: is_user_event {
    label: "Is User Event?"
    group_label: "3 - Event Details"
    type: yesno
    sql: ${TABLE}.is_user_event ;;
    description: "Indicates if the event is specific to a user."
  }

  dimension: is_booked {
    label: "Is Slot Booked?"
    group_label: "4 - Slot Information"
    type: yesno
    sql: ${TABLE}.is_booked ;;
    description: "Indicates if the slot for a given event and user has been booked."
  }

  dimension: is_slot_available {
    label: "Is Slot Available?"
    group_label: "4 - Slot Information"
    type: yesno
    sql: ${TABLE}.is_slot_available ;;
    description: "Indicates if the slot is available for booking."
  }

  dimension: is_user_first_available_slot {
    label: "Is User's First Available Slot?"
    group_label: "4 - Slot Information"
    type: yesno
    sql: ${TABLE}.is_user_first_available_slot ;;
    description: "Indicates if the slot is the next available slot for the user."
  }

  dimension: is_user_event_first_available_slot {
    label: "Is Event's First Available Slot?"
    group_label: "4 - Slot Information"
    type: yesno
    sql: ${TABLE}.is_user_event_first_available_slot ;;
    description: "Indicates if the slot is the next available slot for a specific event and user."
  }

#}

}
