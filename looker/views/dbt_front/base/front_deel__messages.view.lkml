view: front_deel__messages {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_front.front_deel__messages
    -- if prod -- analytics.dbt_front.front_deel__messages
    ;;
##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HANNAH_WEBB' ;;
## Created date:02/26/24;;
## Updated date:02/26/24;;
## Description:' "Front Messages" is on a message level. ';;

#}

##################
#------SETS------#
##################

#{

  set: detail {
    fields: [
    ]
  }

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: message_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.message_id ;;
    description: "Message Table Unique Identifier"
  }

  dimension: conversation_id {
    type: string
    sql: ${TABLE}.conversation_id ;;
    description: "Conversation Table Unique Identifier"
  }

  dimension: author_id {
    type: string
    sql: ${TABLE}.author_id ;;
    description: "Author/User Table Unique Identifier"
  }

  dimension: portal_message_id {
    type: string
    sql: ${TABLE}.portal_message_id ;;
    description: "Unique Message Identifier that is displayed in the Front portal"
  }

  dimension: last_assigned_teammate_id {
    type: string
    sql: ${TABLE}.last_assigned_teammate_id ;;
    description: "Unique Identifier of the teammate that was last assigned to the linked conversation."
  }

  dimension: onboarding_case_id {
    type: string
    sql: ${TABLE}.onboarding_case_id ;;
    description: "For messages related to an onboarding case, unique identifier of the onboarding case. Formed using 'first_message_in_onboarding_case_id' and 'last_message_in_onboarding_case_id'"
  }

  dimension: message_type {
    type: string
    sql: ${TABLE}.message_type ;;
    description: "Message channel type i.e: email"
  }

  dimension: message_blurb {
    type: string
    sql: ${TABLE}.message_blurb ;;
    description: "Message short summary"
  }

  dimension: message_direction {
    type: string
    sql: ${TABLE}.message_direction ;;
    description: "Direction of message; outbound or inbound"
  }

  dimension: message_from_email {
    type: string
    sql: ${TABLE}.message_from_email ;;
    description: "Email address that the message has been sent from"
  }

  dimension: attachment_count {
    type: number
    sql: ${TABLE}.attachment_count ;;
    description: "Number of attachments added to the message"
  }

  dimension: handle_time_secs {
    type: string
    sql: ${TABLE}.handle_time_secs ;;
    description: "For outbound messages, the number of seconds between starting a draft message and sending the message"
  }

  dimension: business_hours_since_previous_incoming_message {
    type: number
    sql: ${TABLE}.business_hours_since_previous_incoming_message ;;
    description: "Only relevant for outbound messages: business hours since previous inbound message was sent (excluding weekend days)"
  }

  dimension: message_recipient_count {
    type: number
    sql: ${TABLE}.message_recipient_count ;;
    description: "Count of recipients of the message"
  }

  dimension: first_message_in_conversation {
    type: yesno
    sql: ${TABLE}.first_message_in_conversation ;;
    description: "Boolean to indicate if the message was the first message in a conversation"
  }

  dimension: first_outbound_message_in_conversation {
    type: yesno
    sql: ${TABLE}.first_outbound_message_in_conversation ;;
    description: "Boolean to indicate if the message was the first outbound message in a conversation (ie. either initiating the conversation or the first outbound reply)"
  }

  dimension: first_inbound_message_in_conversation {
    type: yesno
    sql: ${TABLE}.first_inbound_message_in_conversation ;;
    description: "Boolean to indicate if the message was the first inbound message in a conversation (ie. either initiating the conversation or the first inbound reply)"
  }

  dimension: follow_up_message_without_response {
    type: yesno
    sql: ${TABLE}.follow_up_message_without_response ;;
    description: "Boolean: True if the message is the same direction as the previous message, False if not."
  }

  dimension_group: message_created_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year,
      hour_of_day,
      day_of_week
    ]
    sql: ${TABLE}.message_created_at ;;
    description: "Message creation timestamp"
  }

  dimension_group: next_replied_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year,
      hour_of_day,
      day_of_week
    ]
    sql: ${TABLE}.next_replied_at ;;
    description: "For incoming messages, the timestamp of the next outbound reply"
  }

  dimension_group: previous_incoming_message_at {
    type: time
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year,
      hour_of_day,
      day_of_week
    ]
    sql: ${TABLE}.previous_incoming_message_at ;;
    description: "For outgoing messages, the timestamp of the previous incoming message"
  }

  dimension_group: last_assigned_at {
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
    sql: ${TABLE}.last_assigned_at ;;
    description: "For outbound messages: the timestamp when the linked conversation was last assigned to a teammate."
  }

#}

##################
#----MEASURES----#
##################

#{

  measure: count {
    hidden: no
    type: count
    drill_fields: [detail*]
  }

#}

}
