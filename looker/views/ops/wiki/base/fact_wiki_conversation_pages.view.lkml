view: fact_wiki_conversation_pages {
  sql_table_name:
   -- if dev -- dev_analytics.deel_wiki.fact_wiki_conversation_pages
   -- if prod -- analytics.deel_wiki.fact_wiki_conversation_pages
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'IGNACIO_CHAIA' ;;
## Created date:11/15/24;;
## Updated date:11/15/24;;
## Description:'This table shows the content of conversations on Deel AI. Each row represents an individual message of a conversation associated to a given Wiki article.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: conversation_content_pages_id {
    label: "Conversation Content Page ID"
    group_label: "0 - Conversation Details"
    type: string
    sql: ${TABLE}.conversation_content_pages_id ;;
    description: "Unique identifier for conversation content ID and Wiki article."
  }

  dimension: conversation_content_id {
    label: "Conversation Content ID"
    group_label: "0 - Conversation Details"
    type: string
    sql: ${TABLE}.conversation_content_id ;;
    description: "ID of the conversation content."
  }

  dimension: conversation_id {
    label: "Conversation ID"
    group_label: "0 - Conversation Details"
    type: string
    sql: ${TABLE}.conversation_id ;;
    description: "ID of the conversation, linked to the conversations table."
  }

  dimension: zendesk_ticket_link {
    type: string
    group_label: "7 - HyperLinks"
    sql: ${TABLE}.ticket_ids[0] ;;
    html: <a href="https://letsdeel.zendesk.com/agent/tickets/{{ value }}" target="_blank"><img src="https://d1eipm3vz40hy0.cloudfront.net/images/logos/zendesk-favicon.ico" height=16 width=16> {{ value }}</a> ;;
    description: "first Zendesk ticket id associated with the chat support conversation."
  }

  dimension: opendeel_link {
    type: string
    group_label: "7 - HyperLinks"
    sql: ${TABLE}.conversation_id ;;
    html: <a href="https://wiki.deel.network/a/ai-conversations/{{ value }}" target="_blank"><img src="https://d2dw2jrcgspv9t.cloudfront.net/c629f23c-5bc2-40fa-8a1b-a8dc9ca590cc.svg" height=16 width=16> {{ value }}</a> ;;
    description: "Open Deel link to the Deel AI conversations"
  }

  dimension: page_id {
    hidden: yes
    type: number
    sql: ${TABLE}.page_id ;;
    description: "Related page ID for the maintenance ticket."
  }

  dimension: page_title {
    hidden: yes
    type: number
    sql: ${fact_wiki_pages.page_title} ;;
    description:"The title of the page associated with this maintenance ticket."
  }

  dimension: user_id {
    label: "User ID"
    group_label: "1 - User Details"
    type: string
    sql: ${TABLE}.user_id ;;
    description: "Reference to the user ID."
  }

  dimension: user_type {
    label: "User Type"
    group_label: "1 - User Details"
    type: string
    sql: ${TABLE}.user_type ;;
    description: "Specifies the type of user (e.g., Deel internal user)."
  }

  dimension: user_category {
    label: "User Category"
    group_label: "1 - User Details"
    type: string
    sql: ${TABLE}.user_category ;;
    description: "Category of the user who initiated the conversation."
  }

  dimension: question {
    label: "Question"
    group_label: "3 - Message Details"
    type: string
    sql: ${TABLE}.question ;;
    description: "Question from the user."
  }

  dimension: answer {
    label: "Answer"
    group_label: "3 - Message Details"
    type: string
    sql: ${TABLE}.answer ;;
    description: "Answer from AI."
  }

  dimension: feedback_group {
    label: "Feedback Group"
    group_label: "2 - Feedback"
    type: string
    sql: ${TABLE}.feedback_group ;;
    description: "The feedback group of the answer, e.g., amazing, not_enough_details, irrelevant, no_answer, etc."
  }

  dimension: feedback_score {
    label: "Feedback Score"
    group_label: "2 - Feedback"
    type: number
    sql: ${TABLE}.feedback_score ;;
    description: "User feedback score given for the provided answer, from 1 to 4."
  }

  dimension: answer_type {
    label: "Answer Type"
    group_label: "3 - Message Details"
    type: string
    sql: ${TABLE}.answer_type ;;
    description: "Type of answer from AI, e.g., salary_insights, employer_cost, worker_info, etc."
  }

  dimension: is_question_answered {
    label: "Is Question Answered?"
    group_label: "3 - Message Details"
    type: yesno
    sql: ${TABLE}.is_question_answered ;;
    description: "Whether the question is answered."
  }

  dimension: items_in_interest {
    label: "Items of Interest"
    group_label: "3 - Message Details"
    type: string
    sql: ${TABLE}.items_in_interest ;;
    description: "A list of interests associated with the conversation content."
  }

  dimension: reason_for_chat {
    label: "Reason for Chat"
    group_label: "3 - Message Details"
    type: string
    sql: ${TABLE}.reason_for_chat ;;
    description: "Reasons why users engage in a support chat conversation."
  }

  dimension: is_first_question_in_conversation {
    label: "Is First Question?"
    group_label: "3 - Message Details"
    type: yesno
    sql: ${TABLE}.is_first_question_in_conversation ;;
    description: "True if the question is the first in the conversation."
  }

  dimension: is_last_question_in_conversation {
    label: "Is Last Question?"
    group_label: "3 - Message Details"
    type: yesno
    sql: ${TABLE}.is_last_question_in_conversation ;;
    description: "True if the question is the last in the conversation."
  }

  dimension: conversation_content_page_rank {
    label: "Page ID Rank / Chat Content ID"
    group_label: "3 - Message Details"
    hidden: yes
    type: number
    sql: ${TABLE}.conversation_content_page_rank ;;
    description: "Rank of page_id within each conversation content ID group."
  }

  dimension: customer_sentiment_score {
    type: number
    group_label: "4 - AI SAT Details"
    sql: ${TABLE}.customer_sentiment_score ;;
    description: "A score representing the sentiment of the customer during the interaction."
  }

  dimension: agent_communication_score {
    type: number
    group_label: "4 - AI SAT Details"
    sql: ${TABLE}.agent_communication_score ;;
    description: "A score evaluating the quality of the agent's communication with the customer."
  }

  dimension: resolution_score {
    type: number
    group_label: "4 - AI SAT Details"
    sql: ${TABLE}.resolution_score ;;
    description: "A score evaluating the effectiveness of the resolution provided to the user."
  }

  dimension: customer_sentiment_reasoning {
    type: string
    group_label: "4 - AI SAT Details"
    sql: ${TABLE}.customer_sentiment_reasoning ;;
    description: "A detailed explanation of the customer sentiment score."
  }

  dimension: agent_communication_reasoning {
    type: string
    group_label: "4 - AI SAT Details"
    sql: ${TABLE}.agent_communication_reasoning ;;
    description: "A brief explanation or rationale behind the agent communication score, providing insights into why the score was assigned."
  }

  dimension: resolution_reasoning {
    type: string
    group_label: "4 - AI SAT Details"
    sql: ${TABLE}.resolution_reasoning ;;
    description: "A detailed explanation of the resolution score."
  }

  dimension: final_sat_score {
    type: string
    group_label: "4 - AI SAT Details"
    sql: ${TABLE}.final_sat_score ;;
    description: "The overall final AI-SAT score (1-5)."
  }

  dimension: ticket_ids {
    type: string
    group_label: "5 - AI Deflection Details"
    sql: ${TABLE}.ticket_ids ;;
    description: "Lists the IDs of Zendesk tickets associated with the conversation."
  }

  dimension: chat_support_conversation_status {
    type: string
    group_label: "5 - AI Deflection Details"
    sql: ${TABLE}.chat_support_conversation_status ;;
    description: "The status of chat support conversation. Can be one of:
    - `escalated`: conversation was escalated to a support agent
    - `abandoned`: conversation was marked as abandoned after a support clarification request
    - `resolved`: conversation was resolved without escalation or abandonment
    - `unknown`: non-mapped conversations"
  }

  dimension: count_of_zendesk_tickets {
    type: number
    group_label: "5 - AI Deflection Details"
    sql: ${TABLE}.count_of_zendesk_tickets ;;
    description: "The total number of Zendesk tickets associated with the conversation."
  }

  dimension: is_escalated_without_ticket {
    type: yesno
    group_label: "5 - AI Deflection Details"
    sql: ${TABLE}.is_escalated_without_ticket ;;
    description: "Flags if the conversation was escalated to a support agent but no Zendesk ticket was created."
  }

  dimension: is_escalated_immediately {
    type: yesno
    group_label: "5 - AI Deflection Details"
    sql: ${TABLE}.is_escalated_immediately ;;
    description: "Flags if the first message in the conversation was an escalation request to a support agent."
  }

  dimension: is_support_suggested_by_ai {
    type: yesno
    group_label: "5 - AI Deflection Details"
    sql: ${TABLE}.is_support_suggested_by_ai ;;
    description: "Flags if the conversation was suggested by AI to escalate."
  }

  dimension: is_support_suggestion_accepted {
    type: yesno
    group_label: "5 - AI Deflection Details"
    sql: ${TABLE}.is_support_suggestion_accepted ;;
    description: "Flags if user accepts the suggestion to escalate to a support agent."
  }

  dimension: is_user_requested_agent_directly {
    type: yesno
    group_label: "5 - AI Deflection Details"
    sql: ${TABLE}.is_user_requested_agent_directly ;;
    description: "True if the user directly requested an agent instead of asking a question"
  }

  dimension_group: message_created_at {
    label: "Created At"
    group_label: "6 - Timeframes"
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
    description: "Timestamp when the message is created in a conversation."
  }

#}

}
