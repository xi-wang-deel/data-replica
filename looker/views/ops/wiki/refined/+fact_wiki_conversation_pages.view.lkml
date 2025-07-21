include: "../base/fact_wiki_conversation_pages.view.lkml"

view: +fact_wiki_conversation_pages {

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'IGNACIO_CHAIA' ;;
## Created date:11/15/24;;
## Updated date:11/20/24;;
## Description:'This model provides enriched data for analyzing conversations, with dynamic timeframes, custom measures, and user-driven parameters.';;

#}
##################
#------SETS------#
##################

#{

  set: conversation_chat_details {
    fields: [ conversation_content_id, conversation_id, page_id, page_title, question, answer, feedback_group, is_question_answered, items_in_interest, reason_for_chat, message_created_at_time]
  }

#######################
#  CUSTOM DIMENSIONS  #
#######################

#{

  dimension: feedback_group_summary {
    label: "Feedback Group Summary"
    group_label: "2 - Feedback"
    type: string
    description: "Categorizes feedback into Positive, Negative, or Neutral/Uncategorized."
    sql:
    case
      when ${feedback_group} = 'amazing' then 'Positive'
      when ${feedback_group} in ('incorrect', 'not_enough_details', 'irrelevant', 'thumbs_down', 'inaccurate', 'no_answer', 'wrong_topic') then 'Negative'
      else 'Uncategorized'
    end ;;
  }

  dimension: is_feedback_positive {
    label: "Is Feedback Positive?"
    group_label: "2 - Feedback"
    type: yesno
    sql: ${feedback_group_summary} = 'Positive' ;;
    description: "Indicates if the feedback is categorized as positive."
  }

  dimension: is_feedback_negative {
    label: "Is Feedback Negative?"
    group_label: "2 - Feedback"
    type: yesno
    sql: ${feedback_group_summary} = 'Negative' ;;
    description: "Indicates if the feedback is categorized as negative."
  }

  dimension: ai_assistance_accuracy {
    label: "AI Assistance Accuracy"
    group_label: "2 - Feedback Metrics"
    type: yesno
    sql: ${feedback_group_summary} = 'Positive' ;;
    description: "Indicates whether the AI assistance was accurate based on having positive feedback."
  }

#}

#######################
#      MEASURES       #
#######################

#{

#########################
# 1 - Conversation Content Metrics
#########################

  measure: total_conversation_contents {
    label: "# Conversation Contents"
    group_label: "1 - Conversation Content Metrics"
    group_item_label: "Count of Conversation Contents"
    type: count_distinct
    sql: ${conversation_content_id} ;;
    drill_fields: [conversation_chat_details*]
    description: "Total number of unique conversation contents."
  }

  measure: total_questions_answered {
    label: "# Questions Answered"
    group_label: "1 - Conversation Content Metrics"
    group_item_label: "Count of Questions Answered"
    type: count_distinct
    sql: ${conversation_content_id} ;;
    filters: [is_question_answered: "Yes"]
    drill_fields: [conversation_chat_details*]
    description: "Total number of questions that were answered by AI."
  }

  measure: total_unanswered_questions {
    label: "# Unanswered Questions"
    group_label: "1 - Conversation Content Metrics"
    group_item_label: "Count of Unanswered Questions"
    type: count_distinct
    sql: ${conversation_content_id} ;;
    filters: [is_question_answered: "No"]
    drill_fields: [conversation_chat_details*]
    description: "Total number of questions that were not answered."
  }

  measure: pct_questions_answered {
    label: "% Questions Answered"
    group_label: "1 - Conversation Content Metrics"
    group_item_label: "Percentage of Questions Answered"
    type: number
    value_format: "0.0%"
    sql: ${total_questions_answered} * 1.0 / nullif(${total_conversation_contents}, 0) ;;
    drill_fields: [conversation_chat_details*]
    description: "Percentage of questions that received an answer."
  }

  measure: pct_unanswered_questions {
    label: "% Unanswered Questions"
    group_label: "1 - Conversation Content Metrics"
    group_item_label: "Percentage of Unanswered Questions"
    type: number
    value_format: "0.0%"
    sql: ${total_unanswered_questions} * 1.0 / nullif(${total_conversation_contents}, 0) ;;
    drill_fields: [conversation_chat_details*]
    description: "Percentage of questions that were not answered."
  }

#########################
# 2 - Feedback Metrics
#########################

  measure: total_feedback_provided {
    label: "# Feedback Provided"
    group_label: "2 - Feedback Metrics"
    group_item_label: "Count of Feedback Provided"
    type: count_distinct
    sql: ${conversation_content_id} ;;
    filters: [feedback_group: "-null"]
    drill_fields: [conversation_chat_details*]
    description: "Total number of feedback records provided."
  }

  measure: total_positive_feedback {
    label: "# Positive Feedback"
    group_label: "2 - Feedback Metrics"
    group_item_label: "Count of Positive Feedback"
    type: count_distinct
    sql: ${conversation_content_id} ;;
    filters: [feedback_group_summary: "Positive"]
    drill_fields: [conversation_chat_details*]
    description: "Count of feedback categorized as Positive."
  }

  measure: total_negative_feedback {
    label: "# Negative Feedback"
    group_label: "2 - Feedback Metrics"
    group_item_label: "Count of Negative Feedback"
    type: count_distinct
    sql: ${conversation_content_id} ;;
    filters: [feedback_group_summary: "Negative"]
    drill_fields: [conversation_chat_details*]
    description: "Count of feedback categorized as Negative."
  }

  measure: total_uncategorized_feedback {
    label: "# Uncategorized Feedback"
    group_label: "2 - Feedback Metrics"
    group_item_label: "Count of Uncategorized Feedback"
    type: count_distinct
    sql: ${conversation_content_id} ;;
    filters: [feedback_group_summary: "Uncategorized"]
    drill_fields: [conversation_chat_details*]
    description: "Count of feedback records that are null or 'Other'."
  }

  measure: pct_conversation_contents_with_feedback {
    label: "% Conversation Contents with Feedback"
    group_label: "2 - Feedback Metrics"
    group_item_label: "Percentage of Conversation Contents with Feedback"
    type: number
    value_format: "0.0%"
    sql: ${total_feedback_provided} * 1.0 / nullif(${total_conversation_contents}, 0) ;;
    drill_fields: [conversation_chat_details*]
    description: "Percentage of conversation contents that received feedback."
  }

  measure: pct_positive_feedback {
    label: "% Positive Feedback"
    group_label: "2 - Feedback Metrics"
    group_item_label: "Percentage of Positive Feedback"
    type: number
    value_format: "0.0%"
    sql: ${total_positive_feedback} * 1.0 / nullif(${total_feedback_provided}, 0) ;;
    drill_fields: [conversation_chat_details*]
    description: "Percentage of feedback categorized as Positive."
  }

  measure: pct_negative_feedback {
    label: "% Negative Feedback"
    group_label: "2 - Feedback Metrics"
    group_item_label: "Percentage of Negative Feedback"
    type: number
    value_format: "0.0%"
    sql: ${total_negative_feedback} * 1.0 / nullif(${total_feedback_provided}, 0) ;;
    drill_fields: [conversation_chat_details*]
    description: "Percentage of feedback categorized as Negative."
  }

  measure: pct_uncategorized_feedback {
    label: "% Uncategorized Feedback"
    group_label: "2 - Feedback Metrics"
    group_item_label: "Percentage of Uncategorized Feedback"
    type: number
    value_format: "0.0%"
    sql: ${total_uncategorized_feedback} * 1.0 / nullif(${total_feedback_provided}, 0) ;;
    drill_fields: [conversation_chat_details*]
    description: "Percentage of feedback that is null or 'Other'."
  }

#########################
# 3 - Feedback Statistics
#########################

  measure: avg_feedback_score {
    label: "Avg Feedback Score"
    group_label: "3 - Feedback Statistics"
    group_item_label: "Average Feedback Score"
    type: average
    value_format: "0.00"
    sql: ${feedback_score} ;;
    filters: [conversation_content_page_rank: "1"]
    drill_fields: [conversation_chat_details*]
    description: "Average feedback score, considering only the top-ranked record for each conversation content ID."
  }

  measure: avg_feedback_score_answered {
    label: "Avg Feedback Score (Answered)"
    group_label: "3 - Feedback Statistics"
    group_item_label: "Average Feedback Score for Answered Questions"
    type: average
    value_format: "0.00"
    sql: ${feedback_score} ;;
    filters: [conversation_content_page_rank: "1", is_question_answered: "Yes"]
    drill_fields: [conversation_chat_details*]
    description: "Average feedback score for answered questions, considering only the top-ranked record for each conversation content ID."
  }

  measure: avg_feedback_score_unanswered {
    label: "Avg Feedback Score (Unanswered)"
    group_label: "3 - Feedback Statistics"
    group_item_label: "Average Feedback Score for Unanswered Questions"
    type: average
    value_format: "0.00"
    sql: ${feedback_score} ;;
    filters: [conversation_content_page_rank: "1", is_question_answered: "No"]
    drill_fields: [conversation_chat_details*]
    description: "Average feedback score for unanswered questions, considering only the top-ranked record for each conversation content ID."
  }

  measure: median_feedback_score {
    label: "Median Feedback Score"
    group_label: "3 - Feedback Statistics"
    group_item_label: "Median Feedback Score"
    type: median
    sql: ${feedback_score} ;;
    filters: [conversation_content_page_rank: "1"]
    drill_fields: [conversation_chat_details*]
    description: "Median feedback score across all feedback provided, considering only the top-ranked record for each conversation content ID."
  }

  measure: median_feedback_score_answered {
    label: "Median Feedback Score (Answered)"
    group_label: "3 - Feedback Statistics"
    group_item_label: "Median Feedback Score for Answered Questions"
    type: median
    sql: ${feedback_score} ;;
    filters: [conversation_content_page_rank: "1", is_question_answered: "Yes"]
    drill_fields: [conversation_chat_details*]
    description: "Median feedback score for answered questions, considering only the top-ranked record for each conversation content ID."
  }

  measure: median_feedback_score_unanswered {
    label: "Median Feedback Score (Unanswered)"
    group_label: "3 - Feedback Statistics"
    group_item_label: "Median Feedback Score for Unanswered Questions"
    type: median
    sql: ${feedback_score} ;;
    filters: [conversation_content_page_rank: "1", is_question_answered: "No"]
    drill_fields: [conversation_chat_details*]
    description: "Median feedback score for unanswered questions, considering only the top-ranked record for each conversation content ID."
  }

  #########################
  # 4 - AISAT Metrics
  #########################

  measure: avg_AISAT_score {
    label: "Avg AISAT Score"
    group_label: "4 - AISAT Metrics"
    group_item_label: "Avg AISAT Score"
    type: average_distinct
    value_format: "0.00"
    sql: ${final_sat_score} ;;
    sql_distinct_key: ${conversation_id} ;;
    drill_fields: [conversation_chat_details*]
    description: "The average overall final AI-SAT score (1-5), distinct by each conversation id , considering only the top-ranked record for each conversation content ID"
  }

  measure: avg_agent_communication_score {
    label: "Avg Agent Communication Score"
    group_label: "4 - AISAT Metrics"
    group_item_label: "Avg Agent Communication Score"
    type: average_distinct
    value_format: "0.00"
    sql: ${agent_communication_score} ;;
    sql_distinct_key: ${conversation_id} ;;
    drill_fields: [conversation_chat_details*]
    description: "The average Agent Communication AI-SAT score (1-5), distinct by each conversation id , considering only the top-ranked record for each conversation content ID"
  }

  measure: avg_customer_sentiment_score {
    label: "Avg Customer Sentiment Score"
    group_label: "4 - AISAT Metrics"
    group_item_label: "Avg Customer Sentiment Score"
    type: average_distinct
    value_format: "0.00"
    sql: ${customer_sentiment_score} ;;
    sql_distinct_key: ${conversation_id} ;;
    drill_fields: [conversation_chat_details*]
    description: "The average Customer Sentiment AI-SAT score (1-5), distinct by each conversation id , considering only the top-ranked record for each conversation content ID"
  }

  measure: avg_resolution_score {
    label: "Avg Resolution Score"
    group_label: "4 - AISAT Metrics"
    group_item_label: "Avg Resolution Score"
    type: average_distinct
    value_format: "0.00"
    sql: ${resolution_score} ;;
    sql_distinct_key: ${conversation_id} ;;
    drill_fields: [conversation_chat_details*]
    description: "The average resolution AI-SAT score (1-5), distinct by each conversation id, considering only the top-ranked record for each conversation content ID"
  }

  #########################
  # 5 - Deflection Metrics
  #########################

  measure: count_chat_support_conversations {
    type: count_distinct
    sql: ${conversation_id} ;;
    group_label: "5 - Deflection Metrics"
    filters: [user_category: "chat_support_client, chat_support_worker, deel_everywhere"]
    description: "Count of chat support conversations"
    drill_fields: [conversation_chat_details*]
  }

  measure: count_abandoned_conversations {
    type: count_distinct
    sql: ${conversation_id} ;;
    group_label: "5 - Deflection Metrics"
    filters: [user_category: "chat_support_client, chat_support_worker, deel_everywhere", chat_support_conversation_status: "abandoned"]
    description: "Count of conversations abandoned by users when AI is asking clarification questions"
    drill_fields: [conversation_chat_details*]
  }

  measure: count_escalated_conversations {
    type: count_distinct
    sql: ${conversation_id} ;;
    group_label: "5 - Deflection Metrics"
    filters: [user_category: "chat_support_client, chat_support_worker, deel_everywhere", chat_support_conversation_status: "escalated"]
    description: "Count of conversations requested for escalations"
    drill_fields: [conversation_chat_details*]
  }

  measure: count_escalated_conversations_with_tickets {
    type: count_distinct
    sql: ${conversation_id} ;;
    group_label: "5 - Deflection Metrics"
    filters: [user_category: "chat_support_client, chat_support_worker, deel_everywhere", ticket_ids: "-NULL"]
    description: "Count of conversations failed to deflect and resulted in Zendesk tickets"
    drill_fields: [conversation_chat_details*]
  }

  measure: deflection_rate {
    type: number
    label: "» Deflection rate"
    sql: case when ${count_chat_support_conversations} - ${count_abandoned_conversations} > 0 then 1 - ${count_escalated_conversations_with_tickets}/(${count_chat_support_conversations} - ${count_abandoned_conversations}) else 0 end ;;
    group_label: "5 - Deflection Metrics"
    value_format_name: percent_1
    description: "The percentage of chat support conversations (excluding abandoned conversations) have not resulted in a Zendesk ticket"
  }

  measure: AI_resolve_rate {
    type: number
    label: "» AI Resolve Rate"
    sql: case when ${count_chat_support_conversations} - ${count_abandoned_conversations} > 0 then 1 - ${count_escalated_conversations}/(${count_chat_support_conversations} - ${count_abandoned_conversations}) else 0 end ;;
    group_label: "5 - Deflection Metrics"
    value_format_name: percent_1
    description: "The percentage of chat support conversations (excluding abandoned conversations) have been resolved by AI with no tickets and no escalations request"
  }

#}

}
