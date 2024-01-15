view: fact_deel_ai_conversations {
  sql_table_name: "DBT_DEEL_AI"."FACT_DEEL_AI_CONVERSATIONS" ;;
##################
#---VIEW ADMIN---#
##################

## Owner: Analyst Name
## Created date: 2024-01-12
## Updated date: 2024-01-12
## Description: This view shows all deel ai conversations of all user types. Use to analyse cost per query, feedback score, etc. We are not surfacing user info due to the potential in leaking deel internal conversations.

############
#---SETS---#
############

#{
#}

##################
#---DIMENSIONS---#
##################

  dimension: answer {
    type: string
    sql: ${TABLE}."ANSWER" ;;
    description: "Answer text"
  }

  dimension: conversation_content_id {
    primary_key: yes
    type: string
    sql: ${TABLE}."CONVERSATION_CONTENT_ID" ;;
    description: "PK of the table"
  }

  dimension: conversation_id {
    type: number
    sql: ${TABLE}."CONVERSATION_ID" ;;
    description: "Id for the conversation, link to the conversations table "
  }

  dimension: feedback {
    type: string
    sql: ${TABLE}."FEEDBACK" ;;
    description: "Feedback text"
  }

  dimension: feedback_score {
    type: number
    sql: ${TABLE}."FEEDBACK_SCORE" ;;
    description: "Score given for provided answer"
  }

  dimension: routing_cost {
    type: number
    sql: ${TABLE}.ROUTING_COST ;;
    description: "cost for routing the conversation answer"
  }

  dimension: answer_generation_cost {
    type: number
    sql: ${TABLE}.ANSWER_GENERATION_COST ;;
    description: "cost for generating the conversation answer"
  }

  dimension: cost_per_query {
    type: number
    sql: ${TABLE}."COST_PER_QUERY" ;;
    description: "Cost per query based on routing cost and answer_generation cost. The query refers to the conversation content (question/answer pair)."
  }

  dimension: gpt_type {
    type: string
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

  dimension: question {
    type: string
    sql: ${TABLE}."QUESTION" ;;
    description: "Question text"
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
    description: "Status of the conversation"
  }

  dimension: user_id {
    type: number
    sql: ${TABLE}."USER_ID" ;;
    description: "Id of the user who submits question"
  }

  dimension: user_type {
    type: string
    sql: ${TABLE}."USER_TYPE" ;;
    description: " User type of who submits question"
  }

  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."CREATED_AT" ;;
    description: " created timestamp of the question"
  }

  dimension: is_score_given_flag  {
    type: yesno
    hidden: yes
    sql: ${feedback_score} >= 1  ;;
    description: "Yes if score is given"
  }

#################
#--- MEASURES ---#
#################

  measure: count {
    type: count
    description: "Count of number of rows"
  }

  measure: count_unique_user {
    type: count_distinct
    sql: ${user_id}  ;;
    description: "Count of unique user_id"
  }

  measure: avg_feedback_score {
    label: "Avg Feedback Score"
    type: average
    value_format: "0.0"
    filters: [is_score_given_flag: "yes"]
    sql: ${feedback_score} ;;
    description: "Average / Mean feedback score"
  }

  measure: avg_cost_per_query {
    label: "Average Cost per Query"
    type: average
    value_format: "$0.000"
    sql: ${cost_per_query} ;;
    description: "Average Cost per Query in USD"
  }

  measure: sum_cost_per_query {
    label: "Sum of Cost per Query"
    type: sum
    value_format: "$0.000"
    sql: ${cost_per_query} ;;
    description: "Sum Cost per Query in USD"
  }
}
