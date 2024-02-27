view: front_deel__messages {
  sql_table_name: dbt_front.front_deel__messages ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HANNAH_WEBB' ;;
## Created date:02/26/24;;
## Updated date:02/26/24;;
## Description:' "Fact Front Messages" is on a message level. ';;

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
    type: string
    primary_key: yes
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

  dimension: attachment_count {
    type: number
    sql: ${TABLE}.attachment_count ;;
    description: "Number of attachments added to the message"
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

  dimension_group: message_created_at {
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
      year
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
      year
    ]
    sql: ${TABLE}.previous_incoming_message_at ;;
    description: "For outgoing messages, the timestamp of the previous incoming message"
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
