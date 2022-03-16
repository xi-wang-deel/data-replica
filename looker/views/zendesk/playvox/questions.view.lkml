view: questions {
  sql_table_name: "DBT_PLAYVOX"."PV_QUESTIONS"  ;;

  dimension: zendesk_ticket_id {
    type: number
    hidden: yes
    group_label: "Questions"
    sql: ${TABLE}."ZENDESK_TICKET_ID" ;;
  }

  dimension: ZD_ticket_link {
    type: number
    group_label: "Questions"
    sql: ${zendesk_ticket_id} ;;
    hidden: no
    html: <a href="https://letsdeel.zendesk.com/agent/tickets/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.zendesk.com" height=16 width=16> {{ value }}</a> ;;
  }

  dimension: evaluation_id {
    type: string
    hidden: yes
    group_label: "Questions"
    sql: ${TABLE}."EVALUATION_ID" ;;
  }

  dimension: scorecard_id {
    type: string
    hidden: yes
    group_label: "Questions"
    sql: ${TABLE}."SCORECARD_ID" ;;
  }

  dimension: question_key {
    type: string
    hidden: yes
    primary_key: yes
    group_label: "Questions"
    sql: ${TABLE}."QUESTION_KEY" ;;
  }

  dimension: section_id {
    hidden:  yes
    type: string
    group_label: "Questions"
    sql: ${TABLE}."SECTION_ID" ;;
  }

  dimension: question_id {
    hidden:  yes
    type: string
    group_label: "Questions"
    sql: ${TABLE}."QUESTION_ID" ;;
  }

  dimension: answer_id {
    hidden:  yes
    type: string
    group_label: "Questions"
    sql: ${TABLE}."ANSWER_ID" ;;
  }

  dimension: question_name {
    type: string
    group_label: "Questions"
    sql: ${TABLE}."QUESTION_NAME" ;;
  }

  dimension: section_max_score {
    type: number
    group_label: "Questions"
    sql: ${TABLE}."QUESTION_MAX_SCORE" ;;
  }

  dimension: question_remediation_tip {
    type: string
    group_label: "Questions"
    sql: ${TABLE}."QUESTION_REMEDIATION_TIP" ;;
  }

  dimension: question_score {
    type: number
    group_label: "Questions"
    sql: ${TABLE}."QUESTION_SCORE" ;;
  }

  dimension: question_feedbacks {
    type: string
    group_label: "Questions"
    sql: ${TABLE}."QUESTION_FEEDBACK" ;;
  }

  dimension: question_comment {
    type: string
    group_label: "Questions"
    sql: ${TABLE}."QUESTION_COMMENT" ;;
  }

  dimension: question_label {
    type: string
    group_label: "Questions"
    sql: ${TABLE}."QUESTION_LABEL" ;;
  }



  ######### CUSTOM DIMENSIONS ################

  ######### MEASURES ################

  measure: count {
    type: count
    group_label: "Questions"
    drill_fields: [detail*]
  }

  measure: avg_score_per_question {
    type: average
    precision: 2
    value_format: "0.0"
    #group_label: "Questions"
    sql: ${question_score};;
    drill_fields: [detail*]
  }


  ######### SETS ################

  set: detail {
    fields: [ZD_ticket_link, evaluations.agent_name, evaluations.workload_name, evaluations.team_leader_name, evaluations.team_name, question_name, question_score, question_feedbacks, question_comment
      ]

  }


  }
