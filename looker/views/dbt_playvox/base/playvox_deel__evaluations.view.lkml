view: playvox_deel__evaluations {
  sql_table_name: dbt_playvox.playvox_deel__evaluations ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:11/03/21;;
## Updated date:11/03/23;;
## Description:' Table with Playvox evaluations aggregated table. ';;

#}



##################
#---DIMENSIONS---#
##################

#{

  dimension: evaluation_id {
    group_label: "Evaluations"
    type: string
    hidden: no
    primary_key: yes
    sql: ${TABLE}."EVALUATION_ID" ;;
  }

  dimension: zendesk_ticket_id {
    group_label: "Evaluations"
    hidden: yes
    type: number
    sql: ${TABLE}.zendesk_ticket_id ;;
    description: "Zendesk Ticket ID"
  }

  dimension: jira_issue_key {
    group_label: "Evaluations"
    hidden: yes
    type: string
    sql: ${TABLE}.jira_issue_key_id ;;
    description: "Jira Issue Key"
  }

  dimension: agent {
    group_label: "Evaluations"
    label: "Agent Name"
    type: string
    sql: ${TABLE}.agent ;;
    description: "The user's name"
  }

  dimension: support_team_lead {
    group_label: "Evaluations"
    type: string
    sql: ${TABLE}.support_team_lead ;;
    description: "Agents current support team lead assigned."
  }

  dimension: pod_affiliation {
    group_label: "Evaluations"
    type: string
    sql: ${TABLE}.pod_affiliation ;;
    description: "Agents current support POD assigned."
  }

  dimension: team_leader {
    group_label: "Evaluations"
    type: string
    sql: ${TABLE}.team_leader ;;
    description: "The user's name              "
  }

  dimension: team_name {
    group_label: "Evaluations"
    type: string
    sql: ${TABLE}.team_name ;;
    description: "Agents current support team lead assigned."
  }

  dimension: evaluator {
    group_label: "Evaluations"
    label: "Evaluator Name"
    type: string
    sql: ${TABLE}.evaluator ;;
    description: "The user's name "
  }

  dimension: workload_name {
    group_label: "Evaluations"
    type: string
    sql: ${TABLE}.workload_name ;;
    description: "Workload name"
  }

  dimension: deel_department {
    group_label: "Evaluations"
    type: string
    sql: ${TABLE}.deel_department ;;
    description: "Indicates if record is coming from deel or deel2 playvox domain"
  }

  dimension: scorecard_name {
    group_label: "Evaluations"
    type: string
    sql: ${TABLE}.scorecard_name ;;
    description: "Scorecard Name"
  }

  dimension: evaluation_general_feedback {
    group_label: "Evaluations"
    type: string
    sql: ${TABLE}."EVALUATION_GENERAL_FEEDBACK" ;;
    description: "Evaluation General Feedback"
  }

  dimension: section_name {
    group_label: "Sections"
    type: string
    sql: ${TABLE}.section_name ;;
    description: "Section Name"
  }

  dimension: section_feedback {
    group_label: "Sections"
    type: string
    sql: ${TABLE}.section_feedback ;;
    description: "Answer feedback"
  }

  dimension: question_name {
    group_label: "Questions"
    type: string
    sql: ${TABLE}.question_name ;;
    description: "Question Description"
  }

  dimension: question_remediation_tip {
    group_label: "Questions"
    type: string
    sql: ${TABLE}.question_remediation_tip ;;
    description: "Question Tip"
  }

  dimension: question_feedback {
    group_label: "Questions"
    type: string
    sql: ${TABLE}.question_feedback ;;
    description: "Answer feedback"
  }

  dimension: question_comment {
    group_label: "Questions"
    type: string
    sql: ${TABLE}.question_comment ;;
    description: "Answer Comment"
  }

  dimension: question_label {
    group_label: "Questions"
    type: string
    sql: ${TABLE}.question_label ;;
    description: "Scorecards answers label"
  }

  dimension: feedback {
    group_label: "Feedbacks"
    type: string
    sql: ${TABLE}.feedback ;;
    description: "Answer Value"
  }

  dimension: agent_age {
    group_label: "Evaluations"
    type: number
    sql: ${TABLE}.agent_age ;;
    description: "Time in Months since user has been created. Used to see agents seniority"
  }

  dimension: points {
    group_label: "Evaluations"
    type: string
    sql: ${TABLE}.points ;;
    description: "Evaluation score "
  }

  dimension: qa_score {
    group_label: "Evaluations"
    type: number
    value_format: "0.00"
    sql: ${TABLE}.qa_score ;;
    description: "Evaluation Overall Score Average"
  }

  dimension: scorecard_goal {
    group_label: "Evaluations"
    type: number
    sql: ${TABLE}.scorecard_goal ;;
    description: "Scorecard Target "
  }

  dimension: total_errors {
    group_label: "Evaluations"
    type: number
    sql: ${TABLE}.total_errors ;;
    description: "Evaluation total errors"
  }

  dimension: section_max_score {
    group_label: "Sections"
    type: number
    sql: ${TABLE}.section_max_score ;;
    description: "Scorecard Maximum possible Score"
  }

  dimension: section_overall_score {
    group_label: "Sections"
    type: string
    sql: ${TABLE}.section_overall_score ;;
    description: "Answer Value"
  }

  dimension: section_performance_percentage {
    group_label: "Sections"
    label: "Section Performance"
    type: number
    value_format: "0.00%"
    sql: ${TABLE}.section_performance_percentage ;;
    description: "Answer Value"
  }

  dimension: question_score {
    group_label: "Questions"
    type: string
    sql: ${TABLE}.question_score ;;
    description: "Answer Value"
  }

  dimension: is_goal_achieved {
    group_label: "Evaluations"
    type: string
    sql: ${TABLE}.is_goal_achieved ;;
    description: "Scorecard Target "
  }

  dimension: is_evaluation_signed {
    group_label: "Evaluations"
    type: string
    sql: ${TABLE}.is_evaluation_signed ;;
    description: "True if agent agreed on the evaluation"
  }

  dimension: is_qa_scorecard {
    group_label: "Evaluations"
    type: yesno
    sql: ${TABLE}.is_qa_scorecard ;;
    description: "Scorecard Name"
  }

  dimension_group: agent_cohort {
    group_label: "Evaluations"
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
    sql: ${TABLE}.agent_cohort ;;
    description: "Timestamp for agents starting day and assigned them to an specific cohort."
  }

  dimension: agent_cohort_flag {
    group_label: "Evaluations"
    hidden: yes
    type: yesno
    sql: ${TABLE}.agent_cohort_flag ;;
    description: "Agents official starting day after 3 weeks of onboarding. This flag is to considered only tickets they handled once they officially finished their onboarding          "
  }

  dimension_group: agent_cohort_starting_flag {
    group_label: "Evaluations"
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
    sql: ${TABLE}.agent_cohort_starting_flag ;;
    description: "Agents official starting day after 3 weeks of onboarding. This flag is to considered only tickets they handled once they officially finished their onboarding"
  }

  dimension: evaluation_time {
    group_label: "Evaluations"
    type: number
    value_format: "[hh]:mm:ss"
    sql: ${TABLE}.evaluation_time / 86400.0 ;;
    description: "Time spent to do the Evaluation"
  }

  dimension_group: evaluation_date {
    group_label: "Evaluations"
    label: "Evaluation Created At"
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
    sql: ${TABLE}.evaluation_date ;;
    description: "Creation Timestamp"
  }

  dimension_group: evaluation_updated_date {
    group_label: "Evaluations"
    label: "Evaluation Completed At"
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
    sql: ${TABLE}.evaluation_updated_date ;;
    description: "Update Timestamp"
  }

  dimension_group: signed_date {
    group_label: "Evaluations"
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
    sql: ${TABLE}.signed_date ;;
    description: "True if agent agreed on the evaluation"
  }

#}



}
