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

  dimension_group: message_created_at {
    label: "Created At"
    group_label: "4 - Timeframes"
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
