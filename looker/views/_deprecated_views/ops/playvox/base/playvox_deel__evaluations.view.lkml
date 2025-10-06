#view: playvox_deel__evaluations {
#  sql_table_name:
#    -- if dev -- @{dev_DATABASE}.@{playvox_SCHEMA}.playvox_deel__evaluations
#    -- if prod -- @{prod_DATABASE}.@{playvox_SCHEMA}.playvox_deel__evaluations
#    ;;
#
###################
##---VIEW ADMIN---#
###################
#
##{
#
### Owner:'JAVIER_GAMBOA' ;;
### Created date:11/03/21;;
### Updated date:11/03/23;;
### Description:' Table with Playvox evaluations aggregated table. ';;
#
##}
#
#
#
###################
##---DIMENSIONS---#
###################
#
##{
#
#  dimension: evaluation_id {
#    group_label: "Evaluations"
#    type: string
#    hidden: no
#    primary_key: yes
#    sql: ${TABLE}."EVALUATION_ID" ;;
#    description: "Evaluation ID"
#  }
#
#  dimension: scorecard_id {
#    group_label: "Evaluations"
#    type: string
#    hidden: yes
#    sql: ${TABLE}."SCORECARD_ID" ;;
#    description: "Scorecard ID"
#  }
#
#  dimension: zendesk_ticket_id {
#    group_label: "Evaluations"
#    hidden: yes
#    type: number
#    sql: ${TABLE}.zendesk_ticket_id ;;
#    description: "Zendesk Ticket ID"
#  }
#
#  dimension: jira_issue_key {
#    group_label: "Evaluations"
#    hidden: yes
#    type: string
#    sql: ${TABLE}.jira_issue_key_id ;;
#    description: "Jira Issue Key"
#  }
#
#  dimension: agent {
#    group_label: "Evaluations"
#    label: "Agent Name"
#    type: string
#    sql: ${TABLE}.agent ;;
#    description: "The user's name"
#  }
#
#  dimension: user_status {
#    group_label: "Evaluations"
#    label: "Agent Status"
#    type: string
#    sql: ${TABLE}.user_status ;;
#    description: "The user's status in Playvox (Active or Inactive)"
#  }
#
#  dimension: support_team_lead {
#    group_label: "Evaluations"
#    type: string
#    sql: ${TABLE}.support_team_lead ;;
#    description: "Agents current support team lead assigned."
#  }
#
#  dimension: pod_affiliation {
#    group_label: "Evaluations"
#    type: string
#    sql: ${TABLE}.pod_affiliation ;;
#    description: "Agents current support POD assigned."
#  }
#
#  dimension: team_leader {
#    group_label: "Evaluations"
#    type: string
#    sql: ${TABLE}.team_leader ;;
#    description: "The user's name              "
#  }
#
#  dimension: team_name {
#    group_label: "Evaluations"
#    type: string
#    sql: ${TABLE}.team_name ;;
#    description: "Agents current support team lead assigned."
#  }
#
#  dimension: evaluator {
#    group_label: "Evaluations"
#    label: "Evaluator Name"
#    type: string
#    sql: ${TABLE}.evaluator ;;
#    description: "The user's name "
#  }
#
#  dimension: platform {
#    group_label: "Evaluations"
#    hidden: yes
#    type: string
#    sql: ${TABLE}.platform ;;
#    description: "Playvox Domain used for the Evaluation"
#  }
#
#  dimension: evaluation_link {
#    group_label: "Evaluations"
#    type: string
#    sql: ${TABLE}.evaluation_link  ;;
#    html: <a href="{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www#.playvox.com" height=16 width=16> {{ evaluation_id }}</a> ;;
#    description: "Playvox Evaluation Link"
#  }
#
#  dimension: workload_name {
#    group_label: "Evaluations"
#    type: string
#    sql: ${TABLE}.workload_name ;;
#    description: "Workload name"
#  }
#
#  dimension: deel_department {
#    group_label: "Evaluations"
#    type: string
#    sql: ${TABLE}.deel_department ;;
#    description: "Indicates if record is coming from deel or deel2 playvox domain"
#  }
#
#  dimension: scorecard_name {
#    group_label: "Evaluations"
#    type: string
#    sql: ${TABLE}.scorecard_name ;;
#    description: "Scorecard Name"
#  }
#
#  dimension: evaluation_general_feedback {
#    group_label: "Evaluations"
#    type: string
#    sql: ${TABLE}."EVALUATION_GENERAL_FEEDBACK" ;;
#    description: "Evaluation General Feedback"
#  }
#
#  dimension: agent_age {
#    group_label: "Evaluations"
#    type: number
#    sql: ${TABLE}.agent_age ;;
#    description: "Time in Months since user has been created. Used to see agents seniority"
#  }
#
#  dimension: points {
#    group_label: "Evaluations"
#    type: string
#    sql: ${TABLE}.points ;;
#    description: "Evaluation score "
#  }
#
#  dimension: qa_score {
#    group_label: "Evaluations"
#    type: number
#    value_format: "0.00"
#    sql: ${TABLE}.qa_score ;;
#    description: "Evaluation Overall Score Average"
#  }
#
#  dimension: scorecard_goal {
#    group_label: "Evaluations"
#    type: number
#    sql: ${TABLE}.scorecard_goal ;;
#    description: "Scorecard Target "
#  }
#
#  dimension: total_errors {
#    group_label: "Evaluations"
#    type: number
#    sql: ${TABLE}.total_errors ;;
#    description: "Evaluation total errors"
#  }
#
#  dimension: is_goal_achieved {
#    group_label: "Evaluations"
#    type: string
#    sql: ${TABLE}.is_goal_achieved ;;
#    description: "Scorecard Target "
#  }
#
#  dimension: is_evaluation_signed {
#    group_label: "Evaluations"
#    type: string
#    sql: ${TABLE}.is_evaluation_signed ;;
#    description: "True if agent agreed on the evaluation"
#  }
#
#  dimension: is_qa_scorecard {
#    group_label: "Evaluations"
#    type: yesno
#    sql: ${TABLE}.is_qa_scorecard ;;
#    description: "Scorecard Name"
#  }
#
#  dimension_group: agent_cohort {
#    group_label: "Evaluations"
#    type: time
#    timeframes: [
#      raw,
#      time,
#      date,
#      week,
#      month,
#      quarter,
#      year
#    ]
#    sql: ${TABLE}.agent_cohort ;;
#    description: "Timestamp for agents starting day and assigned them to an specific cohort."
#  }
#
#  dimension: agent_cohort_flag {
#    group_label: "Evaluations"
#    hidden: yes
#    type: yesno
#    sql: ${TABLE}.agent_cohort_flag ;;
#    description: "Agents official starting day after 4 weeks of onboarding. This flag is to considered only #tickets they handled once they officially finished their onboarding          "
#  }
#
#  dimension_group: agent_cohort_starting_flag {
#    group_label: "Evaluations"
#    type: time
#    timeframes: [
#      raw,
#      time,
#      date,
#      week,
#      month,
#      quarter,
#      year
#    ]
#    sql: ${TABLE}.agent_cohort_starting_flag ;;
#    description: "Agents official starting day after 4 weeks of onboarding. This flag is to considered only #tickets they handled once they officially finished their onboarding"
#  }
#
#  dimension: evaluation_time {
#    group_label: "Evaluations"
#    type: number
#    value_format: "[hh]:mm:ss"
#    sql: ${TABLE}.evaluation_time / 86400.0 ;;
#    description: "Time spent to do the Evaluation"
#  }
#
#  dimension_group: evaluation_date {
#    group_label: "Evaluations"
#    label: "Evaluation Created At"
#    type: time
#    timeframes: [
#      raw,
#      time,
#      date,
#      week,
#      month,
#      quarter,
#      year
#    ]
#    sql: ${TABLE}.evaluation_date ;;
#    description: "Creation Timestamp"
#  }
#
#  dimension_group: evaluation_updated_date {
#    group_label: "Evaluations"
#    label: "Evaluation Completed At"
#    type: time
#    timeframes: [
#      raw,
#      time,
#      date,
#      week,
#      month,
#      quarter,
#      year
#    ]
#    sql: ${TABLE}.evaluation_updated_date ;;
#    description: "Update Timestamp"
#  }
#
#  dimension_group: signed_date {
#    group_label: "Evaluations"
#    type: time
#    timeframes: [
#      raw,
#      time,
#      date,
#      week,
#      month,
#      quarter,
#      year
#    ]
#    sql: ${TABLE}.signed_date ;;
#    description: "True if agent agreed on the evaluation"
#  }
#
##}
#
#
#
#}
#
