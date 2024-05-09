view: front_deel__conversations {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_front.front_deel__conversations
    -- if prod -- analytics.dbt_front.front_deel__conversations
    ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'HANNAH_WEBB' ;;
## Created date:02/26/24;;
## Updated date:02/26/24;;
## Description:' "Fact Front Conversations" is on a conversation level. ';;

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

  dimension: conversation_id {
    primary_key: yes
    type: string
    sql: ${TABLE}.conversation_id ;;
    description: "Conversation Table Unique Identifier"
  }

  dimension: teammate_id {
    type: string
    sql: ${TABLE}.teammate_id ;;
    description: "Teammate Table Unique Identifier"
  }

  dimension: most_frequent_message_author_id {
    type: string
    sql: ${TABLE}.most_frequent_message_author_id ;;
    description: "Unique Identifier of the teammate who sent the most messages in the conversation."
  }

  dimension: conversation_recipient {
    type: string
    sql: ${TABLE}.conversation_recipient ;;
    description: "Account that received the conversation. Usually is the sender of the last incoming message."
  }

  dimension: conversation_status {
    type: string
    sql: ${TABLE}.conversation_status ;;
    description: "The status of the conversation; assigned, unassigned, archived or deleted"
  }

  dimension: conversation_subject {
    type: string
    sql: ${TABLE}.conversation_subject ;;
    description: "The subject line of the first message of the conversation"
  }

  dimension: conversation_subject_type {
    type: string
    sql: ${TABLE}.conversation_subject_type ;;
    description: "Conversation subject separated into predetermined types, as discussed with the team. Currently this includes; 'ready_for_assignment', 'welcome', 'automatic_legalpad_invite', 'case_initiation_production', 'automatic_followup', 'immigration_team_intro', 'pending_team_review', 'post_intake_review', 'automatic_legalpad_collaborator_invite', 'client_response'."
  }

  dimension: conversation_inbox_names {
    type: string
    sql: ${TABLE}.conversation_inbox_names ;;
    description: "List of the inboxes this conversation was sent to. Excludes personal inboxes."
  }

  dimension: conversation_inbox_sender_accounts {
    type: string
    sql: ${TABLE}.conversation_inbox_sender_accounts ;;
    description: "List of the email addresses linked to the conversation inboxes. Excludes personal inboxes"
  }

  dimension: conversation_tag_names {
    type: string
    sql: ${TABLE}.conversation_tag_names ;;
    description: "List of the tags attached to this conversation"
  }

  dimension: inbox_type {
    type: string
    sql: ${TABLE}.inbox_type ;;
    description: "Inbox type depending on the channel (i.e:gmail)"
  }

  dimension: visa_types {
    type: string
    sql: ${TABLE}.visa_types ;;
    description: "List of visa types handled in the conversation"
  }

  dimension: conversation_initiation_direction {
    type: string
    group_label: "Message Directions"
    sql: ${TABLE}.conversation_initiation_direction ;;
    description: "Indicates whether the conversation started with an 'inbound' or 'outbound' message"
  }

  dimension: last_message_direction {
    type: string
    group_label: "Message Directions"
    sql: ${TABLE}.last_message_direction ;;
    description: "Indicates whether the last message sent in the conversation was 'inbound' or 'outbound'"
    }

    dimension: message_type {
    type: string
    sql: ${TABLE}.message_type ;;
    description: "Message channel type i.e: email"
  }

  dimension: inbound_message_count {
    type: number
    group_label: "Message Counts"
    sql: ${TABLE}.inbound_message_count ;;
    description: "Number of incoming messages into the conversation."
  }

  dimension: outbound_message_count {
    type: number
    group_label: "Message Counts"
    sql: ${TABLE}.outbound_message_count ;;
    description: "Number of outbound messages from the conversation."
  }

  dimension: sla_warning_tag_count {
    type: number
    group_label: "SLA Tags Counts"
    sql: ${TABLE}.sla_warning_tag_count ;;
    description: "Number of times the 'SLA Warning' tag has been applied to the conversation"
  }

  dimension: sla_breach_tag_count {
    type: number
    group_label: "SLA Tag Counts"
    sql: ${TABLE}.sla_breach_tag_count ;;
    description: "Number of times the 'SLA Breach' tag has been applied to the conversation"
  }

  dimension: sla_applies_tag_count {
    type: number
    group_label: "SLA Tags Counts"
    sql: ${TABLE}.sla_applies_tag_count ;;
    description: "Number of times the 'SLA Applies' tag has been applied to the conversation"
  }

  dimension: has_sla_breach_tag {
    type: yesno
    group_label: "SLA Tags Flags"
    sql: ${TABLE}.has_sla_breach_tag ;;
    description: "Boolean: True if the conversation has had an 'SLA Breach' tag added, False if not"
  }

  dimension: has_sla_warning_tag {
    type: yesno
    group_label: "SLA Tags Flags"
    sql: ${TABLE}.has_sla_warning_tag ;;
    description: "Boolean: True if the conversation has had an 'SLA Warning' tag added, False if not"
  }

  dimension: has_sla_applies_tag {
    type: yesno
    group_label: "SLA Tags Flags"
    sql: ${TABLE}.has_sla_applies_tag ;;
    description: "Boolean: True if the conversation has had an 'SLA Applies' tag added, False if not"
  }

  dimension_group: conversation_created_at {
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
    sql: ${TABLE}.conversation_created_at ;;
    description: "Conversation Creation timestamp"
  }

  dimension_group: last_message_in_conversation_created_at {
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
    sql: ${TABLE}.last_message_in_conversation_created_at ;;
    description: "Timestamp that the last message in the conversation was sent"
  }

  dimension_group: first_sla_breach_tag_at {
    type: time
    group_label: "SLA Tags Timestamps"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.first_sla_breach_tag_at ;;
    description: "Timestamp that the conversation first had an 'SLA Breach' tag added"
  }

  dimension_group: first_sla_warning_tag_at {
    type: time
    group_label: "SLA Tags Timestamps"
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.first_sla_warning_tag_at ;;
    description: "Timestamp that the conversation first had an 'SLA Warning' tag added"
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
