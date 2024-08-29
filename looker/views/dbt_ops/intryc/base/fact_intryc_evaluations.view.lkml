view: fact_intryc_evaluations {
  sql_table_name:
   -- if dev -- dev_analytics.dbt_intryc.fact_intryc_evaluations
   -- if prod -- analytics.dbt_intryc.fact_intryc_evaluations
   ;;

##################
#---VIEW ADMIN---#
##################

#{

## Owner:'JAVIER_GAMBOA' ;;
## Created date:08/12/24;;
## Updated date:08/12/24;;
## Description:' Table from  with Intryc Customer Service QA evaluations data. ';;

#}

##################
#---DIMENSIONS---#
##################

#{

  dimension: evaluation_id {
    type: string
    primary_key: yes
    hidden: yes
    sql: ${TABLE}.evaluation_id ;;
    description: "Unique identifier for each evaluation record. This ID is used to link the evaluation with other related data points and ensures that each evaluation is uniquely tracked.
    tests:
    - unique
    - not_null"
  }

  dimension: intryc_ticket_id {
    label: "Intryc ID"
    type: string
    sql: ${TABLE}.intryc_ticket_id ;;
    html: <a href="https://app-dev.getsentify.ai/tickets/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.getsentify.ai" height=16 width=16> {{ value }}</a> ;;
    description: "Unique identifier for the ticket within the Intryc system. This ID links the evaluation to the specific ticket that was handled by the agent and reviewed by the team lead."
  }

  dimension: zendesk_ticket_id {
    type: string
    sql: ${TABLE}.zendesk_ticket_id ;;
    html: <a href="https://letsdeel.zendesk.com/agent/tickets/{{ value }}" target="_blank"><img src="https://d1eipm3vz40hy0.cloudfront.net/images/logos/zendesk-favicon.ico" height=16 width=16> {{ value }}</a> ;;
    description: "Identifier for the ticket within Zendesk, if applicable. This field links the evaluation to the specific Zendesk ticket that was reviewed."
  }

  dimension: evaluation_status {
    type: string
    sql: ${TABLE}.evaluation_status ;;
    description: "Status of the evaluation, indicating whether it is completed, pending, or in another state. This helps in tracking the progress and current state of the evaluation."
  }

  dimension: scorecard_name {
    type: string
    sql: ${TABLE}.scorecard_name ;;
    description: "Name of the scorecard used for the evaluation. The scorecard includes the criteria and categories against which the agent's performance is measured."
  }

  dimension: workload_name {
    type: string
    sql: ${TABLE}.workload_name ;;
    description: "Name of the workload or task group associated with the evaluation. This helps in categorizing the evaluation based on the type of work being reviewed."
  }

  dimension: reason {
    type: string
    sql: ${TABLE}.reason ;;
    description: "Reason or rationale provided by the evaluator for the evaluation result. This field captures any explanations or justifications for the scores or comments given."
  }

  dimension: evaluation_comment {
    type: string
    sql: ${TABLE}.evaluation_comment ;;
    description: "Comments or feedback provided by the evaluator regarding the agent's handling of the ticket. This field captures qualitative feedback that can be used for coaching or performance reviews."
  }

  dimension: evaluator_name {
    type: string
    sql: ${TABLE}.evaluator_name ;;
    description: "Name of the evaluator who conducted the review. This field is used to personalize and identify the evaluator."
  }

  dimension: evaluator_email {
    type: string
    sql: ${TABLE}.evaluator_email ;;
    description: "Email address of the evaluator who conducted the review. This field is used to identify who performed the evaluation."
  }

  dimension: reviewee_name {
    type: string
    sql: ${TABLE}.reviewee_name ;;
    description: "Name of the agent who was reviewed. This field personalizes the evaluation and helps in identifying the individual evaluated."
  }

  dimension: reviewee_email {
    type: string
    sql: ${TABLE}.reviewee_email ;;
    description: "Email address of the agent who was reviewed. This field is used to identify which agent's performance was evaluated."
  }

  dimension: reviewee_department {
    label: "Reviewee Department"
    type: string
    sql: ${TABLE}.reviewee_department ;;
    description: "Agents current  team assigned."
  }

  dimension: reviewee_direct_manager_email {
    label: "Reviewee Manager Email"
    type: string
    sql: ${TABLE}.reviewee_direct_manager_email ;;
    description: "Agents current managers' email assigned."
  }

  dimension: reviewee_direct_manager_name {
    label: "Reviewee Manager Name"
    type: string
    sql: ${TABLE}.reviewee_direct_manager_name ;;
    description: "Agents current  managers; name assigned."
  }

  dimension: pod_affiliation {
    type: string
    sql: ${TABLE}.pod_affiliation ;;
    description: "Agents current support POD assigned."
  }

  dimension: agent_age {
    type: number
    sql: ${TABLE}.agent_age ;;
    description: "Time in Months since user has been created. Used to see agents seniority"
  }

  dimension_group: agent_cohort {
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

  dimension_group: agent_cohort_starting_flag {
    type: time
    sql: ${TABLE}.agent_cohort_starting_flag ;;
    description: "4 weeks after the Agent cohort started"
  }

  dimension: scorecard_pass_rate {
    type: number
    sql: ${TABLE}.scorecard_pass_rate ;;
    value_format: "0.0%"
    description: "The pass rate or threshold set within the scorecard that determines whether the agent passed the evaluation. This field is used to compare against the agent's score."
  }

  dimension: score {
    type: number
    sql: ${TABLE}.score ;;
    value_format: "0.0%"
    description: "Numerical score given by the evaluator based on the agent's performance. This score is typically based on predefined criteria and categories."
  }

  dimension: is_passed {
    type: yesno
    sql: ${TABLE}.is_passed ;;
    description: "Indicates whether the agent passed the evaluation based on the score and criteria set by the evaluator. This field is typically a boolean value (true/false)."
  }

  dimension_group: created_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.created_at ;;
    description: "Timestamp indicating when the evaluation record was created in the system. This is useful for tracking the origin of the evaluation."
  }

  dimension_group: updated_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.updated_at ;;
    description: "Timestamp indicating when the evaluation record was last updated. This helps in tracking any modifications to the evaluation data."
  }

  dimension_group: completed_at {
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.completed_at ;;
    description: "Timestamp indicating when the evaluation was completed. This field helps in tracking the completion time of the evaluation process."
  }

#}

}
