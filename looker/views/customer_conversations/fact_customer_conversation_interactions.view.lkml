access_grant: can_access_customer_conversations_data {
  user_attribute: can_access_customer_conversations_data
  allowed_values: [ "yes" ]
}

view: fact_customer_conversation_interactions {
  required_access_grants: [can_access_customer_conversations_data]
  sql_table_name:
   -- if dev -- dev_analytics.customer_conversations.fact_customer_conversation_interactions
   -- if prod -- analytics.customer_conversations.fact_customer_conversation_interactions
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'ALAIN_ALAFRIZ' ;;
## Created date:07/16/25;;
## Updated date:07/16/25;;
## Description: 'Table containing all customer interactions from: Gong, Zendesk, Deel AI, Salesforce, Hubspot, and Braze.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: interaction_key {
    primary_key: yes
    type: string
    sql: ${TABLE}.interaction_key ;;
    description: "Unique key of interaction"
  }

  dimension: conversation_key {
    type: string
    sql: ${TABLE}.conversation_key ;;
    description: "Conversation key linking multiple interactions"
  }

  dimension: channel {
    type: string
    sql: ${TABLE}.channel ;;
    description: "Channel where the interaction took place"
  }

  dimension: subject {
    type: string
    sql: ${TABLE}.subject ;;
    description: "Subject of interaction (e.g. Email, Chat, or Ticket) if applicable"
  }

  dimension: organization_name {
    type: string
    sql: ${TABLE}.organization_name ;;
    description: "Organization with whom the interaction took place"
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "Organization with whom the interaction took place"
  }

  dimension: participants {
    type: string
    sql: ${TABLE}.participants ;;
    description: "List of all known participants, mostly identified via Email Address"
  }

  dimension_group: start_at {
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
    sql: ${TABLE}.start_at ;;
    description: "Time when interaction started"
  }

  dimension_group: end_at {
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
    sql: ${TABLE}.end_at ;;
    description: "Time when interaction ended"
  }

  dimension: interaction {
    type: string
    html: <div style="white-space: pre-wrap;"> {{ rendered_value }} </div> ;;
    sql: ${TABLE}.interaction ;;
    description: "Transcript of interaction if available"
  }

  dimension: url {
    type: string
    sql: ${TABLE}.url ;;
    description: "URL of the interaction on its respective platform  "
  }

  dimension: ai_conversation_summary {
    type: string
    group_label: "AI-Generated Summary Fields"
    html: <div style="white-space: pre-wrap;"> {{ rendered_value }} </div> ;;
    sql: ${TABLE}.ai_conversation_summary ;;
    description: "AI-inferred Itemized issues summary"
  }

  dimension: ai_root_cause_category {
    type: string
    group_label: "AI-Generated Summary Fields"
    html: <div style="white-space: pre-wrap;"> {{ rendered_value }} </div> ;;
    sql: ${TABLE}.ai_root_cause_category ;;
    description: "High-level root cause category inferred from conversations."
  }

  dimension: ai_root_cause_subcategory {
    type: string
    group_label: "AI-Generated Summary Fields"
    html: <div style="white-space: pre-wrap;"> {{ rendered_value }} </div> ;;
    sql: ${TABLE}.ai_root_cause_subcategory ;;
    description: "Detailed subcategory within the AI-inferred root cause category."
  }

  dimension: ai_root_cause_summary {
    type: string
    group_label: "AI-Generated Summary Fields"
    html: <div style="white-space: pre-wrap;"> {{ rendered_value }} </div> ;;
    sql: ${TABLE}.ai_root_cause_summary ;;
    description: "Summary for the key issue discussed in the subcategory for this conversation."
  }

  dimension: ai_root_cause_top_issues {
    type: string
    group_label: "AI-Generated Summary Fields"
    html: <div style="white-space: pre-wrap;"> {{ rendered_value }} </div> ;;
    sql: ${TABLE}.ai_root_cause_top_issues ;;
    description: "The top 3 user-expressed issues in this subcategory, specific to this conversation context."
  }

  dimension: ai_confidence_score {
    type: string
    group_label: "AI-Generated Summary Fields"
    html: <div style="white-space: pre-wrap;"> {{ rendered_value }} </div> ;;
    sql: ${TABLE}.ai_confidence_score ;;
    description: "Model-assigned confidence score (ranging from 0 to 1) for the AI-inferred subcategory within the root cause taxonomy. This probability indicates how certain the model is that the identified subcategory accurately represents the primary root cause discussed in the conversation."
  }

  dimension: gong_call_spotlight_brief {
    type: string
    group_label: "Gong Fields"
    html: <div style="white-space: pre-wrap;"> {{ rendered_value }} </div> ;;
    sql: ${TABLE}.gong_call_spotlight_brief ;;
    description: "Summary of the call created by the Gong AI"
  }

  dimension: gong_call_spotlight_key_points {
    type: string
    group_label: "Gong Fields"
    html: <div style="white-space: pre-wrap;"> {{ rendered_value }} </div> ;;
    sql: ${TABLE}.gong_call_spotlight_key_points ;;
    description: "Key points from the call created by Gong AI"
  }

  dimension: gong_call_spotlight_next_steps {
    type: string
    group_label: "Gong Fields"
    html: <div style="white-space: pre-wrap;"> {{ rendered_value }} </div> ;;
    sql: ${TABLE}.gong_call_spotlight_next_steps ;;
    description: "Next Steps from the call created by Gong AI"
  }

  dimension: zendesk_type {
    type: string
    group_label: "Zendesk Fields"
    sql: ${TABLE}.zendesk_type ;;
    description: "The type of message/comment; 'comment' or 'chat'"
  }

  dimension: zendesk_user_role {
    type: string
    group_label: "Zendesk Fields"
    sql: ${TABLE}.zendesk_user_role ;;
    description: ""
  }

  dimension: zendesk_brand_name {
    type: string
    group_label: "Zendesk Fields"
    sql: ${TABLE}.zendesk_brand_name ;;
    description: "Name of the brand"
  }

  dimension: zendesk_via_channel {
    type: string
    group_label: "Zendesk Fields"
    sql: ${TABLE}.zendesk_via_channel ;;
    description: "Contact entry point, how they reached out to us (Internal Form, Chat, etc.)"
  }

  dimension: zendesk_csat_answer1 {
    type: string
    group_label: "Zendesk Fields"
    html: <div style="white-space: pre-wrap;"> {{ rendered_value }} </div> ;;
    sql: ${TABLE}.zendesk_csat_answer1 ;;
    description: "Captures the first answer related to customer feedback on how the ticket was handled"
  }

  dimension: zendesk_csat_answer2 {
    type: string
    group_label: "Zendesk Fields"
    html: <div style="white-space: pre-wrap;"> {{ rendered_value }} </div> ;;
    sql: ${TABLE}.zendesk_csat_answer2 ;;
    description: "Captures the second answer related to customer feedback on how the ticket was handled"
  }

  dimension: zendesk_csat_additional_feedback {
    type: string
    group_label: "Zendesk Fields"
    html: <div style="white-space: pre-wrap;"> {{ rendered_value }} </div> ;;
    sql: ${TABLE}.zendesk_csat_additional_feedback ;;
    description: "Captures free-text customer feedback on how the ticket was handled"
  }

  dimension: salesforce_activity_owner_role {
    type: string
    group_label: "Salesforce Fields"
    sql: ${TABLE}.salesforce_activity_owner_role ;;
    description: "Role of Salesforce Activity Owner"
  }

  dimension: deel_ai_customer_sentiment_reasoning {
    type: string
    group_label: "Deel AI Fields"
    html: <div style="white-space: pre-wrap;"> {{ rendered_value }} </div> ;;
    sql: ${TABLE}.deel_ai_customer_sentiment_reasoning ;;
    description: "AI-generated description of customer sentiment within Deel AI"
  }

  dimension: deel_ai_agent_communication_reasoning {
    type: string
    group_label: "Deel AI Fields"
    html: <div style="white-space: pre-wrap;"> {{ rendered_value }} </div> ;;
    sql: ${TABLE}.deel_ai_agent_communication_reasoning ;;
    description: "A brief explanation or rationale behind the agent communication score within Deel AI"
  }

  dimension: deel_ai_resolution_reasoning {
    type: string
    group_label: "Deel AI Fields"
    html: <div style="white-space: pre-wrap;"> {{ rendered_value }} </div> ;;
    sql: ${TABLE}.deel_ai_resolution_reasoning ;;
    description: "AI-generationed description of resolution within Deel AI"
  }

  dimension: subject_or_transcript_or_summary_filter {
    type: string
    sql:
      concat(
        coalesce(${subject}::string, ''), ' ',
        coalesce(${interaction}::string, ''), ' ',
        coalesce(${ai_conversation_summary}::string, ''), ' ',
        coalesce(${ai_root_cause_category}::string, ''), ' ',
        coalesce(${ai_root_cause_subcategory}::string, ''), ' ',
        coalesce(${ai_root_cause_summary}::string, ''), ' ',
        coalesce(${ai_root_cause_top_issues}::string, ''), ' ',
        coalesce(${gong_call_spotlight_brief}::string, ''), ' ',
        coalesce(${gong_call_spotlight_key_points}::string, '')
      )
    ;;
    description: "ai-generated description of resolution within deel ai"
  }

#}

}
