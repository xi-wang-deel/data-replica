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
    description: "Total number of unique conversation contents."
  }

  measure: total_questions_answered {
    label: "# Questions Answered"
    group_label: "1 - Conversation Content Metrics"
    group_item_label: "Count of Questions Answered"
    type: count_distinct
    sql: ${conversation_content_id} ;;
    filters: [is_question_answered: "Yes"]
    description: "Total number of questions that were answered by AI."
  }

  measure: total_unanswered_questions {
    label: "# Unanswered Questions"
    group_label: "1 - Conversation Content Metrics"
    group_item_label: "Count of Unanswered Questions"
    type: count_distinct
    sql: ${conversation_content_id} ;;
    filters: [is_question_answered: "No"]
    description: "Total number of questions that were not answered."
  }

  measure: pct_questions_answered {
    label: "% Questions Answered"
    group_label: "1 - Conversation Content Metrics"
    group_item_label: "Percentage of Questions Answered"
    type: number
    value_format: "0.0%"
    sql: ${total_questions_answered} * 1.0 / nullif(${total_conversation_contents}, 0) ;;
    description: "Percentage of questions that received an answer."
  }

  measure: pct_unanswered_questions {
    label: "% Unanswered Questions"
    group_label: "1 - Conversation Content Metrics"
    group_item_label: "Percentage of Unanswered Questions"
    type: number
    value_format: "0.0%"
    sql: ${total_unanswered_questions} * 1.0 / nullif(${total_conversation_contents}, 0) ;;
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
    description: "Total number of feedback records provided."
  }

  measure: total_positive_feedback {
    label: "# Positive Feedback"
    group_label: "2 - Feedback Metrics"
    group_item_label: "Count of Positive Feedback"
    type: count_distinct
    sql: ${conversation_content_id} ;;
    filters: [feedback_group_summary: "Positive"]
    description: "Count of feedback categorized as Positive."
  }

  measure: total_negative_feedback {
    label: "# Negative Feedback"
    group_label: "2 - Feedback Metrics"
    group_item_label: "Count of Negative Feedback"
    type: count_distinct
    sql: ${conversation_content_id} ;;
    filters: [feedback_group_summary: "Negative"]
    description: "Count of feedback categorized as Negative."
  }

  measure: total_uncategorized_feedback {
    label: "# Uncategorized Feedback"
    group_label: "2 - Feedback Metrics"
    group_item_label: "Count of Uncategorized Feedback"
    type: count_distinct
    sql: ${conversation_content_id} ;;
    filters: [feedback_group_summary: "Uncategorized"]
    description: "Count of feedback records that are null or 'Other'."
  }

  measure: pct_conversation_contents_with_feedback {
    label: "% Conversation Contents with Feedback"
    group_label: "2 - Feedback Metrics"
    group_item_label: "Percentage of Conversation Contents with Feedback"
    type: number
    value_format: "0.0%"
    sql: ${total_feedback_provided} * 1.0 / nullif(${total_conversation_contents}, 0) ;;
    description: "Percentage of conversation contents that received feedback."
  }

  measure: pct_positive_feedback {
    label: "% Positive Feedback"
    group_label: "2 - Feedback Metrics"
    group_item_label: "Percentage of Positive Feedback"
    type: number
    value_format: "0.0%"
    sql: ${total_positive_feedback} * 1.0 / nullif(${total_feedback_provided}, 0) ;;
    description: "Percentage of feedback categorized as Positive."
  }

  measure: pct_negative_feedback {
    label: "% Negative Feedback"
    group_label: "2 - Feedback Metrics"
    group_item_label: "Percentage of Negative Feedback"
    type: number
    value_format: "0.0%"
    sql: ${total_negative_feedback} * 1.0 / nullif(${total_feedback_provided}, 0) ;;
    description: "Percentage of feedback categorized as Negative."
  }

  measure: pct_uncategorized_feedback {
    label: "% Uncategorized Feedback"
    group_label: "2 - Feedback Metrics"
    group_item_label: "Percentage of Uncategorized Feedback"
    type: number
    value_format: "0.0%"
    sql: ${total_uncategorized_feedback} * 1.0 / nullif(${total_feedback_provided}, 0) ;;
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
    sql: iff(
       row_number() over (partition by ${conversation_content_id} order by ${feedback_score} desc) = 1,
       ${feedback_score},
       null
     ) ;;
    description: "Average feedback score."
  }

  measure: avg_feedback_score_answered {
    label: "Avg Feedback Score (Answered)"
    group_label: "3 - Feedback Statistics"
    group_item_label: "Average Feedback Score for Answered Questions"
    type: average
    sql: iff(
       row_number() over (partition by ${conversation_content_id} order by ${feedback_score} desc) = 1,
       ${feedback_score},
       null
     ) ;;
    filters: [is_question_answered: "Yes"]
    description: "Average feedback score for questions that were answered."
  }

  measure: avg_feedback_score_unanswered {
    label: "Avg Feedback Score (Unanswered)"
    group_label: "3 - Feedback Statistics"
    group_item_label: "Average Feedback Score for Unanswered Questions"
    type: average
    sql: iff(
       row_number() over (partition by ${conversation_content_id} order by ${feedback_score} desc) = 1,
       ${feedback_score},
       null
     ) ;;
    filters: [is_question_answered: "No"]
    description: "Average feedback score for questions that were not answered."
  }

  measure: median_feedback_score {
    label: "Median Feedback Score"
    group_label: "3 - Feedback Statistics"
    group_item_label: "Median Feedback Score"
    type: number
    sql: median(
         iff(
           row_number() over (partition by ${conversation_content_id} order by ${feedback_score} desc) = 1,
           ${feedback_score},
           null
         )
       ) ;;
    description: "Median feedback score across all feedback provided, keeping only one record per conversation content ID."
  }

  measure: median_feedback_score_answered {
    label: "Median Feedback Score (Answered)"
    group_label: "3 - Feedback Statistics"
    group_item_label: "Median Feedback Score for Answered Questions"
    type: number
    sql: median(
         iff(
           row_number() over (partition by ${conversation_content_id} order by ${feedback_score} desc) = 1
           and ${is_question_answered} = 'Yes',
           ${feedback_score},
           null
         )
       ) ;;
    description: "Median feedback score for answered questions, keeping only one record per conversation content ID."
  }

  measure: median_feedback_score_unanswered {
    label: "Median Feedback Score (Unanswered)"
    group_label: "3 - Feedback Statistics"
    group_item_label: "Median Feedback Score for Unanswered Questions"
    type: number
    sql: median(
         iff(
           row_number() over (partition by ${conversation_content_id} order by ${feedback_score} desc) = 1
           and ${is_question_answered} = 'No',
           ${feedback_score},
           null
         )
       ) ;;
    description: "Median feedback score for unanswered questions, keeping only one record per conversation content ID."
  }

#}

}
