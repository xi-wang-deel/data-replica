view: fact_deel_ai_conversations {
sql_table_name:
    -- if dev -- dev_analytics.deel_ai.fact_deel_ai_conversations
    -- if prod -- analytics.deel_ai.fact_deel_ai_conversations
    ;;
##################
#---VIEW ADMIN---#
##################

## Owner: Marco Mong
## Created date: 2024-01-12
## Updated date: 2024-09-09
## Description: This table provides details of conversations with Deel AI, with one row per message.

############
#---SETS---#
############

#{

  set: detail {
    fields: [conversation_content_id,
      opendeel_link,
      user_id,
      user_category,
      zendesk_ticket_link,
      channel,
      worker_type,
      question,
      answer,
      feedback_group,
      has_flagged_problem,
      has_asked_for_knowledge,
      has_wanted_perform_action,
      has_asked_for_documents,
      ai_root_cause_category,
      ai_root_cause_subcategory,
      chat_support_conversation_status

    ]
  }

  set: chat_support_detail  {
    fields: [conversation_content_id,
      opendeel_link,
      user_id,
      user_category,
      zendesk_ticket_link,
      channel,
      worker_type,
      question,
      answer,
      ai_root_cause_category,
      ai_root_cause_subcategory,
      ai_root_cause_summary,
      ai_root_cause_top_issues,
      chat_support_conversation_status
    ]
  }

  set: ai_root_cause  {
    fields: [conversation_content_id,
      ai_root_cause_category,
      ai_root_cause_subcategory,
      ai_root_cause_summary,
      ai_root_cause_top_issues,
      ai_root_cause_category_probability,
      ai_root_cause_subcategory_probability

    ]
  }

#}


##################
#---PARAMETER---#
##################

  parameter: group_by_parameter {
    type: string
    allowed_value: {
      label: "No Group"
      value: "No Group"
    }
    allowed_value: {
      label: "User Category"
      value: "User Category"
    }
    allowed_value: {
      label: "Channel"
      value: "Channel"
    }
    allowed_value: {
      label: "Worker Type"
      value: "Worker Type"
    }
  }

##################
#---DIMENSIONS---#
##################



  dimension: conversation_content_id {
    primary_key: yes
    group_label: "Ids"
    type: string
    sql: ${TABLE}."CONVERSATION_CONTENT_ID" ;;
    description: "PK of the table"
  }

  dimension: conversation_id {
    type: number
    group_label: "Ids"
    sql: ${TABLE}."CONVERSATION_ID" ;;

    description: "Id for the conversation, link to the conversations table "
  }

  dimension: conversation_link {
    type: string
    sql: ${TABLE}."CONVERSATION_ID" ;;
    html: <a href="https://wiki.deel.network/a/ai-conversations?conversation={{ value }}" target="_blank"><img src="https://deel-website-media-prod.s3.amazonaws.com/chat_13872841a6.svg" height=16 width=16> {{ value }}</a> ;;
    description: "Hyperlink to Deel AI conversation UI "
  }

  dimension: user_id {
    type: number
    group_label: "Ids"
    sql: ${TABLE}."USER_ID" ;;
    description: "Id of the user who submits question"
  }

  dimension: organization_id {
    type: number
    group_label: "Ids"
    sql: ${TABLE}.organization_id ;;
    description: "Id of the organization"
  }

  dimension: ticket_ids {
    type: string
    group_label: "Ids"
    sql: ${TABLE}.ticket_ids ;;
    description: "Lists the IDs of Zendesk tickets associated with the chat support conversation."
  }

  dimension: zendesk_ticket_id {
    type: string
    group_label: "Ids"
    sql: ${TABLE}.ticket_ids[0] ;;
    html: <a href="https://letsdeel.zendesk.com/agent/tickets/{{ value }}" target="_blank"><img src="https://d1eipm3vz40hy0.cloudfront.net/images/logos/zendesk-favicon.ico" height=16 width=16> {{ value }}</a> ;;
    description: "first Zendesk ticket id associated with the chat support conversation."
  }

  dimension: zendesk_ticket_link {
    type: string
    group_label: "HyperLinks"
    sql: ${TABLE}.ticket_ids[0] ;;
    html: <a href="https://letsdeel.zendesk.com/agent/tickets/{{ value }}" target="_blank"><img src="https://d1eipm3vz40hy0.cloudfront.net/images/logos/zendesk-favicon.ico" height=16 width=16> {{ value }}</a> ;;
    description: "first Zendesk ticket id associated with the chat support conversation."
  }

  dimension: opendeel_link {
    type: string
    group_label: "HyperLinks"
    sql: ${TABLE}.conversation_id ;;
    html: <a href="https://wiki.deel.network/a/ai-conversations/{{ value }}" target="_blank"><img src="https://d2dw2jrcgspv9t.cloudfront.net/c629f23c-5bc2-40fa-8a1b-a8dc9ca590cc.svg" height=16 width=16> {{ value }}</a> ;;
    description: "Open Deel link to the Deel AI conversations"
  }

  dimension: question {
    type: string
    group_label: "Conversation content"
    sql: ${TABLE}."QUESTION" ;;
    description: "Question text"
  }

  dimension: answer {
    type: string
    group_label: "Conversation content"
    sql: ${TABLE}."ANSWER" ;;
    description: "Answer text"
  }

  dimension: feedback {
    type: string
    group_label: "Feedback info"
    sql: ${TABLE}."FEEDBACK" ;;
    description: "Feedback text"
  }

  dimension: feedback_score {
    type: number
    group_label: "Feedback info"
    sql: ${TABLE}."FEEDBACK_SCORE" ;;
    description: "Score given for provided answer"
  }

  dimension: feedback_group {
    type: string
    group_label: "Feedback info"
    sql: ${TABLE}.feedback_group ;;
    description: "feedback options: amazing, not_enough_details , irrelevant , no_answer"
  }

  dimension: routing_cost {
    type: number
    group_label: "Cost"
    sql: ${TABLE}.ROUTING_COST ;;
    description: "cost for routing the conversation answer"
  }

  dimension: answer_generation_cost {
    type: number
    group_label: "Cost"
    sql: ${TABLE}.ANSWER_GENERATION_COST ;;
    description: "cost for generating the conversation answer"
  }

  dimension: cost_per_query {
    type: number
    group_label: "Cost"
    sql: ${TABLE}."COST_PER_QUERY" ;;
    description: "Cost per query based on routing cost and answer_generation cost. The query refers to the conversation content (question/answer pair)."
  }

  dimension: gpt_type {
    type: string
    group_label: "AI / Engine info"
    sql: ${TABLE}."GPT_TYPE" ;;
    description: "GPT type used to generate the answer. NULL if OpenAI was not used to generate the answer"
  }

  dimension: is_negative_feedback {
    type: yesno
    sql: ${TABLE}.is_negative_feedback ;;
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

  dimension: feedback_status {
    type: string
    sql: ${TABLE}.feedback_status ;;
    description: "Status of the conversation"
  }

  dimension: user_type {
    group_label: "Do not use - use user_category instead"
    type: string
    sql: ${TABLE}."USER_TYPE" ;;
    description: "User type of who submits question - insufficient to category which user submits questions alone, use user_category instead"
  }

  dimension: profile_type {
    group_label: "Do not use - use user_category instead"
    type: string
    sql: ${TABLE}.profile_type ;;
    description: "the profile type of the user who starts the conversations - insufficient to category which user submits questions alone, use user_category instead"
  }

  dimension: profile_id {
    type: number
    group_label: "Ids"
    sql: ${TABLE}.profile_id ;;
    description: "the profile id of the user who starts the conversations"
  }

  dimension: user_category {
    type: string
    sql: ${TABLE}.user_category ;;
    description: "User category who initiated the conversation. // client, employee, internal, unknown (profile_type was added in Feb 2024 and there were no values before that. Unknown refers to a deel user could be an employee or client)"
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

  dimension_group: created {
    label: "» Conversation created"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."CREATED_AT" ;;
    description: "created timestamp of the conversation"
  }

  dimension_group: question_created {
    label: "» Question created"
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}.conversation_initiated_at ;;
    description: "created timestamp of the question"
  }

  dimension: has_feedback  {
    type: yesno
    group_label: "Feedback info"
    sql: ${feedback} is not null  ;;
    description: "Yes if there is feedback given"
  }

  dimension: has_feedback_score  {
    type: yesno
    group_label: "Feedback info"
    sql: ${feedback_score} >= 1  ;;
    description: "Yes if score is given"
  }

  dimension: has_feedback_group  {
    type: yesno
    group_label: "Feedback info"
    sql: ${feedback_group} is not null ;;
    description: "has feedback category"
  }

  dimension: conversation_content_rank {
    type: number
    sql: ${TABLE}.conversation_content_rank ;;
    group_label: "Question Ranks"
    description: "Rank of conversations content in a conversation"
  }

  dimension: conversation_content_rank_desc {
    type: number
    sql: ${TABLE}.conversation_content_rank_desc ;;
    group_label: "Question Ranks"
    description: "Rank of conversations content in a conversation in descending order"
  }

  dimension: items_in_interest {
    type: string
    group_label: "Question content info"
    sql: ${TABLE}.items_in_interest ;;
    description: "A list of interests associated with the conversation content."
  }

  dimension: business_lines {
    type: string
    sql: ${TABLE}.business_lines ;;
    group_label: "Question content info"
    description: "Business lines associated with the conversation content."
  }

  dimension: country_codes {
    type: string
    sql: ${TABLE}.country_codes ;;
    group_label: "Question content info"
    description: "Country codes associated with the conversation content."
  }

  dimension: is_message_tagged {
    type: yesno
    sql: ${TABLE}.is_message_tagged ;;
    group_label: "Question content info"
    description: "Flag whether the conversation content is tagged."
  }

  dimension: has_items_in_interest {
    type: yesno
    sql:  CASE WHEN ${TABLE}.items_in_interest IS NOT NULL THEN TRUE ELSE FALSE END;;
    group_label: "Question content info"
    description: "Flag whether items in interest associated with the conversation content."
  }

  dimension: has_country_codes {
    type: yesno
    sql:  CASE WHEN ${TABLE}.country_codes IS NOT NULL THEN TRUE ELSE FALSE END;;
    group_label: "Question content info"
    description: "Flag whether country code associated with the conversation content."
  }

  dimension: has_business_lines {
    type: yesno
    sql:  CASE WHEN ${TABLE}.business_lines IS NOT NULL THEN TRUE ELSE FALSE END;;
    group_label: "Question content info"
    description: "Flag whether business_lines associated with the conversation content."
  }

  dimension: ai_type {
    type: string
    group_label: "AI / Engine info"
    sql: ${TABLE}.ai_type ;;
    description: "AI type to answer the question: default, follow_up, gpt, greeting, etc"
  }

  dimension: tool_name {
    type: string
    sql: ${TABLE}.tool_name ;;
    description: "Name of the tool used to generate the answer."
  }

  dimension: is_pre_canned {
    type: yesno
    sql: ${TABLE}.is_pre_canned ;;
    group_label: "AI / Engine info"
    description: "Flags if the conversation is pre-canned; a hard-coded reply based on certain criteria on the questions."
  }

  dimension: is_gpt_type_advanced {
    type: yesno
    group_label: "AI / Engine info"
    sql: ${TABLE}.is_gpt_type_advanced ;;
    description: "Whether the user chose to use advanced ai model (gpt 4) and quick ai model (gpt 3.5)"
  }

  dimension: is_answer_cached {
    type: yesno
    sql: ${TABLE}.is_answer_cached ;;
    description: "Whether the question is cached and has been asked before"
  }

  dimension: has_attachment {
    type: yesno
    sql: ${TABLE}.has_attachment ;;
    description: "True if the conversation includes an attachment."
  }

  dimension: is_long_process_request {
    type: yesno
    sql: ${TABLE}.is_long_process_request ;;
    description: "True if the conversation relates to an immigration or long process request."
  }

  dimension: is_first_question_in_conversation {
    type: yesno
    sql: ${TABLE}.is_first_question_in_conversation ;;
    group_label: "Question Ranks"
    description: "True if the question is first in the conversation"
  }

  dimension: is_last_question_in_conversation {
    type: yesno
    sql: ${TABLE}.is_last_question_in_conversation ;;
    group_label: "Question Ranks"
    description: "True if the question is last in the conversation"
  }

  dimension: answer_type {
    type: string
    sql: ${TABLE}.answer_type ;;
    group_label: "Conversation content"
    description: "Type of answer from AI, e.g. salary_insights, employer_cost, worker_info etc."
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

  dimension_group: sat_score_created_at {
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
    sql: ${TABLE}.sat_score_created_at ;;
    group_label: "AI SAT"
    description: "The timestamp when the row was created."
  }


  dimension_group: feedback_opened_at {
    group_label: "feedback review timestamps"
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
    group_label: "feedback review timestamps"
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
    group_label: "feedback review timestamps"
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
    group_label: "feedback review timestamps"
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

  dimension: is_feedback_resolved_within_24h {
    type: yesno
    group_label: "feedback review timestamps"
    sql: ${TABLE}.feedback_total_response_time < 24*60*60*1000 ;;
    description: "Whether the feedback is resolved within 24 hours"
  }

  dimension: group_by_dimension {
    type: string
    sql: CASE
    WHEN {% parameter group_by_parameter %} = 'User Category'
      THEN ${user_category}
    WHEN {% parameter group_by_parameter %} = 'Channel'
      THEN ${channel}
    WHEN {% parameter group_by_parameter %} = 'Worker Type'
      THEN ${worker_type}
    END
    ;;
  }

################# AI SAT metrics #################

  dimension: customer_sentiment_score {
    type: number
    sql: ${TABLE}.customer_sentiment_score ;;
    group_label: "AI SAT"
    description: "A score representing the sentiment of the customer during the interaction."
  }

  dimension: agent_communication_score {
    type: number
    sql: ${TABLE}.agent_communication_score ;;
    group_label: "AI SAT"
    description: "A score evaluating the quality of the agent's communication with the customer."
  }

  dimension: resolution_score {
    type: number
    sql: ${TABLE}.resolution_score ;;
    group_label: "AI SAT"
    description: "A score evaluating the effectiveness of the resolution provided to the user."
  }

  dimension: final_sat_score {
    type: number
    sql: ${TABLE}.final_sat_score ;;
    group_label: "AI SAT"
    description: "The overall final AI-SAT score (1-5)."
  }

  dimension: customer_sentiment_reasoning {
    type: string
    sql: ${TABLE}.customer_sentiment_reasoning ;;
    group_label: "AI SAT"
    description: "A detailed explanation of the customer sentiment score."
  }

  dimension: agent_communication_reasoning {
    type: string
    sql: ${TABLE}.agent_communication_reasoning ;;
    group_label: "AI SAT"
    description: "A brief explanation or rationale behind the agent communication score, providing insights into why the score was assigned."

  }

  dimension: resolution_reasoning {
    type: string
    sql: ${TABLE}.resolution_reasoning ;;
    group_label: "AI SAT"
    description: "A detailed explanation of the resolution score."
  }

################# chat support metrics #################

  dimension: chat_support_conversation_status {
    type: string
    group_label: "Chat Support Dimensions"
    sql: ${TABLE}.chat_support_conversation_status ;;
    description: "The status of chat support conversation. Can be one of:
    `escalated`: conversation was escalated to a support agent;
    `abandoned`: conversation was marked as abandoned after a support clarification request;
    `resolved`: conversation was resolved without escalation or abandonment;
    `unknown`: non-mapped conversations"
  }

  dimension: count_of_zendesk_tickets {
    type: number
    group_label: "Chat Support Dimensions"
    sql: ${TABLE}.count_of_zendesk_tickets ;;
    description: "The total number of Zendesk tickets associated with the conversation."
  }

  dimension: is_escalated_without_ticket {
    type: yesno
    group_label: "Chat Support Dimensions"
    sql: ${TABLE}.is_escalated_without_ticket ;;
    description: "Flags if the conversation was escalated to a support agent but no Zendesk ticket was created."
  }

  dimension: is_escalated_immediately {
    type: yesno
    group_label: "Chat Support Dimensions"
    sql: ${TABLE}.is_escalated_immediately ;;
    description: "Flags if the first message in the conversation was an escalation request to a support agent."
  }

  dimension: is_urgent_escalation {
    type: yesno
    sql: ${TABLE}.is_urgent_escalation ;;
    group_label: "Chat Support Dimensions"
    description: "Indicates if the conversation requires urgent escalation."
  }

  dimension: is_repetitive_escalation {
    type: yesno
    sql: ${TABLE}.is_repetitive_escalation ;;
    group_label: "Chat Support Dimensions"
    description: "Flags escalations due to repetition or unproductive conversation."
  }


  dimension: is_user_requested_agent_directly {
    type: yesno
    sql: ${TABLE}.is_user_requested_agent_directly ;;
    group_label: "Chat Support Dimensions"
    description: "True if the user directly requested an agent instead of asking a question"
  }

  dimension: is_support_suggested_by_ai {
    type: yesno
    group_label: "Chat Support Dimensions"
    sql: ${TABLE}.is_support_suggested_by_ai ;;
    description: "Flags if the conversation was suggested by AI to escalate."
  }

  dimension: is_support_suggestion_accepted {
    type: yesno
    group_label: "Chat Support Dimensions"
    sql: ${TABLE}.is_support_suggestion_accepted ;;
    description: "Flags if user accepts the suggestion to escalate to a support agent."
  }

  dimension: has_asked_for_documents {
    type: yesno
    sql: ${TABLE}.has_asked_for_documents ;;
    group_label: "Chat Support Content Dimensions"
    description: "Yes if users asked for documents ; measure per conversation"
  }

  dimension: has_asked_for_knowledge {
    type: yesno
    sql: ${TABLE}.has_asked_for_knowledge ;;
    group_label: "Chat Support Content Dimensions"
    description: "Yes if users asked for knowledge ; measure per conversation"
  }

  dimension: has_flagged_problem {
    type: yesno
    sql: ${TABLE}.has_flagged_problem ;;
    group_label: "Chat Support Content Dimensions"
    description: "Yes if users flagged problems in the conversations ; measure per conversation"
  }

  dimension: has_wanted_perform_action {
    type: yesno
    sql: ${TABLE}.has_wanted_perform_action ;;
    group_label: "Chat Support Content Dimensions"
    description: "Yes if users wants Deel AI to perform actions ; measure per conversation"
  }

  dimension: is_chat_support_tagged {
    type: yesno
    sql: ${TABLE}.is_chat_support_tagged ;;
    group_label: "Chat Support Content Dimensions"
    description: "Yes if chat support conversation is tagged ; measure per conversation "
  }

  dimension: reason_for_chat {
    type: string
    sql: ${TABLE}.reason_for_chat ;;
    group_label: "Chat Support Content Dimensions"
    description: "Reasons why users engage a support chat conversation; measure per conversation"
  }

  dimension: escalation_score_status {
    type: string
    sql: ${TABLE}.escalation_score_status ;;
    group_label: "Chat Support Dimensions"
    description: "Classification of escalation based on escalation score thresholds."
  }

  dimension: escalation_score {
    type: number
    sql: ${TABLE}.escalation_score ;;
    value_format_name: decimal_2
    group_label: "Chat Support Dimensions"
    description: "Numeric score indicating the likelihood of escalation to an agent for a conversation message."
  }

################# knowledge hub metrics #################

  dimension: sop_required {
    type: string
    sql: ${TABLE}.sop_required ;;
    group_label: "Knowledge Hub Tag Dimensions"
    description: "String. Suggested name of the SOP the user is requiring."
  }

  dimension: is_product_interest {
    type: yesno
    sql: ${TABLE}.is_product_interest ;;
    group_label: "Knowledge Hub Tag Dimensions"
    description: "A boolean indication whether the user seems interested in acquiring new products."
  }

  dimension: is_personal_question {
    type: yesno
    sql: ${TABLE}.is_personal_question ;;
    group_label: "Knowledge Hub Tag Dimensions"
    description: "Boolean. True if the internal user is asking question about themselves."
  }

  dimension: is_sop_related {
    type: yesno
    sql: ${TABLE}.is_sop_related ;;
    group_label: "Knowledge Hub Tag Dimensions"
    description: "Boolean. True if the internal user is asking about an SOP to perform a task."
  }

  dimension: is_internal_tagged {
    type: yesno
    sql: ${TABLE}.is_internal_tagged ;;
    group_label: "Knowledge Hub Tag Dimensions"
    description: "Boolean. True if the conversations are tagged."
  }

  ################# Product Features #################

  dimension: is_difm {
    type: yesno
    sql: ${TABLE}.is_difm ;;
    group_label: "Product Features"
    description: "Flags if the conversation is associated with a 'do it for me' workflow, allowing AI to take actions for the user."
  }

  dimension: difm_workflow {
    type: string
    sql: ${TABLE}.difm_workflow ;;
    group_label: "Product Features"
    description: "Name of the 'do it for me' workflow."
  }

  dimension: is_sammy_ai_walkthrough {
    type: yesno
    sql: ${TABLE}.is_sammy_ai_walkthrough ;;
    group_label: "Product Features"
    description: "True if the conversation is about Sammy AI walkthroughs for clients."
  }

  ################# zd root cause #################

  dimension: zd_root_cause {
    type: string
    sql: ${TABLE}.zd_root_cause ;;
    group_label: "AI determined ZD root cause"
    description: "ZD root cause of the conversation as determined by AI, whether convo is escalated or not."
  }

  dimension: zd_root_cause_domain_title {
    type: string
    sql: ${TABLE}.zd_root_cause_domain_title ;;
    group_label: "AI determined ZD root cause"
    description: "Domain of the Zendesk root cause for the conversation, determined by AI, whether convo is escalated or not."
  }

  dimension: zd_root_cause_issue {
    type: string
    sql: ${TABLE}.zd_root_cause_issue ;;
    group_label: "AI determined ZD root cause"
    description: "Specific issue of the Zendesk root cause for the conversation, determined by AI, whether convo is escalated or not."
  }

  ################# contextual root cause #################
  dimension: ai_root_cause_category {
  type: string
  sql: ${TABLE}.ai_root_cause_category ;;
  group_label: "AI determined contextual root cause"
  description: "High-level root cause category inferred from Deel AI conversations."
  drill_fields: [ai_root_cause*]
  }

  dimension: ai_root_cause_subcategory {
  type: string
  sql: ${TABLE}.ai_root_cause_subcategory ;;
  group_label: "AI determined contextual root cause"
  description: "Detailed subcategory within the AI-inferred root cause category."
  drill_fields: [ai_root_cause*]
  }

  dimension: ai_root_cause_summary {
    type: string
    sql: ${TABLE}.ai_root_cause_summary ;;
    group_label: "AI determined contextual root cause"
    description: "Summary for the key issue discussed in the subcategory for this conversation."
    drill_fields: [ai_root_cause*]
  }

  dimension: ai_root_cause_top_issues {
    type: string
    sql: ${TABLE}.ai_root_cause_top_issues ;;
    group_label: "AI determined contextual root cause"
    description: "The top 3 user-expressed issues in this subcategory, specific to this conversation context."
    drill_fields: [ai_root_cause*]
  }

  dimension: ai_root_cause_category_probability {
  type: number
  group_label: "AI determined contextual root cause"
  sql: ${TABLE}.ai_root_cause_category_probability ;;
  description: "Model-assigned confidence score (ranging from 0 to 1) for the AI-inferred high-level root cause category. This probability indicates how certain the model is that the identified category accurately represents the primary root cause discussed in the conversation."
  drill_fields: [ai_root_cause*]
  }

  dimension: ai_root_cause_subcategory_probability {
  type: number
  group_label: "AI determined contextual root cause"
  sql: ${TABLE}.ai_root_cause_subcategory_probability ;;
  description: "Model-assigned confidence score (ranging from 0 to 1) for the AI-inferred high-level root cause subcategory. This probability indicates how certain the model is that the identified category accurately represents the primary root cause discussed in the conversation."
  drill_fields: [ai_root_cause*]
  }



#################
#--- MEASURES ---#
#################

  measure: count_question_answer_pair {
    type: count_distinct
    label: "»Count Messages"
    sql: ${conversation_content_id} ;;
    description: "» Count of messages in the conversation"
    drill_fields: [detail*]
  }

  measure: count_conversation {
    type: count_distinct
    label: "»Count Conversation"
    sql: ${conversation_id} ;;
    description: "» Count of conversations. 1 conversation can contain multiple questions/answers"
    drill_fields: [detail*]
  }

  measure: count_unique_user {
    type: count_distinct
    group_label: "User"
    sql: ${user_id}  ;;
    description: "Count of unique user_id"
    drill_fields: [detail*]
  }

  measure: count_unique_organization {
    type: count_distinct
    group_label: "User"
    sql: ${organization_id}  ;;
    description: "Count of unique organizations. Only Deel users (clients) have associated organizations"
    drill_fields: [detail*]
  }

  measure: avg_feedback_score {
    label: "Avg Feedback Score (Legacy)"
    group_label: "Performance metrics"
    type: average
    value_format: "0.0"
    filters: [has_feedback_score: "yes"]
    sql: ${feedback_score} ;;
    description: "Average / Mean feedback score - legacy metrics, do not use for external users"
    drill_fields: [detail*]
  }

  measure: count_answers_given_feedback_groups {
    label: "Number of answers with feedback groups"
    group_label: "Performance metrics"
    type: count_distinct
    filters: [has_feedback_group: "yes"]
    sql: ${conversation_content_id} ;;
    description: "Number of answers with feedback groups"
    drill_fields: [detail*]
  }

  measure: count_amazing_answer {
    group_label: "Performance metrics"
    type: count_distinct
    filters: [feedback_group: "amazing"]
    sql: ${conversation_content_id} ;;
    description: "Count of amazing answers"
    drill_fields: [detail*]
  }

  measure: count_negative_answer {
    group_label: "Performance metrics"
    type: count_distinct
    filters: [feedback_group: "no_answer,incorrect,not_enough_details,wrong_topic,other,thumbs_down"]
    sql: ${conversation_content_id} ;;
    description: "Count of external negative answers"
    drill_fields: [detail*]
  }

  measure: perc_answers_with_amazing_feedback {
    label: "Percentage of answers given amazing feedback"
    group_label: "Performance metrics"
    type: number
    sql: div0(${count_amazing_answer},${count_answers_given_feedback_groups}) ;;
    description: "Percentage of answers given amazing feedback (out of all with feedbacks given)"
    value_format_name: "percent_1"
    drill_fields: [detail*]
  }

  measure: perc_conversations_with_negative_feedback {
    label: "Percentage of answers given negative feedback"
    group_label: "Performance metrics"
    type: number
    sql: div0(${count_negative_answer},${count_conversation}) ;;
    description: "Percentage of answers given negative feedback"
    value_format_name: "percent_1"
    drill_fields: [detail*]
  }

  measure: avg_cost_per_query {
    label: "» Average Cost per Query"
    group_label: "Cost"
    type: average
    value_format: "$0.000"
    sql: ${cost_per_query} ;;
    description: "Average Cost per Query in USD"
    drill_fields: [detail*]
  }

  measure: sum_cost_per_query {
    label: "» Sum of Cost per Query"
    group_label: "Cost"
    type: sum
    value_format: "$0.000"
    sql: ${cost_per_query} ;;
    description: "Sum Cost per Query in USD"
    drill_fields: [detail*]
  }

  measure: avg_routing_cost_per_query {
    label: "Average Routing Cost per Query"
    group_label: "Cost"
    type: average
    value_format: "$0.000"
    sql: ${routing_cost} ;;
    description: "Average Routing Cost per Query in USD"
    drill_fields: [detail*]
  }

  measure: sum_routing_cost_per_query {
    label: "Sum of Routing Cost per Query"
    group_label: "Cost"
    type: sum
    value_format: "$0.000"
    sql: ${routing_cost}} ;;
    description: "Sum Routing Cost per Query in USD"
    drill_fields: [detail*]
  }

  measure: avg_answer_generation_cost_per_query {
    label: "Average Answer Generation Cost per Query"
    group_label: "Cost"
    type: average
    value_format: "$0.000"
    sql: ${answer_generation_cost} ;;
    description: "Average Answer Generation Cost per Query in USD"
    drill_fields: [detail*]
  }

  measure: sum_answer_generation_cost_per_query {
    label: "Sum of Answer Generation Cost per Query"
    group_label: "Cost"
    type: sum
    value_format: "$0.000"
    sql: ${answer_generation_cost} ;;
    description: "Sum Answer Generation Cost per Query in USD"
    drill_fields: [detail*]
  }

  measure: count_answers_with_feedback_received {
    group_label: "Feedback Metrics"
    type: count_distinct
    sql: case when ${feedback_opened_at_raw} is not null then ${conversation_content_id} end ;;
    description: "Count feedback received, score or text feedback"
    drill_fields: [detail*]
  }

  measure: count_answers_with_feedback_score {
    group_label: "Feedback Metrics"
    type: count_distinct
    filters: [has_feedback_score: "yes"]
    sql: ${conversation_content_id} ;;
    description: "Count feedback score received"
    drill_fields: [detail*]
  }

  measure: count_answers_with_feedback_group {
    group_label: "Feedback Metrics"
    type: count_distinct
    filters: [has_feedback_group: "yes"]
    sql: ${conversation_content_id} ;;
    description: "Count feedback group received"
    drill_fields: [detail*]
  }

  measure: count_feedback_review_started {
    group_label: "Feedback Metrics"
    type: count_distinct
    sql: case when ${TABLE}.feedback_review_started_at is not null then ${conversation_content_id} end ;;
    description: "Count feedback review started"
    drill_fields: [detail*]
  }

  measure: count_feedback_review_resolved {
    group_label: "Feedback Metrics"
    type: count_distinct
    sql: case when ${TABLE}.feedback_review_resolved_at is not null then ${conversation_content_id} end ;;
    description: "Count feedback review resolved"
    drill_fields: [detail*]
  }

  measure: count_feedback_resolved_within_24h {
    group_label: "Feedback Metrics"
    type: count_distinct
    filters: [is_feedback_resolved_within_24h: "yes"]
    sql: ${conversation_content_id} ;;
    description: "Count feedback review resolved within 24h"
    drill_fields: [detail*]
  }

  measure: max_number_of_question_in_conversation {
    group_label: "Question Number Metrics"
    type: max
    sql: ${conversation_content_rank} ;;
    filters: [is_last_question_in_conversation: "yes"]
    description: "The maximum number of questions in a conversation"
    drill_fields: [detail*]
  }

  measure: average_question_in_conversation {
    group_label: "Question Number Metrics"
    type: average_distinct
    sql: ${conversation_content_rank} ;;
    filters: [is_last_question_in_conversation: "yes"]
    sql_distinct_key: ${conversation_content_id} ;;
    value_format_name: decimal_2
    description: "The average number of questions in a conversation"
    drill_fields: [detail*]
  }


################# chat support metrics #################

  measure: count_chat_support_conversations {
    type: count_distinct
    sql: ${conversation_id} ;;
    group_label: "Chat Support Metrics"
    filters: [user_category: "chat_support_client, chat_support_worker, deel_everywhere"]
    description: "Count of chat support conversations"
    drill_fields: [detail*]
  }

  measure: count_escalated_conversations {
    type: count_distinct
    sql: ${conversation_id} ;;
    group_label: "Chat Support Metrics"
    filters: [chat_support_conversation_status: "escalated"]
    description: "Count of conversations requested for escalations"
    drill_fields: [detail*]
  }

  measure: count_immediate_escalated_conversations {
    type: count_distinct
    sql: ${conversation_id} ;;
    group_label: "Chat Support Metrics"
    filters: [is_escalated_immediately: "yes"]
    description: "Count of conversations requested for escalations"
    drill_fields: [detail*]
  }

  measure: count_urgent_escalated_conversations {
    type: count_distinct
    sql: ${conversation_id} ;;
    group_label: "Chat Support Metrics"
    filters: [is_urgent_escalation: "yes"]
    description: "Count of conversations that are urgently escalated - flagged by urgency detection test"
    drill_fields: [detail*]
  }

  measure: count_user_requested_agent_directly_conversations {
    type: count_distinct
    sql: ${conversation_id} ;;
    group_label: "Chat Support Metrics"
    filters: [is_user_requested_agent_directly: "yes"]
    description: "Count of conversations where user directly requested an agent instead of asking a question"
    drill_fields: [detail*]
  }

  measure: count_abandoned_conversations {
    type: count_distinct
    sql: ${conversation_id} ;;
    group_label: "Chat Support Metrics"
    filters: [chat_support_conversation_status: "abandoned"]
    description: "Count of conversations abandoned by users when AI is asking clarification questions"
    drill_fields: [detail*]
  }

  measure: count_resolved_conversations {
    type: count_distinct
    sql: ${conversation_id} ;;
    group_label: "Chat Support Metrics"
    filters: [chat_support_conversation_status: "resolved"]
    description: "Count of conversations resolved by AI without tickets created and escalated requested"
    drill_fields: [detail*]
  }

  measure: count_support_suggested_by_ai_conversations {
    type: count_distinct
    sql: ${conversation_id} ;;
    group_label: "Chat Support Metrics"
    filters: [is_support_suggested_by_ai: "yes"]
    description: "Count of conversations where AI has suggested to escalate"
    drill_fields: [detail*]
  }

  measure: count_support_suggestion_accepted_conversations {
    type: count_distinct
    sql: ${conversation_id} ;;
    group_label: "Chat Support Metrics"
    filters: [is_support_suggestion_accepted: "yes"]
    description: "Count of conversations where user accepts the suggestion to escalate to a support agent"
    drill_fields: [detail*]
  }

  measure: count_escalated_conversations_without_tickets {
    type: count_distinct
    sql: ${conversation_id} ;;
    filters: [is_escalated_without_ticket: "yes"]
    group_label: "Chat Support Metrics"
    description: "Count of conversations requested for escalations but no tickets are found"
    drill_fields: [detail*]
  }

  measure: total_deel_ai_support_undeflected_tickets {
    type: sum_distinct
    sql_distinct_key: ${conversation_id} ;;
    sql: ${count_of_zendesk_tickets} ;;
    group_label: "Chat Support Metrics"
    description: "Total number of Zendesk Tickets created due to undeflected Deel AI support questions"
    drill_fields: [detail*]
  }

  measure: count_escalated_conversations_with_tickets {
    type: count_distinct
    sql: ${conversation_id} ;;
    group_label: "Chat Support Metrics"
    filters: [count_of_zendesk_tickets: ">0"]
    description: "Count of conversations failed to deflect and resulted in Zendesk tickets"
    drill_fields: [detail*]
  }

  measure: count_actionable_chat_support_conversations {
    type: count_distinct
    sql: ${conversation_id} ;;
    group_label: "Chat Support Metrics"
    filters: [is_escalated_immediately: "no", chat_support_conversation_status: "-abandoned",user_category: "chat_support_client, chat_support_worker, deel_everywhere", is_urgent_escalation: "no"]
    description: "Count of 'actionable' chat support conversations (excluding immediate / urgent escalations,abandoned conversations, sensitive convos-to be added )"
    drill_fields: [detail*]
  }

  measure: count_actionable_escalated_conversations_with_tickets {
    type: count_distinct
    sql: ${conversation_id} ;;
    group_label: "Chat Support Metrics"
    filters: [is_escalated_immediately: "no",count_of_zendesk_tickets: ">0" , is_urgent_escalation: "no"]
    description: "Count of 'actionable' chat support conversations (excluding immediate / urgent escalations,abandoned conversations, sensitive convos-to be added )"
    drill_fields: [detail*]
  }

  measure: deflection_rate {
    type: number
    sql: case when ${count_chat_support_conversations} - ${count_abandoned_conversations} > 0 then 1 - ${count_escalated_conversations_with_tickets}/(${count_chat_support_conversations} - ${count_abandoned_conversations}) else 0 end ;;
    group_label: "Chat Support Metrics"
    value_format_name: percent_1
    description: "The percentage of chat support conversations (excluding abandoned conversations) have not resulted in a Zendesk ticket"
    drill_fields: [chat_support_detail*]
  }

  measure: actionable_deflection_rate {
    type: number
    sql: 1 - div0(${count_actionable_escalated_conversations_with_tickets},${count_actionable_chat_support_conversations}) ;;
    group_label: "Chat Support Metrics"
    value_format_name: percent_1
    description: "The percentage of 'actionable' chat support conversations (excluding immediate / urgent escalations,abandoned conversations, sensitive convos-to be added ) have not resulted in a Zendesk ticket"
    drill_fields: [chat_support_detail*]
  }

  measure: AI_resolve_rate {
    type: number
    sql: case when ${count_chat_support_conversations} - ${count_abandoned_conversations} > 0 then 1 - ${count_escalated_conversations}/(${count_chat_support_conversations} - ${count_abandoned_conversations}) else 0 end ;;
    group_label: "Chat Support Metrics"
    value_format_name: percent_1
    description: "The percentage of chat support conversations (excluding abandoned conversations) have been resolved by AI with no tickets and no escalations request"
    drill_fields: [chat_support_detail*]
  }

  measure: count_forced_escalations {
    type: count_distinct
    sql: ${conversation_id};;
    group_label: "Chat Support Escalaion Score Metrics"
    filters: [escalation_score_status: "forced_escalation"]
    description: "Total number of conversations that are flagged as forced escalation based on escalation score"
    drill_fields: [detail*]
  }

  measure: count_potential_escalations {
    type: count_distinct
    sql: ${conversation_id};;
    group_label: "Chat Support Escalaion Score Metrics"
    filters: [escalation_score_status: "potential_escalation"]
    description: "Total number of conversations that are flagged as potential escalation based on escalation score"
    drill_fields: [detail*]
  }

################# AI SAT metrics #################

  measure: count_AISAT_rated_conversation {
    type: count_distinct
    label: "»Count AISAT rated Conversation"
    sql: ${conversation_id} ;;
    filters: [final_sat_score: "NOT NULL"]
    group_label: "AI SAT"
    description: "» Count of AISAT available conversations."
    drill_fields: [detail*]
  }

  measure: perc_conversation_AISAT_rated {
    type: number
    label: "% Conversation AISAT rated "
    sql: ${count_AISAT_rated_conversation}/${count_conversation} ;;
    group_label: "AI SAT"
    description: "% conversations with AISAT available"
    drill_fields: [detail*]
    value_format_name: percent_2
  }

  measure: avg_customer_sentiment_score {
    type: average_distinct
    sql_distinct_key: ${conversation_id} ;;
    sql: ${customer_sentiment_score} ;;
    group_label: "AI SAT"
    description: "Average score representing the sentiment of the customer during the interaction."
    value_format_name: decimal_2
  }

  measure: avg_agent_communication_score {
    type: average_distinct
    sql_distinct_key: ${conversation_id} ;;
    sql: ${agent_communication_score} ;;
    group_label: "AI SAT"
    description: "Average score evaluating the quality of the agent's communication with the customer."
    value_format_name: decimal_2
  }

  measure: avg_resolution_score {
    type: average_distinct
    sql_distinct_key: ${conversation_id} ;;
    sql: ${resolution_score} ;;
    group_label: "AI SAT"
    description: "Average score evaluating the effectiveness of the resolution provided to the user."
    value_format_name: decimal_2
  }

  measure: avg_final_sat_score {
    type: average_distinct
    sql_distinct_key: ${conversation_id} ;;
    sql: ${final_sat_score} ;;
    group_label: "AI SAT"
    description: "Average overall final AI-SAT score (1-5)."
    value_format_name: decimal_2
  }





}
