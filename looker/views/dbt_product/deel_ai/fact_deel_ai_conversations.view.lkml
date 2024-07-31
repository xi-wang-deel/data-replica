view: fact_deel_ai_conversations {
sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_ai.fact_deel_ai_conversations
    -- if prod -- analytics.dbt_deel_ai.fact_deel_ai_conversations
    ;;
##################
#---VIEW ADMIN---#
##################

## Owner: Marco Mong
## Created date: 2024-01-12
## Updated date: 2024-01-18
## Description: This view shows all deel ai conversations of all user types. Use to analyse cost per query, feedback score, etc. We are not surfacing user info due to the potential in leaking deel internal conversations.

############
#---SETS---#
############

#{

  set: detail {
    fields: [conversation_content_id,
      conversation_id,
      user_id,
      user_category,
      channel,
      worker_type,
      question,
      answer,
      feedback,
      feedback_group,
      feedback_score,
      gpt_type,
      cost_per_query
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

  dimension: is_reviewed {
    type: yesno
    sql: ${TABLE}."IS_REVIEWED" ;;
    description: "Whether the feedback is reviewed"
  }

  dimension: is_answered {
    type: yesno
    sql: ${TABLE}."IS_ANSWERED" ;;
    description: "Whether the question is answered"
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
    description: "Status of the conversation"
  }

  dimension: user_type {
    group_label: "Do not use - use user_category instead"
    type: string
    sql: ${TABLE}."USER_TYPE" ;;
    description: " User type of who submits question - insufficient to category which user submits questions alone, use user_category instead"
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
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."CREATED_AT" ;;
    description: " created timestamp of the question"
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

  dimension: is_tagged {
    type: yesno
    sql: ${TABLE}.is_tagged ;;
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

  dimension: is_advanced {
    type: yesno
    group_label: "AI / Engine info"
    sql: ${TABLE}.is_advanced ;;
    description: "Whether the user chose to use advanced ai model (gpt 4) and quick ai model (gpt 3.5)"
  }

  dimension: is_cached {
    type: yesno
    sql: ${TABLE}.is_cached ;;
    description: "Whether the question is cached and has been asked before"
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


#################
#--- MEASURES ---#
#################

  measure: count_question_answer_pair {
    type: count_distinct
    sql: ${conversation_content_id} ;;
    description: "» Count of question/answer"
    drill_fields: [detail*]
  }

  measure: count_conversation {
    type: count_distinct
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
    label: "Avg Feedback Score"
    group_label: "Performance metrics"
    type: average
    value_format: "0.0"
    filters: [has_feedback_score: "yes"]
    sql: ${feedback_score} ;;
    description: "Average / Mean feedback score"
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

  measure: perc_answers_with_amazing_feedback {
    label: "Percentage of answers given amazing feedback"
    group_label: "Performance metrics"
    type: number
    sql: ${count_amazing_answer}/NULLIF(${count_answers_given_feedback_groups},0) ;;
    description: "Percentage of answers given amazing feedback (out of all with feedbacks given)"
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
}
