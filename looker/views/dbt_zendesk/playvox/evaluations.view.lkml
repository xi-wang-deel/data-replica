view: evaluations {
  sql_table_name: "DBT_PLAYVOX"."PV_EVALUATIONS"
  ;;

  dimension: zendesk_ticket_id {
    hidden: yes
    type: number
    group_label: "Evaluations"
    sql: ${TABLE}."ZENDESK_TICKET_ID" ;;
  }

  dimension: ZD_ticket_link {
    type: number
    group_label: "Evaluations"
    sql: ${zendesk_ticket_id} ;;
    hidden: no
    html: <a href="https://letsdeel.zendesk.com/agent/tickets/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.zendesk.com" height=16 width=16> {{ value }}</a> ;;
  }

  dimension: evaluation_id {
    type: string
    hidden: no
    primary_key: yes
    group_label: "Evaluations"
    sql: ${TABLE}."EVALUATION_ID" ;;
  }

  dimension: scorecard_id {
    type: string
    hidden: yes
    group_label: "Evaluations"
    sql: ${TABLE}."SCORECARD_ID" ;;
  }

  dimension: agent_id {
    hidden:  yes
    type: number
    group_label: "Evaluations"
    sql: ${TABLE}."AGENT_ID" ;;
  }

  dimension: agent_name {
    type: string
    group_label: "Evaluations"
    sql: ${TABLE}."AGENT" ;;
  }

  dimension: support_team_lead {
    type: string
    group_label: "Evaluations"
    sql: ${TABLE}."SUPPORT_TEAM_LEAD" ;;
  }

  dimension: pod_affiliation {
    type: string
    group_label: "Evaluations"
    sql: ${TABLE}."POD_AFFILIATION" ;;
  }

  dimension: agent_age {
    type: string
    group_label: "Evaluations"
    sql: ${TABLE}."AGENT_AGE" ;;
  }

  dimension_group: agent_cohort {
    type: time
    group_label: "Evaluations"
    sql: ${TABLE}."AGENT_COHORT" ;;
  }

  dimension: agent_cohort_flag {
    type: yesno
    group_label: "Evaluations"
    sql: ${TABLE}."AGENT_COHORT_FLAG" ;;
  }

  dimension_group: agent_cohort_starting_flag {
    type: time
    group_label: "Evaluations"
    sql: ${TABLE}."AGENT_COHORT_STARTING_FLAG" ;;
  }

  dimension_group: agent_cohort_week_number {
    type: duration
    intervals: [week]
    sql_start: ${agent_cohort_starting_flag_raw};;
    sql_end: ${evaluated_at_raw};;
    description: "The week age between the Agent finished Oboarding and the evaluation creation"
  }

  dimension: team_leader_id {
    hidden:  yes
    type: string
    group_label: "Evaluations"
    sql: ${TABLE}."TEAM_LEADER_ID" ;;
  }

  dimension: team_leader_name {
    type: string
    group_label: "Evaluations"
    sql: ${TABLE}."TEAM_LEADER" ;;
  }

  dimension: team_name {
    type: string
    group_label: "Evaluations"
    sql: ${TABLE}."TEAM_NAME" ;;
  }

  dimension: evaluator_name {
    type: string
    group_label: "Evaluations"
    sql: ${TABLE}."EVALUATOR" ;;
  }

  dimension: monitor_id {
    hidden:  yes
    type: string
    group_label: "Evaluations"
    sql: ${TABLE}."MONITOR_ID" ;;
  }

  dimension: workload_name {
    type: string
    group_label: "Evaluations"
    sql: ${TABLE}."WORKLOAD_NAME" ;;
  }

  dimension: evaluation_time {
    type: number
    value_format: "[hh]:mm:ss"
    group_label: "Evaluations"
    sql: ${TABLE}."EVALUATION_TIME" / 86400.0 ;;
  }

  dimension_group: evaluated_at {
    type: time
    label: "Evaluation Created At"
    datatype: timestamp
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year,
      hour_of_day,
      day_of_week,
      day_of_month,
      month_name
    ]
    sql: ${TABLE}."EVALUATION_DATE" ;;
  }

  dimension_group: evaluation_completed_at {
    type: time
    label: "Evaluation Completed At"
    datatype: timestamp
    timeframes: [
      raw,
      time,
      date,
      week,
      month,
      quarter,
      year,
      hour_of_day,
      day_of_week,
      day_of_month,
      month_name
    ]
    sql: ${TABLE}."EVALUATION_UPDATED_DATE" ;;
  }

  dimension: signed_at_date {
    type: string
    group_label: "Evaluations"
    sql: ${TABLE}."SIGNED_DATE" ;;
  }

  dimension: is_evaluation_signed {
    type: yesno
    group_label: "Evaluations"
    sql: ${TABLE}."IS_EVALUATION_SIGNED" = 'YES';;
  }

  dimension: points {
    type: number
    group_label: "Evaluations"
    sql: ${TABLE}."POINTS" ;;
  }

  dimension: QA_score {
    type: number
    value_format: "0.00"
    group_label: "Evaluations"
    sql: ${TABLE}."QA_SCORE" ;;
  }

  dimension: goal {
    type: number
    group_label: "Evaluations"
    sql: ${TABLE}."SCORECARD_GOAL" ;;
  }

  dimension: is_goal_achieved {
    type: yesno
    group_label: "Evaluations"
    sql: ${TABLE}."IS_GOAL_ACHIEVED" = 'YES';;
  }

  dimension: is_evaluation_achieved {
    type: yesno
    group_label: "Evaluations"
    sql: ${TABLE}."IS_EVALUATION_SIGNED" = 'YES' ;;
  }

  dimension: evaluation_general_feedback {
    type: string
    group_label: "Evaluations"
    sql: ${TABLE}."FEEDBACK" ;;
  }

  dimension: total_errors {
    type: number
    group_label: "Evaluations"
    sql: ${TABLE}."TOTAL_ERRORS" ;;
  }

  dimension: scorecard_name {
    type: string
    group_label: "Evaluations"
    sql: ${TABLE}."SCORECARD_NAME" ;;
  }

  dimension: is_qa_scorecard {
    type: yesno
    group_label: "Evaluations"
    sql: ${TABLE}."IS_QA_SCORECARD";;
  }



  ######### CUSTOM DIMENSIONS ################

  parameter: date_selector {
    type: date_time
    description: "Use this field to select a date to filter results by."
  }

  dimension: is_evaluation_created_following_7_days {
    type: yesno
    group_label: "CX report filters"
    sql: case
          when ${evaluated_at_raw} is not null
            and ${evaluated_at_raw} between date_trunc('day', {% parameter date_selector %})
            and date_trunc('day', {% parameter date_selector %}) + interval '7 day'
            then 'true'
            else 'false'
          end;;
  }


  dimension: did_agent_use_improper_language {
    type: yesno
    group_label: "Evaluations"
    sql: iff(${questions.question_name} = 'Did the agent use appropriate language and tone of voice?'
          and ${questions.question_score} in ('0'), true, false);;
    description: "Score 1 or 2 to question: Did the agent use appropriate language and tone of voice?"
  }




  ######### MEASURES ################

    measure: count {
      type: count
      group_label: "Evaluations"
      drill_fields: [detail*]
    }


    measure: count_distinct_ZD_tickets {
      type: count_distinct
      #group_label: "Evaluations"
      sql: ${zendesk_ticket_id} ;;
      drill_fields: [detail*]
    }


    measure: avg_score_per_evaluation {
      type: average
      precision: 2
      value_format: "0.0"
      #group_label: "Evaluations"
      sql: ${QA_score};;
      drill_fields: [detail*]
    }

    measure: number_of_failed_evaluations {
      type: count
      #group_label: "Evaluations"
      filters: {
        field: is_goal_achieved
        value: "NO"
      }
      drill_fields: [detail*]
    }

    measure: number_of_achieved_evaluations {
      type: count
      #group_label: "Evaluations"
      filters: {
        field: is_goal_achieved
        value: "YES"
      }
      drill_fields: [detail*]
    }

  measure: failure_rate {
    type: number
    value_format: "0.0%"
    #group_label: "Evaluations"
    sql: ${number_of_failed_evaluations}* 1.0 /NULLIF(${count},0) ;;

  }

  measure: avg_amount_of_errors {
    type: average
    precision: 2
    #group_label: "Evaluations"
    sql: ${total_errors};;
    drill_fields: [detail*]
  }



  ######### SETS ################

    set: detail {
      fields: [ZD_ticket_link, agent_name, workload_name, team_leader_name, team_name, points, QA_score, is_goal_achieved, evaluator_name, evaluated_at_date, ]

    }
  }
