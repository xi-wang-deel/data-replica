view: fact_deel_ai_agent_conversations {
  sql_table_name:
   -- if dev -- dev_analytics.deel_ai.fact_deel_ai_agent_conversations
   -- if prod -- analytics.deel_ai.fact_deel_ai_agent_conversations
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'MARCO_MONG' ;;
## Created date:01/14/25;;
## Updated date:01/14/25;;
## Description:'This table provides details of agent conversations on Deel AI, with one row per message.';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: conversation_pk_id {
    type: string
    hidden: yes
    primary_key: yes
    sql: ${TABLE}.conversation_pk_id ;;
    description: "Unique ID of the record"
  }

  dimension: conversation_id {
    type: string
    sql: ${TABLE}.conversation_id ;;
    description: "Id of the conversation, link to the conversations table"
  }

  dimension: conversation_content_id {
    type: string
    sql: ${TABLE}.conversation_content_id ;;
    description: "ID of the conversation content."
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}.organization_id ;;
    description: "Id of the organization"
  }

  dimension: user_id {
    type: string
    sql: ${TABLE}.user_id ;;
    description: "Reference to the user id"
  }

  dimension: profile_id {
    type: string
    sql: ${TABLE}.profile_id ;;
    description: "the profile id of the user who starts the conversations"
  }

  dimension: sunshine_conversation_id {
    type: string
    sql: ${TABLE}.sunshine_conversation_id ;;
    description: "Unique identifier for Zendesk Sunshine conversation"
  }

  dimension: ticket_ids {
    type: string
    sql: ${TABLE}.ticket_ids ;;
    description: "Lists the IDs of Zendesk tickets associated with the conversation."
  }

  dimension: user_type {
    type: string
    sql: ${TABLE}.user_type ;;
    description: "Specifies the type of user (eg. deel internal user)"
  }

  dimension: profile_type {
    type: string
    sql: ${TABLE}.profile_type ;;
    description: "the profile type of the user who starts the conversations"
  }

  dimension: user_category {
    type: string
    sql: ${TABLE}.user_category ;;
    description: "User category who initiated the conversation. // client, worker, deel_internal, chat_support_client, chat_support_worker, unknown (profile_type was added in Feb 2024 and there were no values before that. Unknown refers to a deel user could be a worker or client)"
  }

  dimension: channel {
    type: string
    sql: ${TABLE}.channel ;;
    description: "Channel where the conversation was conducted. // slack integration, slack , zapier, app"
  }

  dimension: worker_type {
    type: string
    sql: ${TABLE}.worker_type ;;
    description: "Type of the worker associated with the user profile."
  }

  dimension: question {
    type: string
    sql: ${TABLE}.question ;;
    description: "Question from the user."
  }

  dimension: answer {
    type: string
    sql: ${TABLE}.answer ;;
    description: "Answer from AI."
  }

  dimension: answer_type {
    type: string
    sql: ${TABLE}.answer_type ;;
    description: "Type of answer from AI, e.g. salary_insights, employer_cost, worker_info etc."
  }

  dimension: chat_support_conversation_status {
    type: string
    sql: ${TABLE}.chat_support_conversation_status ;;
    description: "The status of chat support conversation. Can be one of:
    - `escalated`: conversation was escalated to a support agent
    - `abandoned`: conversation was marked as abandoned after a support clarification request
    - `resolved`: conversation was resolved without escalation or abandonment
    - `unknown`: non-mapped conversations"
  }

  dimension: escalation_score_status {
    type: string
    sql: ${TABLE}.escalation_score_status ;;
    description: "Classification of escalation based on escalation score thresholds."
  }

  dimension: feedback_status {
    type: string
    sql: ${TABLE}.feedback_status ;;
    description: "Status of the feedback e.g. open, in_progress, resolved, dismissed or pending."
  }

  dimension: feedback {
    type: string
    sql: ${TABLE}.feedback ;;
    description: "Feedback by the user."
  }

  dimension: feedback_group {
    type: string
    sql: ${TABLE}.feedback_group ;;
    description: "The feedback group of the answer e.g. amazing, not_enough_details , irrelevant , no_answer etc."
  }

  dimension: gpt_type {
    type: string
    sql: ${TABLE}.gpt_type ;;
    description: "Gpt type used to generate the answer."
  }

  dimension: ai_type {
    type: string
    sql: ${TABLE}.ai_type ;;
    description: "AI type used to generate the answer, e.g. default, follow_up, gpt, greeting, etc"
  }

  dimension: items_in_interest {
    type: string
    sql: ${TABLE}.items_in_interest ;;
    description: "A list of interests associated with the conversation content."
  }

  dimension: business_lines {
    type: string
    sql: ${TABLE}.business_lines ;;
    description: "Business lines associated with the conversation content."
  }

  dimension: country_codes {
    type: string
    sql: ${TABLE}.country_codes ;;
    description: "Country codes associated with the conversation content."
  }

  dimension: reason_for_chat {
    type: string
    sql: ${TABLE}.reason_for_chat ;;
    description: "String. Reasons why users engage a support chat conversation."
  }

  dimension: sop_required {
    type: string
    sql: ${TABLE}.sop_required ;;
    description: "String. Suggested name of the SOP the user is requiring."
  }

  dimension: feedback_score {
    type: number
    sql: ${TABLE}.feedback_score ;;
    description: "User feedback score given for provided answer, from 1 to 4."
  }

  dimension: routing_cost {
    type: string
    sql: ${TABLE}.routing_cost ;;
    description: "cost for routing the conversation answer in USD"
  }

  dimension: answer_generation_cost {
    type: string
    sql: ${TABLE}.answer_generation_cost ;;
    description: "cost for generating the conversation answer in USD"
  }

  dimension: cost_per_query {
    type: string
    sql: ${TABLE}.cost_per_query ;;
    description: "Cost per query based on routing cost and answer_generation cost in USD. The query refers to the conversation content (question/answer pair)."
  }

  dimension: escalation_score {
    type: string
    sql: ${TABLE}.escalation_score ;;
    description: "Numeric score indicating the likelihood of escalation to an agent for a conversation message."
  }

  dimension: count_of_zendesk_tickets {
    type: number
    sql: ${TABLE}.count_of_zendesk_tickets ;;
    description: "The total number of Zendesk tickets associated with the conversation."
  }

  dimension: feedback_last_response_time {
    type: number
    sql: ${TABLE}.feedback_last_response_time ;;
    description: "Time in milliseconds since last feedback response."
  }

  dimension: feedback_total_response_time {
    type: number
    sql: ${TABLE}.feedback_total_response_time ;;
    description: "Total time took in milliseconds for feedback response."
  }

  dimension: feedback_close_time {
    type: number
    sql: ${TABLE}.feedback_close_time ;;
    description: "Time took in milliseconds to close the feedback."
  }

  dimension: conversation_content_rank {
    type: number
    sql: ${TABLE}.conversation_content_rank ;;
    description: "Rank of conversations content in a conversation"
  }

  dimension: conversation_content_rank_desc {
    type: number
    sql: ${TABLE}.conversation_content_rank_desc ;;
    description: "Rank of conversations content in a conversation in descending order"
  }

  dimension: is_first_question_in_conversation {
    type: yesno
    sql: ${TABLE}.is_first_question_in_conversation ;;
    description: "True if the question is first in the conversation"
  }

  dimension: is_last_question_in_conversation {
    type: yesno
    sql: ${TABLE}.is_last_question_in_conversation ;;
    description: "True if the question is last in the conversation"
  }

  dimension: is_escalated_without_ticket {
    type: yesno
    sql: ${TABLE}.is_escalated_without_ticket ;;
    description: "Flags if the conversation was escalated to a support agent but no Zendesk ticket was created."
  }

  dimension: is_escalated_immediately {
    type: yesno
    sql: ${TABLE}.is_escalated_immediately ;;
    description: "Flags if the first message in the conversation was an escalation request to a support agent."
  }

  dimension: is_support_suggested_by_ai {
    type: yesno
    sql: ${TABLE}.is_support_suggested_by_ai ;;
    description: "Flags if the conversation was suggested by AI to escalate."
  }

  dimension: is_support_suggestion_accepted {
    type: yesno
    sql: ${TABLE}.is_support_suggestion_accepted ;;
    description: "Flags if user accepts the suggestion to escalate to a support agent."
  }

  dimension: is_negative_feedback {
    type: yesno
    sql: ${TABLE}.is_feedback_reviewed ;;
    description: "Whether the feedback is negative"
  }

  dimension: is_feedback_reviewed {
    type: yesno
    sql: ${TABLE}.is_feedback_reviewed ;;
    description: "Whether the feedback is reviewed"
  }

  dimension: is_question_answered {
    type: yesno
    sql: ${TABLE}.is_question_answered ;;
    description: "Whether the question is answered"
  }

  dimension: is_gpt_type_advanced {
    type: yesno
    sql: ${TABLE}.is_gpt_type_advanced ;;
    description: "Whether the user chose to use advanced ai model (gpt 4) and quick ai model (gpt 3.5)"
  }

  dimension: is_answer_cached {
    type: yesno
    sql: ${TABLE}.is_answer_cached ;;
    description: "Whether the question is cached and has been asked before"
  }

  dimension: is_product_interest {
    type: yesno
    sql: ${TABLE}.is_product_interest ;;
    description: "A boolean indication whether the user seems interested in acquiring new products."
  }

  dimension: is_tagged {
    type: yesno
    sql: ${TABLE}.is_tagged ;;
    description: "Flag whether the conversation content is tagged."
  }

  dimension: has_asked_for_documents {
    type: yesno
    sql: ${TABLE}.has_asked_for_documents ;;
    description: "Boolean. True if users asked for documents."
  }

  dimension: has_asked_for_knowledge {
    type: yesno
    sql: ${TABLE}.has_asked_for_knowledge ;;
    description: "Boolean. True if users asked for knowledge."
  }

  dimension: has_flagged_problem {
    type: yesno
    sql: ${TABLE}.has_flagged_problem ;;
    description: "Boolean. True if users flagged problems in the conversations."
  }

  dimension: has_wanted_perform_action {
    type: yesno
    sql: ${TABLE}.has_wanted_perform_action ;;
    description: "Boolean. True if users wants Deel AI to perform actions."
  }

  dimension: is_chat_support_tagged {
    type: yesno
    sql: ${TABLE}.is_chat_support_tagged ;;
    description: "boolean. True if the conversations are tagged."
  }

  dimension: is_personal_question {
    type: yesno
    sql: ${TABLE}.is_personal_question ;;
    description: "Boolean. True if the internal user is asking question about themselves."
  }

  dimension: is_sop_related {
    type: yesno
    sql: ${TABLE}.is_sop_related ;;
    description: "Boolean. True if the internal user is asking about an SOP to perform a task."
  }

  dimension: is_internal_tagged {
    type: yesno
    sql: ${TABLE}.is_internal_tagged ;;
    description: "Boolean. True if the conversations are tagged."
  }

  dimension_group: created_at {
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
    sql: ${TABLE}.created_at ;;
    description: ""
  }

  dimension_group: conversation_initiated_at {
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
    sql: ${TABLE}.conversation_initiated_at ;;
    description: "Timestamp when the conversation was created or initiated."
  }

  dimension_group: feedback_opened_at {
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
    sql: ${TABLE}.feedback_opened_at ;;
    description: "Timestamp when feedback is given (score or feedback group)"
  }

  dimension_group: feedback_review_started_at {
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
    sql: ${TABLE}.feedback_review_started_at ;;
    description: "timestamp when feedback review is started"
  }

  dimension_group: feedback_review_resolved_at {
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
    sql: ${TABLE}.feedback_review_resolved_at ;;
    description: "timestamp when feedback review is resolved"
  }

  dimension_group: feedback_review_closed_at {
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
    sql: ${TABLE}.feedback_review_closed_at ;;
    description: "timestamp when feedback review is closed"
  }

  dimension_group: slack_message_sent_at {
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
    sql: ${TABLE}.slack_message_sent_at ;;
    description: "Timestamp when the slack message is sent"
  }

#}

}
