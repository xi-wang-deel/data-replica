view: fact_intryc_evaluations {
  sql_table_name:
   -- if dev -- dev_analytics.ops.fact_intryc_evaluations
   -- if prod -- analytics.ops.fact_intryc_evaluations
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
    label: "Evaluation ID"
    group_label: "1 - Evaluation Details"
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
    group_label: "1 - Evaluation Details"
    type: string
    sql: ${TABLE}.intryc_ticket_id ;;
    html: <a href="https://deel.intryc.com/tickets/{{ value }}" target="_blank"><img src="http://www.google.com/s2/favicons?domain=www.getsentify.ai" height=16 width=16> {{ value }}</a> ;;
    description: "Unique identifier for the ticket within the Intryc system. This ID links the evaluation to the specific ticket that was handled by the agent and reviewed by the team lead."
  }

  dimension: zendesk_ticket_id {
    label: "Zendesk ID"
    group_label: "1 - Evaluation Details"
    type: string
    sql: ${TABLE}.zendesk_ticket_id ;;
    html: <a href="https://letsdeel.zendesk.com/agent/tickets/{{ value }}" target="_blank"><img src="https://d1eipm3vz40hy0.cloudfront.net/images/logos/zendesk-favicon.ico" height=16 width=16> {{ value }}</a> ;;
    description: "Identifier for the ticket within Zendesk, if applicable. This field links the evaluation to the specific Zendesk ticket that was reviewed."
  }

  dimension: evaluation_status {
    group_label: "1 - Evaluation Details"
    type: string
    sql: ${TABLE}.evaluation_status ;;
    description: "Status of the evaluation, indicating whether it is completed, pending, or in another state. This helps in tracking the progress and current state of the evaluation."
  }

  dimension: scorecard_name {
    group_label: "1 - Evaluation Details"
    type: string
    sql: ${TABLE}.scorecard_name ;;
    description: "Name of the scorecard used for the evaluation. The scorecard includes the criteria and categories against which the agent's performance is measured."
  }

  dimension: workload_name {
    group_label: "1 - Evaluation Details"
    type: string
    sql: ${TABLE}.workload_name ;;
    description: "Name of the workload or task group associated with the evaluation. This helps in categorizing the evaluation based on the type of work being reviewed."
  }

  dimension: reason {
    group_label: "1 - Evaluation Details"
    type: string
    sql: ${TABLE}.reason ;;
    description: "Reason or rationale provided by the evaluator for the evaluation result. This field captures any explanations or justifications for the scores or comments given."
  }

  dimension: evaluation_comment {
    group_label: "3 - Evaluator"
    type: string
    sql: ${TABLE}.evaluation_comment ;;
    description: "Comments or feedback provided by the evaluator regarding the agent's handling of the ticket. This field captures qualitative feedback that can be used for coaching or performance reviews."
  }

  dimension: evaluator_name {
    group_label: "3 - Evaluator"
    type: string
    sql: ${TABLE}.evaluator_name ;;
    description: "Name of the evaluator who conducted the review. This field is used to personalize and identify the evaluator."
  }

  dimension: evaluator_email {
    group_label: "3 - Evaluator"
    type: string
    sql: ${TABLE}.evaluator_email ;;
    description: "Email address of the evaluator who conducted the review. This field is used to identify who performed the evaluation."
  }

  dimension: reviewee_name {
    group_label: "4 - Reviewee"
    type: string
    sql: ${TABLE}.reviewee_name ;;
    description: "Name of the agent who was reviewed. This field personalizes the evaluation and helps in identifying the individual evaluated."
  }

  dimension: reviewee_email {
    group_label: "4 - Reviewee"
    type: string
    sql: ${TABLE}.reviewee_email ;;
    description: "Email address of the agent who was reviewed. This field is used to identify which agent's performance was evaluated."
  }

  dimension: reviewee_department {
    label: "Reviewee Department"
    group_label: "4 - Reviewee"
    type: string
    sql: ${TABLE}.reviewee_department ;;
    description: "Agents current  team assigned."
  }

  dimension: reviewee_direct_manager_email {
    label: "Reviewee Manager Email"
    group_label: "4 - Reviewee"
    type: string
    sql: ${TABLE}.reviewee_direct_manager_email ;;
    description: "Agents current managers' email assigned."
  }

  dimension: reviewee_direct_manager_name {
    label: "Reviewee Manager Name"
    group_label: "4 - Reviewee"
    type: string
    sql: ${TABLE}.reviewee_direct_manager_name ;;
    description: "Agents current  managers; name assigned."
  }

  dimension: sampling_rule_name {
    group_label: "1 - Evaluation Details"
    type: string
    sql: ${TABLE}.sampling_rule_name ;;
    description: "Name of the rule that picked this ticket in the sampling."
  }

  dimension: category_name {
    group_label: "1 - Evaluation Details"
    type: string
    sql: ${TABLE}.category_name ;;
    description: "Name of the Category that picked this ticket in the sampling."
  }

  dimension: completed_evaluation_status {
    group_label: "1 - Evaluation Details"
    type: string
    sql: ${TABLE}.completed_evaluation_status ;;
    description: "This dimension represents the final status of a completed evaluation in the Intryc evaluations process. It captures the state of the evaluation at its resolution or completion and can have the following values:

      - **DELIVERED**: The evaluation has been completed and delivered to the relevant party.
      - **DISPUTED**: The evaluation has been completed, but the results or process have been contested or flagged for review.
      - **ACCEPTED**: The evaluation has been completed and formally approved or agreed upon.
      - **null**: The evaluation status is unknown, incomplete, or not applicable."
  }

  dimension: conversation_type {
    group_label: "1 - Evaluation Details"
    type: string
    sql: ${TABLE}.conversation_type ;;
    description: "The type of conversation being evaluated, which is determined by the source: 'ZENDESK' for a Zendesk Ticket or 'AI' for a Deel AI conversation."
  }

  dimension: pod_affiliation {
    group_label: "4 - Reviewee"
    type: string
    sql: ${TABLE}.pod_affiliation ;;
    description: "Agents current support POD assigned."
  }

  dimension: agent_age {
    label: "Age"
    group_label: "4 - Reviewee"
    type: number
    sql: ${TABLE}.agent_age ;;
    description: "Time in Months since user has been created. Used to see agents seniority"
  }

  dimension: evaluation_duration_in_seconds {
    group_label: "1 - Evaluation Details"
    type: number
    sql: ${TABLE}.evaluation_duration_in_seconds ;;
    description: "Number of seconds spent on the evaluation by the QA. This means the time they spend on the main evaluations page."
    #value_format_name: duration_seconds
  }

  dimension_group: agent_cohort {
    label: "Cohort"
    group_label: "4 - Reviewee"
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
    label: "Cohort Starting Flag"
    group_label: "4 - Reviewee"
    type: time
    sql: ${TABLE}.agent_cohort_starting_flag ;;
    description: "4 weeks after the Agent cohort started"
  }

  dimension: evaluation_product_question_comment {
    label: "Product Comment"
    group_label: "5 - Evaluation General Feedback"
    type: string
    sql: ${TABLE}.evaluation_product_question_comment ;;
    description: "Captures comments associated with the Product criterion in the evaluation process."
  }

  dimension: evaluation_process_question_comment {
    label: "Process Comment"
    group_label: "5 - Evaluation General Feedback"
    type: string
    sql: ${TABLE}.evaluation_process_question_comment ;;
    description: "Captures comments associated with the Process criterion in the evaluation process."
  }

  dimension: evaluation_infra_question_comment {
    label: "Infrastructure Comment"
    group_label: "5 - Evaluation General Feedback"
    type: string
    sql: ${TABLE}.evaluation_infra_question_comment ;;
    description: "Captures comments associated with the Infrastructure criterion in the evaluation process."
  }

  dimension: evaluation_knowledge_question_comment {
    label: "Knowledge Comment"
    group_label: "5 - Evaluation General Feedback"
    type: string
    sql: ${TABLE}.evaluation_knowledge_question_comment ;;
    description: "Captures comments associated with the Knowledge criterion in the evaluation process."
  }

  dimension: evaluation_qa_question_comment {
    label: "QA Data Comment"
    group_label: "5 - Evaluation General Feedback"
    type: string
    sql: ${TABLE}.evaluation_qa_question_comment ;;
    description: "Captures comments associated with the QA Data criterion in the evaluation process."
  }

  dimension: evaluation_other_question_comment {
    label: "Other Comment"
    group_label: "5 - Evaluation General Feedback"
    type: string
    sql: ${TABLE}.evaluation_other_question_comment ;;
    description: "Captures comments associated with the Other criterion in the evaluation process."
  }

  dimension: dispute_evaluator_email {
    label: "Dispute Evaluator"
    group_label: "6 - Dispute"
    type: string
    sql: ${TABLE}.dispute_evaluator_email ;;
    description: "Email Address of the person who evaluated the dispute."
  }

  dimension: dispute_resolved_by_email {
    label: "Dispute Resolver"
    group_label: "6 - Dispute"
    type: string
    sql: ${TABLE}.dispute_resolved_by_email ;;
    description: "Email Address of the person who resolved the dispute."
  }

  dimension: scorecard_pass_rate {
    group_label: "1 - Evaluation Details"
    type: number
    sql: ${TABLE}.scorecard_pass_rate ;;
    value_format: "0.0%"
    description: "The pass rate or threshold set within the scorecard that determines whether the agent passed the evaluation. This field is used to compare against the agent's score."
  }

  dimension: score {
    group_label: "1 - Evaluation Details"
    type: number
    sql: ${TABLE}.score ;;
    value_format: "0.0%"
    description: "Numerical score given by the evaluator based on the agent's performance. This score is typically based on predefined criteria and categories."
  }

  dimension: is_passed {
    label: "Is Passed?"
    group_label: "1 - Evaluation Details"
    type: yesno
    sql: ${TABLE}.is_passed ;;
    description: "Indicates whether the agent passed the evaluation based on the score and criteria set by the evaluator. This field is typically a boolean value (true/false)."
  }

  dimension: is_evaluation_disputed {
    label: "Is Evaluation Disputed?"
    group_label: "6 - Dispute"
    type: yesno
    sql: ${TABLE}.is_evaluation_disputed ;;
    description: "True if Evaluation score was disputed by the agent."
  }

  dimension_group: created_at {
    label: "Created"
    group_label: "2 - Created At Timeframes"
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
    label: "Updated"
    group_label: "2 - Updated At Timeframes"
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
    label: "Completed"
    group_label: "2 - Completed At Timeframes"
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

  dimension_group: zd_ticket_solved_at {
    label: "ZD Solved"
    group_label: "2 - ZD Ticket Solved At Timeframes"
    type: time
    timeframes: [
      time,
      date,
      week,
      month,
      quarter,
      year
    ]
    sql: ${TABLE}.zd_ticket_solved_at ;;
    description: "Timestamp indicating when the ZD ticket was created. This field helps in tracking the time between the ticket was closed and the QA started."
  }

#}

}
