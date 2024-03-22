view: rpt_deel_user_conversations {
  sql_table_name:
    -- if dev -- dev_analytics.dbt_deel_wiki.rpt_deel_user_conversations
    -- if prod -- analytics.dbt_deel_wiki.rpt_deel_user_conversations
    ;;
  dimension: answer {
    type: string
    sql: ${TABLE}."ANSWER" ;;
  }

  dimension: conversation_content_id {
    primary_key: yes
    type: string
    sql: ${TABLE}."CONVERSATION_CONTENT_ID" ;;
  }

  dimension: conversation_id {
    type: number
    sql: ${TABLE}."CONVERSATION_ID" ;;
  }

  dimension: feedback {
    type: string
    sql: ${TABLE}."FEEDBACK" ;;
  }

  dimension: feedback_score {
    type: number
    sql: ${TABLE}."FEEDBACK_SCORE" ;;
  }

  dimension: is_reviewed {
    type: yesno
    sql: ${TABLE}."IS_REVIEWED" ;;
  }

  dimension: organization_id {
    type: string
    sql: ${TABLE}."ORGANIZATION_ID" ;;
  }

  dimension: question {
    type: string
    sql: ${TABLE}."QUESTION" ;;
  }

  dimension: status {
    type: string
    sql: ${TABLE}."STATUS" ;;
  }

  dimension: user_id {
    type: number
    sql: ${TABLE}."USER_ID" ;;
  }

  dimension: user_type {
    type: string
    sql: ${TABLE}."USER_TYPE" ;;
  }

  dimension: user_name {
    type: string
    sql: ${TABLE}."USER_NAME" ;;
  }

  dimension: user_email {
    type: string
    sql: ${TABLE}."USER_EMAIL" ;;
  }

  dimension: csm_name {
    type: string
    sql: ${TABLE}."CSM_NAME" ;;
  }

  dimension: organization_name {
    type: string
    sql: ${TABLE}."ORGANIZATION_NAME" ;;
  }

  dimension_group: created {
    type: time
    timeframes: [raw, time, date, week, month, quarter, year]
    sql: ${TABLE}."CREATED_AT" ;;
  }

  dimension: is_score_given_flag  {
    type: yesno
    hidden: yes
    sql: ${feedback_score} >= 1  ;;
  }

  measure: count_question_answer_pair {
    type: count_distinct
    sql: ${conversation_content_id} ;;
    description: "» Count of question/answer"
  }

  measure: count_conversation {
    type: count_distinct
    sql: ${conversation_id} ;;
    description: "» Count of conversations. 1 conversation can contain multiple questions/answers"
  }

  measure: count_unique_organizations {
    type: count_distinct
    sql: ${organization_id}  ;;
    description: "Count of unique organization_id"
  }

  measure: count_unique_clients {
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
  }
}
